import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../learning_store.dart';
import 'curriculum.dart';

class StageAttempt {
  final String id, stageId;
  final int passPercent;
  final Map<String, String> answers;
  int index;
  bool finished;
  bool synced;
  final Map<String, String> answerDates;
  String? finishedAt;
  StageAttempt(
    this.id,
    this.stageId, {
    Map<String, String>? answers,
    this.passPercent = 80,
    this.index = 0,
    this.finished = false,
    this.synced = false,
    Map<String, String>? answerDates,
    this.finishedAt,
  }) : answers = answers ?? {},
       answerDates = answerDates ?? {};
  LearningStage get stage => stageById(stageId);
  int get correct => stage.questions
      .where(
        (q) =>
            answers[q.id] != null && q.optionId(answers[q.id]!) == q.answerId,
      )
      .length;
  bool get passed =>
      finished && correct * 100 >= stage.questions.length * passPercent;
  List<String> get missed => stage.questions
      .where(
        (q) =>
            answers[q.id] == null || q.optionId(answers[q.id]!) != q.answerId,
      )
      .map((q) => q.cardId)
      .toSet()
      .toList();
  Map<String, dynamic> toJson() => {
    'id': id,
    'stage': stageId,
    'passPercent': passPercent,
    'answers': answers,
    'answerIds': {
      for (final q in stage.questions)
        if (answers[q.id] != null) q.id: q.optionId(answers[q.id]!),
    },
    'index': index,
    'finished': finished,
    'synced': synced,
    'answerDates': answerDates,
    'finishedAt': finishedAt,
  };
  static StageAttempt fromJson(Map<String, dynamic> j) {
    final a = StageAttempt(
      j['id'] as String,
      j['stage'] as String,
      answers: Map<String, String>.from(j['answers'] as Map),
      passPercent: j['passPercent'] as int? ?? 80,
      index: j['index'] as int,
      finished: j['finished'] as bool,
      synced: j['synced'] == true,
      answerDates: Map<String, String>.from(j['answerDates'] as Map? ?? {}),
      finishedAt: j['finishedAt'] as String?,
    );
    if (![60, 70, 80, 90, 100].contains(a.passPercent) ||
        a.stage.type != ExerciseType.mixed &&
            a.passPercent != a.stage.passPercent) {
      throw const FormatException('Invalid pass threshold');
    }
    for (final date in a.answerDates.values) {
      DateTime.parse(date);
    }
    if (a.finishedAt != null) DateTime.parse(a.finishedAt!);
    if (a.answerDates.keys.any((k) => !a.answers.containsKey(k))) {
      throw const FormatException('Unmatched answer date');
    }
    final questions = a.stage.questions;
    if (a.index < 0 ||
        a.index > questions.length ||
        a.finished != (a.index == questions.length) ||
        a.answers.length > questions.length ||
        a.finished && a.answers.length != questions.length) {
      throw const FormatException('Invalid attempt');
    }
    for (final e in a.answers.entries) {
      if (!questions.any((q) => q.id == e.key && q.options.contains(e.value))) {
        throw const FormatException('Unknown answer');
      }
    }
    for (var i = 0; i < a.index; i++) {
      if (!a.answers.containsKey(questions[i].id)) {
        throw const FormatException('Missing prior answer');
      }
    }
    if (j['answerIds'] != null) {
      final ids = Map<String, String>.from(j['answerIds'] as Map);
      if (ids.length != a.answers.length ||
          ids.entries.any(
            (e) => !questions.any(
              (q) =>
                  q.id == e.key &&
                  a.answers[q.id] != null &&
                  q.optionId(a.answers[q.id]!) == e.value,
            ),
          )) {
        throw const FormatException('Invalid answer IDs');
      }
    }
    return a;
  }
}

class PathStore extends ChangeNotifier {
  static const key = 'ganpan.path.v1';
  final LearningStore learning;
  String fieldId = 'food';
  final Set<String> completed = {};
  final Map<String, StageAttempt> attempts = {};
  final Map<String, String> active = {};
  String? warning;
  bool recoveryRequired = false;
  Future<void> _writes = Future.value();
  int _sequence = 0;
  bool _disposed = false;
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  PathStore(this.learning) {
    try {
      final raw = learning.prefs.getString(key);
      if (raw == null) {
        return; // Existing v1/v2 marks never imply stage completion.
      }
      final j = jsonDecode(raw) as Map<String, dynamic>;
      if (j['version'] != 1) {
        throw const FormatException('Unknown path version');
      }
      fieldId = j['field'] as String;
      if (!learningFields.any((f) => f.id == fieldId)) {
        throw const FormatException('Unknown field');
      }
      completed.addAll((j['completed'] as List).cast<String>());
      for (final id in completed) {
        stageById(id);
      }
      for (final value in j['attempts'] as List) {
        final a = StageAttempt.fromJson(
          Map<String, dynamic>.from(value as Map),
        );
        attempts[a.id] = a;
      }
      active.addAll(Map<String, String>.from(j['active'] as Map));
      for (final e in active.entries) {
        if (attempts[e.value]?.stageId != e.key) {
          throw const FormatException('Unknown active attempt');
        }
      }
    } catch (_) {
      completed.clear();
      attempts.clear();
      active.clear();
      fieldId = 'food';
      recoveryRequired = true;
      warning = 'Stage data could not be read. Original data is preserved; stage saving is paused. Your existing learning records are unaffected.';
    }
  }
  StageStatus status(LearningStage s) {
    if (completed.contains(s.id)) return StageStatus.completed;
    if (s.prerequisite != null && !completed.contains(s.prerequisite)) {
      return StageStatus.locked;
    }
    final a = attempts[active[s.id]];
    return a != null && !a.finished
        ? StageStatus.inProgress
        : StageStatus.available;
  }

