import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'content.dart';
import 'models/learning.dart';
import 'models/learning_identity.dart';
export 'models/learning.dart';

class LearningStore extends ChangeNotifier {
  final SharedPreferences prefs;
  final DateTime Function() clock;
  final Map<String, String> marks = {};
  final Map<String, CardProgress> progress = {};
  final List<Map<String, dynamic>> quizzes = [];
  final List<Map<String, dynamic>> events = [];
  final Map<String, StudySession> sessions = {};
  final Map<String, QuizSession> quizSessions = {};
  final Map<String, dynamic> settings = {
    'roman': true,
    'speed': .42,
    'volume': 1.0,
    'examPassPercent': 80,
    'goal': 10,
    'reduceMotion': false,
    'onboarded': false,
    'interests': <String>[],
  };
  String? warning;
  bool recoveryRequired = false;
  bool migrated = false;
  static const key = 'ganpan.learning.v1';
  static const currentKey = 'ganpan.learning.v2';
  Future<void> _writes = Future.value();
  int _sequence = 0;
  _Undo? _undo;
  LearningStore(this.prefs, {DateTime Function()? clock})
    : clock = clock ?? DateTime.now {
    try {
      final raw = prefs.getString(currentKey);
      if (raw != null) {
        _loadV2(jsonDecode(raw) as Map<String, dynamic>);
      } else {
        final legacy = prefs.getString(key);
        if (legacy != null) {
          final j = jsonDecode(legacy) as Map<String, dynamic>;
          if (j['version'] != 1) {
            throw const FormatException('Unknown legacy version');
          }
          for (final e in Map<String, String>.from(j['marks'] as Map).entries) {
            if (cardFor(e.key) != null &&
                ['known', 'review'].contains(e.value)) {
              marks[e.key] = e.value;
              progress[e.key] = CardProgress(
                status: e.value == 'known'
                    ? LearningStatus.known
                    : LearningStatus.reviewNeeded,
                stage: e.value == 'known' ? 0 : -1,
                due: this.clock().add(
                  e.value == 'known' ? const Duration(days: 1) : Duration.zero,
                ),
                updated: this.clock(),
              );
            }
          }
          for (final q in j['quizzes'] as List) {
            _readQuiz(Map<String, dynamic>.from(q as Map));
          }
          migrated = true;
        }
      }
      // A failed self-assessment is due at the next launch, or after ten minutes.
      for (final e in progress.entries.toList()) {
        if (e.value.status == LearningStatus.reviewNeeded) {
          final p = e.value;
          progress[e.key] = CardProgress(
            status: p.status,
            stage: -1,
            due: this.clock(),
            updated: p.updated,
            reviewCount: p.reviewCount,
          );
        }
      }
    } catch (_) {
      marks.clear();
      progress.clear();
      quizzes.clear();
      events.clear();
      sessions.clear();
      quizSessions.clear();
      recoveryRequired = true;
      warning = 'Saved data could not be read. Original data is preserved. Saving is paused; use Settings to confirm a fresh start.';
    }
  }
  void _readQuiz(Map<String, dynamic> q) {
    if (q['correct'] is! int ||
        q['total'] is! int ||
        q['date'] is! String ||
        q['correct'] < 0 ||
        q['total'] < 1 ||
        q['correct'] > q['total']) {
      throw const FormatException('Invalid quiz history');
    }
    DateTime.parse(q['date'] as String);
    quizzes.add(q);
  }

