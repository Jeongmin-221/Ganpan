import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../content.dart';
import '../data/travel_catalog.dart';

/// Stable content references. Acquired cards are independent of manual saves,
/// legacy word marks, reading bookmarks and graded path achievements.
class LessonCard {
  final String categoryId, section;
  final int phase;
  final Word? word;
  final TravelDialogue? dialogue;
  const LessonCard(
    this.categoryId,
    this.phase,
    this.section, {
    this.word,
    this.dialogue,
  });
  String get contentId => dialogue?.id ?? word!.id;
  String get key => '$categoryId/$phase/$section/$contentId';
  String get korean => dialogue == null
      ? phase == 2
            ? word!.example
            : word!.ko
      : dialogue!.lines.map((line) => travelCatalog.lineText(line)).join('\n');
}

List<LessonCard> lessonCards(
  TravelCatalog catalog,
  String category,
  int phase, {
  String section = 'expressions',
}) => switch (phase) {
  0 => [
    for (final w in catalog.signsFor(category))
      LessonCard(category, 0, 'signs', word: w),
  ],
  1 => [
    for (final w in catalog.wordsFor(category))
      LessonCard(category, 1, 'words', word: w),
  ],
  _ =>
    section == 'dialogues'
        ? [
            for (final d in catalog.dialoguesFor(category))
              LessonCard(category, 2, 'dialogues', dialogue: d),
          ]
        : [
            for (final w in catalog.sentencesFor(category))
              LessonCard(category, 2, 'expressions', word: w),
          ],
};

class CardResult {
  final int correct, wrong;
  final DateTime? acquiredAt;
  const CardResult({this.correct = 0, this.wrong = 0, this.acquiredAt});
  bool get acquired => acquiredAt != null;
  Map<String, Object?> toJson() => {
    'correct': correct,
    'wrong': wrong,
    if (acquiredAt != null) 'acquiredAt': acquiredAt!.toIso8601String(),
  };
}

class LessonCollection extends ChangeNotifier {
  static const storageKey = 'ganpan.learning.cards.v1';
  final SharedPreferences prefs;
  final TravelCatalog catalog;
  final DateTime Function() now;
  final Map<String, CardResult> _results = {};
  late final Map<String, LessonCard> _cards = {
    for (final c in catalog.categories)
      for (final phase in [0, 1, 2])
        for (final section
            in phase == 2 ? ['expressions', 'dialogues'] : ['expressions'])
          for (final card in lessonCards(
            catalog,
            c.id,
            phase,
            section: section,
          ))
            card.key: card,
  };
  Future<void> _writes = Future.value();
  bool _blocked = false, _disposed = false;
  bool saveFailed = false;

  LessonCollection(
    this.prefs, {
    TravelCatalog? catalog,
    DateTime Function()? now,
  }) : catalog = catalog ?? travelCatalog,
       now = now ?? DateTime.now {
    try {
      final raw = prefs.get(storageKey);
      if (raw == null) return;
      final data = jsonDecode(raw as String) as Map;
      if (data['version'] != 1 || data['cards'] is! Map) {
        throw const FormatException();
      }
      for (final entry in (data['cards'] as Map).entries) {
        final value = entry.value as Map;
        final correct = value['correct'], wrong = value['wrong'];
        final acquired = value['acquiredAt'] == null
            ? null
            : DateTime.parse(value['acquiredAt'] as String);
        if (entry.key is! String ||
            correct is! int ||
            wrong is! int ||
            correct < 0 ||
            wrong < 0 ||
            (acquired != null && correct == 0) ||
            (acquired == null && correct > 0)) {
          throw const FormatException();
        }
        // Keep records for retired content too, without exposing missing cards.
        _results[entry.key as String] = CardResult(
          correct: correct,
          wrong: wrong,
          acquiredAt: acquired,
        );
      }
    } catch (_) {
      _results.clear();
      _blocked = true;
      saveFailed = true;
      // Unknown/corrupt data is preserved verbatim, never replaced by defaults.
    }
  }

  CardResult result(LessonCard card) =>
      _results[card.key] ?? const CardResult();
  List<LessonCard> get acquired => [
    for (final key in _results.keys)
      if (_results[key]!.acquired && _cards.containsKey(key)) _cards[key]!,
  ];
  int get todayCount {
    final date = now();
    return _results.values.where((r) {
      final d = r.acquiredAt?.toLocal();
      return d != null &&
          d.year == date.year &&
          d.month == date.month &&
          d.day == date.day;
    }).length;
  }

  bool phaseComplete(String category, int phase) {
    final cards = _cards.values.where(
      (c) => c.categoryId == category && c.phase == phase,
    );
    return cards.isNotEmpty && cards.every((c) => result(c).acquired);
  }

  /// Serialized, non-optimistic commit. A checkmark is published only after the
  /// native write succeeds. Retries never duplicate acquisition or its date.
  Future<bool> answer(LessonCard card, {required bool correct}) {
    if (_blocked || !_cards.containsKey(card.key)) return Future.value(false);
    var ok = false;
    final write = _writes.then((_) async {
      final previous = result(card);
      final next = CardResult(
        correct: previous.correct + (correct ? 1 : 0),
        wrong: previous.wrong + (correct ? 0 : 1),
        acquiredAt: previous.acquiredAt ?? (correct ? now() : null),
      );
      final snapshot = {..._results, card.key: next};
      try {
        ok = await prefs.setString(
          storageKey,
          jsonEncode({
            'version': 1,
            'cards': {
              for (final e in snapshot.entries) e.key: e.value.toJson(),
            },
          }),
        );
      } catch (_) {
        ok = false;
      }
      if (ok) {
        _results[card.key] = next;
      } else {
        // SharedPreferences may optimistically update its own in-memory cache.
        try {
          await prefs.reload();
        } catch (_) {
          /* Keep retry available. */
        }
      }
      saveFailed = !ok;
      if (!_disposed) notifyListeners();
    });
    _writes = write;
    return write.then((_) => ok);
  }

  Future<void> get pendingWrites => _writes;
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// One short, source-backed check per card. Localized duplicates and equivalent
/// Korean prompts are removed before choosing distractors; no text is invented.
class LessonQuestion {
  final LessonCard card;
  final List<LessonCard> options;
  const LessonQuestion(this.card, this.options);
  bool isCorrect(String key) => key == card.key;
  static LessonQuestion? create(
    LessonCard card,
    Iterable<LessonCard> pool,
    String Function(LessonCard) label,
  ) {
    final answer = label(card).trim();
    if (answer.isEmpty) return null;
    final seen = {answer.toLowerCase()};
    final options = <LessonCard>[card];
    for (final candidate in pool) {
      final value = label(candidate).trim();
      if (candidate.key == card.key ||
          candidate.korean == card.korean ||
          value.isEmpty ||
          !seen.add(value.toLowerCase())) {
        continue;
      }
      options.add(candidate);
      if (options.length == 3) break;
    }
    if (options.length < 2) return null;
    final shift = card.key.codeUnits.fold(0, (a, b) => a + b) % options.length;
    return LessonQuestion(card, [
      ...options.skip(shift),
      ...options.take(shift),
    ]);
  }
}