  LearningStage next(String id) => stagesFor(id).firstWhere(
    (s) => !completed.contains(s.id),
    orElse: () => stagesFor(id).last,
  );
  Future<void> selectField(String id) async {
    if (!learningFields.any((f) => f.id == id)) return;
    fieldId = id;
    await save();
  }

  Future<StageAttempt?> start(LearningStage s, {bool retry = false}) async {
    if (recoveryRequired || status(s) == StageStatus.locked) return null;
    fieldId = s.fieldId;
    final previous = attempts[active[s.id]];
    if (previous != null && !retry) {
      await save();
      return previous;
    }
    final a = StageAttempt(
      'stage-${DateTime.now().microsecondsSinceEpoch}-${_sequence++}',
      s.id,
      passPercent: s.type == ExerciseType.mixed
          ? learning.settings['examPassPercent'] as int
          : s.passPercent,
    );
    attempts[a.id] = a;
    active[s.id] = a.id;
    await save();
    return a;
  }

  Future<bool> submit(StageAttempt a, String answer) async {
    if (recoveryRequired || a.finished || a.index >= a.stage.questions.length) {
      return false;
    }
    final q = a.stage.questions[a.index];
    answer = q.options.firstWhere(
      (o) => q.optionId(o) == answer,
      orElse: () => answer,
    );
    if (a.answers.containsKey(q.id) || !q.options.contains(answer)) {
      return false;
    }
    a.answerDates[q.id] = learning.clock().toIso8601String();
    a.answers[q.id] = answer; // Synchronous guard before the first await.
    await save();
    return true;
  }

  Future<void> advance(StageAttempt a) async {
    if (recoveryRequired ||
        a.finished ||
        a.index >= a.stage.questions.length ||
        !a.answers.containsKey(a.stage.questions[a.index].id)) {
      return;
    }
    a.index++;
    if (a.index == a.stage.questions.length) {
      a.finished = true;
      a.finishedAt = learning.clock().toIso8601String();
      if (a.passed) completed.add(a.stageId);
    }
    await save();
    if (a.finished) await syncResult(a);
  }

  Future<void> syncResult(StageAttempt a) async {
    if (a.finished && !a.synced) {
      await learning.recordQuiz(
        a.correct,
        a.stage.questions.length,
        a.missed,
        attemptId: a.id,
        studied: a.stage.questions.map((q) => q.cardId).toSet().toList(),
      );
      if (learning.warning == null && !learning.recoveryRequired) {
        a.synced = true;
        await save();
      }
    }
  }

  Future<void> save() {
    notifyListeners();
    if (recoveryRequired) return Future.value();
    final encoded = jsonEncode({
      'version': 1,
      'field': fieldId,
      'completed': completed.toList(),
      'active': active,
      'attempts': attempts.values.map((a) => a.toJson()).toList(),
    });
    _writes = _writes.then((_) async {
      try {
        final ok = await learning.prefs.setString(key, encoded);
        warning = ok
            ? null
            : 'Could not save stage progress. Keep the app open and try again.';
      } catch (_) {
        warning =
            'Could not save stage progress. Keep the app open and try again.';
      }
      notifyListeners();
    });
    return _writes;
  }

  Future<void> reconcile() async {
    for (final a in attempts.values.where((a) => a.finished).toList()) {
      await syncResult(a);
    }
  }

  Future<void> resetConfirmed() async {
    final raw = learning.prefs.getString(key);
    if (raw != null) {
      await learning.prefs.setString(
        '$key.backup.${DateTime.now().microsecondsSinceEpoch}',
        raw,
      );
    }
    completed.clear();
    attempts.clear();
    active.clear();
    fieldId = 'food';
    recoveryRequired = false;
    warning = null;
    await save();
  }

  Future<void> flush() => _writes;
}