  void _loadV2(Map<String, dynamic> j) {
    if (j['version'] != 2) throw const FormatException('Unknown data version');
    for (final e in Map<String, String>.from(j['marks'] as Map).entries) {
      if (cardFor(e.key) != null && ['known', 'review'].contains(e.value)) {
        marks[e.key] = e.value;
      }
    }
    for (final e in (j['progress'] as Map).entries) {
      if (cardFor(e.key as String) != null) {
        progress[e.key as String] = CardProgress.fromJson(
          Map<String, dynamic>.from(e.value as Map),
        );
      }
    }
    for (final q in j['quizzes'] as List) {
      _readQuiz(Map<String, dynamic>.from(q as Map));
    }
    for (final e in j['events'] as List) {
      final event = Map<String, dynamic>.from(e as Map);
      if (cardFor(event['card'] as String) != null && event['id'] is String) {
        DateTime.parse(event['at'] as String);
        events.add(event);
      }
    }
    for (final s in j['sessions'] as List) {
      final session = StudySession.fromJson(
        Map<String, dynamic>.from(s as Map),
      );
      sessions[session.id] = session;
    }
    for (final q in j['quizSessions'] as List) {
      final quiz = QuizSession.fromJson(Map<String, dynamic>.from(q as Map));
      quizSessions[quiz.id] = quiz;
    }
    final loaded = Map<String, dynamic>.from(j['settings'] as Map);
    if (loaded['roman'] is bool) settings['roman'] = loaded['roman'];
    if (loaded['reduceMotion'] is bool) {
      settings['reduceMotion'] = loaded['reduceMotion'];
    }
    if (loaded['onboarded'] is bool) {
      settings['onboarded'] = loaded['onboarded'];
    }
    if (loaded['speed'] is num) {
      settings['speed'] = (loaded['speed'] as num).toDouble().clamp(.2, .65);
    }
    if (loaded['volume'] is num && (loaded['volume'] as num).isFinite) {
      settings['volume'] = (loaded['volume'] as num).toDouble().clamp(0.0, 1.0);
    }
    if ([60, 70, 80, 90, 100].contains(loaded['examPassPercent'])) {
      settings['examPassPercent'] = loaded['examPassPercent'];
    }
    if (loaded['goal'] is int) {
      settings['goal'] = (loaded['goal'] as int).clamp(1, 30);
    }
    if (loaded['interests'] is List) {
      settings['interests'] = List<String>.from(loaded['interests'] as List);
    }
  }

  int get known => marks.values.where((v) => v == 'known').length;
  List<Word> get review =>
      allCards.where((c) => marks[c.id] == 'review').toList();
  List<Word> get dueCards => allCards.where((c) => isDue(c.id)).toList();
  CardProgress? progressFor(String id) => sharedLearningValue(id, progress);
  bool isDue(String id) {
    final due = progressFor(id)?.due;
    return due != null && !due.isAfter(clock());
  }

  bool isLearned(String id) => sharedLearningIds(id).any(
    (candidate) =>
        progress.containsKey(candidate) || marks.containsKey(candidate),
  );
  List<StudySession> get unfinished =>
      sessions.values.where((s) => !s.completed).toList().reversed.toList();
  List<QuizSession> get unfinishedQuizzes =>
      quizSessions.values.where((q) => !q.completed).toList().reversed.toList();
  String get today => dayOf(clock());
  static String dayOf(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
  int get todayCount => events
      .where((e) => dayOf(DateTime.parse(e['at'] as String).toLocal()) == today)
      .map((e) => e['card'])
      .toSet()
      .length;
  String statusLabel(String id) {
    final p = progressFor(id);
    if (p == null) return 'Not learned';
    if (isDue(id)) {
      return p.status == LearningStatus.reviewNeeded
          ? 'Review needed · due now'
          : 'Review due';
    }
    if (p.status == LearningStatus.reviewNeeded) {
      return 'Review needed · due in 10 min';
    }
    final label = p.status == LearningStatus.reviewCompleted
        ? 'Review completed'
        : p.status == LearningStatus.scheduled
        ? 'Review scheduled'
        : 'Marked as known';
    return '$label${p.due == null ? '' : ' · next ${dayOf(p.due!)}'}';
  }

  void _apply(String id, String value, {String mode = 'learn'}) {
    if (cardFor(id) == null || !['known', 'review'].contains(value)) {
      throw ArgumentError('Invalid judgment');
    }
    final now = clock();
    final old = progress[id];
    marks[id] = value;
    if (value == 'review') {
      progress[id] = CardProgress(
        status: LearningStatus.reviewNeeded,
        stage: -1,
        due: now.add(const Duration(minutes: 10)),
        updated: now,
        reviewCount: old?.reviewCount ?? 0,
      );
    } else {
      final reviewing =
          mode == 'review' ||
          old?.status == LearningStatus.reviewNeeded ||
          isDue(id);
      final stage = old == null
          ? 0
          : reviewing
          ? ((old.stage + 1).clamp(0, 4))
          : old.stage.clamp(0, 4);
      progress[id] = CardProgress(
        status: reviewing
            ? LearningStatus.reviewCompleted
            : LearningStatus.known,
        stage: stage,
        due: now.add(Duration(days: [1, 3, 7, 14, 30][stage])),
        updated: now,
        reviewCount: (old?.reviewCount ?? 0) + (reviewing ? 1 : 0),
      );
    }
    events.add({
      'id': '${now.microsecondsSinceEpoch}-${_sequence++}',
      'card': id,
      'result': value,
      'mode': mode,
      'at': now.toIso8601String(),
    });
  }

  Future<void> mark(String id, String value) async {
    _undo = null;
    _apply(id, value);
    await save();
  }

  Future<StudySession> begin(
    List<Word> cards,
    String title, {
    String mode = 'learn',
  }) async {
    final ids = cards
        .map((c) => c.id)
        .where((id) => cardFor(id) != null)
        .toSet()
        .toList();
    if (ids.isEmpty) throw ArgumentError('Empty lesson');
    _undo = null;
    final id = 'study-${clock().microsecondsSinceEpoch}-${_sequence++}';
    final session = StudySession(id: id, title: title, ids: ids, mode: mode);
    sessions[id] = session;
    await save();
    return session;
  }

  Future<void> judgeSession(String id, String value) async {
    final s = sessions[id];
    if (s == null || s.completed) return;
    final card = s.ids[s.index];
    _undo = _Undo(
      session: StudySession.fromJson(s.toJson()),
      card: card,
      mark: marks[card],
      progress: progress[card],
      eventCount: events.length,
      until: clock().add(const Duration(seconds: 5)),
    );
    _apply(card, value, mode: s.mode);
    s.results.add({'id': card, 'result': value});
    s.index++;
    await save();
  }

  bool canUndo(String id) =>
      _undo != null &&
      _undo!.session.id == id &&
      clock().isBefore(_undo!.until);
  Future<bool> undoSession(String id) async {
    if (!canUndo(id)) return false;
    final u = _undo!;
    _undo = null;
    if (u.mark == null) {
      marks.remove(u.card);
    } else {
      marks[u.card] = u.mark!;
    }
    if (u.progress == null) {
      progress.remove(u.card);
    } else {
      progress[u.card] = u.progress!;
    }
    events.removeRange(u.eventCount, events.length);
    sessions[id] = u.session;
    await save();
    return true;
  }

  void expireUndo() {
    _undo = null;
  }

  Future<QuizSession> beginQuiz(
    List<Word> cards,
    String title, {
    bool learnedOnly = true,
    Random? random,
  }) async {
    final pool =
        cards.where((c) => !learnedOnly || isLearned(c.id)).toSet().toList()
          ..shuffle(random ?? Random());
    if (pool.isEmpty) throw ArgumentError('Learn a card first');
    final ids = pool.take(10).map((c) => c.id).toList();
    final options = <List<String>>[];
    final rng = random ?? Random();
    for (final id in ids) {
      final c = cardFor(id)!;
      final candidates =
          allCards
              .where((x) => x.isSign == c.isSign && x.en != c.en)
              .map((x) => x.en)
              .toSet()
              .toList()
            ..shuffle(rng);
      final o = [c.en, ...candidates.take(3)]..shuffle(rng);
      if (o.length < 2) throw ArgumentError('Not enough meanings');
      options.add(o);
    }
    final q = QuizSession(
      id: 'quiz-${clock().microsecondsSinceEpoch}-${_sequence++}',
      title: title,
      ids: ids,
      options: options,
    );
    quizSessions[q.id] = q;
    await save();
    return q;
  }

  Future<void> answerQuiz(String id, String answer) async {
    final q = quizSessions[id];
    if (q != null) {
      answer = q.options[q.index].firstWhere(
        (o) => q.optionId(q.index, o) == answer,
        orElse: () => answer,
      );
    }
    if (q == null ||
        q.completed ||
        q.answers[q.index] != null ||
        !q.options[q.index].contains(answer)) {
      return;
    }
    q.answers[q.index] = answer;
    q.answerDates[q.index] = clock().toIso8601String();
    await save();
  }

  Future<void> nextQuiz(String id) async {
    final q = quizSessions[id];
    if (q == null || q.completed || q.answers[q.index] == null) return;
    if (q.index < q.ids.length - 1) {
      q.index++;
      await save();
      return;
    }
    q.completed = true;
    if (!quizzes.any((r) => r['id'] == id)) {
      quizzes.add({
        'id': id,
        'date': clock().toIso8601String(),
        'correct': q.correct,
        'total': q.ids.length,
        'missed': q.missed,
      });
      for (var i = 0; i < q.ids.length; i++) {
        final card = q.ids[i];
        final correct = q.isCorrectAt(i);
        if (!correct) {
          _apply(card, 'review', mode: 'quiz');
        } else if (marks[card] == 'review') {
          final p = progress[card];
          marks.remove(card);
          progress[card] = CardProgress(
            status: LearningStatus.scheduled,
            stage: -1,
            due: clock().add(const Duration(days: 1)),
            updated: clock(),
            reviewCount: p?.reviewCount ?? 0,
          );
        }
      }
    }
    await save();
  }

  Future<void> recordQuiz(
    int correct,
    int total,
    List<String> missed, {
    String? attemptId,
    List<String> studied = const [],
  }) async {
    if (attemptId != null && quizzes.any((q) => q['id'] == attemptId)) {
      await save();
      return;
    }
    quizzes.add({
      'id': ?attemptId,
      'date': clock().toIso8601String(),
      'correct': correct,
      'total': total,
      'missed': missed,
    });
    for (final id in studied.toSet().where((id) => !missed.contains(id))) {
      if (cardFor(id) == null) continue;
      final old = progress[id];
      if (old == null || marks[id] == 'review') {
        marks.remove(id);
        progress[id] = CardProgress(
          status: LearningStatus.scheduled,
          stage: -1,
          due: clock().add(const Duration(days: 1)),
          updated: clock(),
          reviewCount: old?.reviewCount ?? 0,
        );
      }
      events.add({
        'id': '${clock().microsecondsSinceEpoch}-${_sequence++}',
        'card': id,
        'result': 'correct',
        'mode': 'stage',
        'at': clock().toIso8601String(),
      });
    }
    for (final id in missed) {
      if (cardFor(id) != null) _apply(id, 'review', mode: 'quiz');
    }
    await save();
  }

  Future<void> setSetting(String name, dynamic value) async {
    if (!settings.containsKey(name)) return;
    if (name == 'examPassPercent' && ![60, 70, 80, 90, 100].contains(value)) {
      return;
    }
    if (name == 'volume') {
      if (value is! num || !value.isFinite) return;
      value = value.toDouble().clamp(0.0, 1.0);
    }
    settings[name] = value;
    await save();
  }

  Future<void> resetConfirmed() async {
    // Preserve a recovery copy before replacing active records. The legacy key is retained.
    final raw = prefs.getString(currentKey);
    if (raw != null) {
      await prefs.setString(
        '$currentKey.backup.${clock().microsecondsSinceEpoch}',
        raw,
      );
    }
    marks.clear();
    progress.clear();
    quizzes.clear();
    events.clear();
    sessions.clear();
    quizSessions.clear();
    _undo = null;
    recoveryRequired = false;
    warning = null;
    await save();
  }

  Map<String, dynamic> _json() => {
    'version': 2,
    'marks': marks,
    'progress': progress.map((k, v) => MapEntry(k, v.toJson())),
    'quizzes': quizzes,
    'events': events,
    'sessions': sessions.values.map((s) => s.toJson()).toList(),
    'quizSessions': quizSessions.values.map((q) => q.toJson()).toList(),
    'settings': settings,
  };
  Future<void> save() {
    if (recoveryRequired) {
      notifyListeners();
      return Future.value();
    }
    final encoded = jsonEncode(_json());
    _writes = _writes.then((_) async {
      try {
        final ok = await prefs.setString(currentKey, encoded);
        warning = ok
            ? null
            : 'Could not save. Keep the app open and try again.';
      } catch (_) {
        warning = 'Could not save. Keep the app open and try again.';
      }
      notifyListeners();
    });
    return _writes;
  }

  Future<void> flush() => _writes;
}

class _Undo {
  final StudySession session;
  final String card;
  final String? mark;
  final CardProgress? progress;
  final int eventCount;
  final DateTime until;
  _Undo({
    required this.session,
    required this.card,
    this.mark,
    this.progress,
    required this.eventCount,
    required this.until,
  });
}
