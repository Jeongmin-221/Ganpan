import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/travel_catalog.dart';
import 'integrated_cards.dart';

Map<String, String> _days(Object? value) {
  if (value == null) return const {};
  if (value is! Map ||
      value.entries.any((e) => e.key is! String || e.value is! String)) {
    throw const FormatException();
  }
  return Map<String, String>.from(value);
}

Map<String, Set<String>> _parts(Object? value) {
  if (value == null) return const {};
  if (value is! Map || value.keys.any((k) => k is! String)) {
    throw const FormatException();
  }
  return {for (final e in value.entries) e.key as String: _strings(e.value)};
}

String dayKey(DateTime time) =>
    '${time.year.toString().padLeft(4, '0')}-'
    '${time.month.toString().padLeft(2, '0')}-'
    '${time.day.toString().padLeft(2, '0')}';

Set<String> _strings(Object? value) {
  if (value is! List || value.any((v) => v is! String)) {
    throw const FormatException();
  }
  return Set<String>.from(value);
}

class CategoryTest {
  final String signature;
  final List<String> queue;
  final Set<String> correct;
  final int cursor, wrong;
  final String? choice;
  final bool passed;
  const CategoryTest(
    this.signature,
    this.queue, {
    this.correct = const {},
    this.cursor = 0,
    this.wrong = 0,
    this.choice,
    this.passed = false,
  });
  bool get finished => cursor >= queue.length;
  CategoryTest copy({
    List<String>? queue,
    Set<String>? correct,
    int? cursor,
    int? wrong,
    String? choice,
    bool? passed,
  }) => CategoryTest(
    signature,
    queue ?? this.queue,
    correct: correct ?? this.correct,
    cursor: cursor ?? this.cursor,
    wrong: wrong ?? this.wrong,
    choice: choice,
    passed: passed ?? this.passed,
  );
  Map<String, Object?> toJson() => {
    'signature': signature,
    'queue': queue,
    'correct': correct.toList(),
    'cursor': cursor,
    'wrong': wrong,
    'choice': choice,
    'passed': passed,
  };
  factory CategoryTest.fromJson(Map data) {
    final queue = _strings(data['queue']).toList();
    final cursor = data['cursor'] as int, wrong = data['wrong'] as int;
    if (queue.isEmpty ||
        cursor < 0 ||
        cursor > queue.length ||
        wrong < 0 ||
        data['passed'] is! bool) {
      throw const FormatException();
    }
    return CategoryTest(
      data['signature'] as String,
      queue,
      correct: _strings(data['correct']),
      cursor: cursor,
      wrong: wrong,
      choice: data['choice'] as String?,
      passed: data['passed'] as bool,
    );
  }
}

class CategoryLearning {
  final Set<String> completed, earned;

  /// Local calendar day (yyyy-mm-dd) on which each card was first completed.
  /// Older records have no dates; they never count toward today's goal.
  final Map<String, String> completedOn;

  /// Learning parts (see [cardParts]) checked off on cards that are not
  /// completed yet. Completed cards always count as fully learned, so their
  /// entries are dropped; older records simply have none.
  final Map<String, Set<String>> parts;
  final String? position;
  final double offset;
  final CategoryTest? test;
  const CategoryLearning({
    this.completed = const {},
    this.earned = const {},
    this.completedOn = const {},
    this.parts = const {},
    this.position,
    this.offset = 0,
    this.test,
  });
  Map<String, Object?> toJson() => {
    'completed': completed.toList(),
    'earned': earned.toList(),
    if (completedOn.isNotEmpty) 'completedOn': completedOn,
    if (parts.isNotEmpty)
      'parts': {for (final e in parts.entries) e.key: e.value.toList()},
    'position': position,
    'offset': offset,
    if (test != null) 'test': test!.toJson(),
  };
  factory CategoryLearning.fromJson(Map data) {
    final offset = (data['offset'] as num).toDouble();
    if (!offset.isFinite || offset < 0) throw const FormatException();
    return CategoryLearning(
      completed: _strings(data['completed']),
      earned: _strings(data['earned']),
      completedOn: _days(data['completedOn']),
      parts: _parts(data['parts']),
      position: data['position'] as String?,
      offset: offset,
      test: data['test'] == null
          ? null
          : CategoryTest.fromJson(data['test'] as Map),
    );
  }
}

/// V2 integrated learning never reinterprets the old per-item quiz collection,
/// reading phases or manual saves. Completion, test and awards are distinct.
class CategoryLearningStore extends ChangeNotifier {
  static const key = 'ganpan.integrated.learning.v1';
  final SharedPreferences prefs;
  final TravelCatalog catalog;
  final Map<String, CategoryLearning> _states = {};
  late final Map<String, List<IntegratedCard>> _cards = {
    for (final c in catalog.categories) c.id: integratedCards(catalog, c.id),
  };
  late final Map<String, List<IntegratedQuestion>> _questions = {
    for (final c in catalog.categories)
      c.id: integratedQuestions(catalog, c.id),
  };
  final DateTime Function() now;
  bool _blocked = false, _disposed = false;
  bool saveFailed = false;
  String? lastCategory;
  Future<void> _writes = Future.value();
  CategoryLearningStore(
    this.prefs, {
    TravelCatalog? catalog,
    DateTime Function()? now,
  }) : catalog = catalog ?? travelCatalog,
       now = now ?? DateTime.now {
    try {
      final raw = prefs.get(key);
      if (raw == null) return;
      final data = jsonDecode(raw as String) as Map;
      if (data['version'] != 1 || data['categories'] is! Map) {
        throw const FormatException();
      }
      for (final entry in (data['categories'] as Map).entries) {
        _states[entry.key as String] = CategoryLearning.fromJson(
          entry.value as Map,
        );
      }
      lastCategory = data['lastCategory'] as String?;
    } catch (_) {
      _states.clear();
      _blocked = true;
      saveFailed = true;
    }
  }
  CategoryLearning state(String category) =>
      _states[category] ?? const CategoryLearning();
  List<IntegratedCard> cards(String category) => _cards[category] ?? const [];
  List<IntegratedQuestion> questions(String category) =>
      _questions[category] ?? const [];
  Set<String> completed(String category) =>
      state(category).completed
          .intersection(cards(category).map((c) => c.id).toSet());
  Set<String> earned(String category) =>
      state(category).earned
          .intersection(cards(category).map((c) => c.id).toSet());
  double progress(String category) => cards(category).isEmpty
      ? 0
      : completed(category).length / cards(category).length;
  bool ready(String category) =>
      cards(category).isNotEmpty &&
      completed(category).length == cards(category).length;
  String signature(String category) => jsonEncode([
    cards(category).map((c) => c.id).toList(),
    questions(category).map((q) => '${q.id}:${q.target.key}').toList(),
  ]);
  CategoryTest? session(String category) {
    final test = state(category).test;
    if (test == null || test.signature != signature(category)) return null;
    final known = {for (final q in questions(category)) q.id: q};
    if (!test.correct.every(known.containsKey) ||
        !test.queue.every(known.containsKey)) {
      return null;
    }
    if (!test.finished && test.choice != null) {
      final question = known[test.queue[test.cursor]]!;
      if (!question.accepts(test.choice!) ||
          (question.correct(test.choice!) &&
              !test.correct.contains(question.id))) {
        return null;
      }
    }
    if (test.passed &&
        (!test.finished ||
            !ready(category) ||
            !known.keys.every(test.correct.contains) ||
            earned(category).length != cards(category).length)) {
      return null;
    }
    return test;
  }

  /// Cards first completed today across every category.
  int get todayCount {
    final today = dayKey(now());
    return _states.values
        .expand((s) => s.completedOn.values)
        .where((day) => day == today)
        .length;
  }

  /// First unfinished card after [from], wrapping to the start.
  int? nextUnfinished(String category, int from) {
    final list = cards(category);
    final done = completed(category);
    for (var step = 1; step <= list.length; step++) {
      final i = (from + step) % list.length;
      if (!done.contains(list[i].id)) return i;
    }
    return null;
  }

  /// Parts of [card] learned so far. Completed cards count as fully learned;
  /// unfinished cards only count parts that were explicitly checked.
  Set<String> partsDone(String category, IntegratedCard card) {
    final all = cardParts(card);
    if (completed(category).contains(card.id)) return all.toSet();
    return (state(category).parts[card.id] ?? const <String>{}).intersection(
      all.toSet(),
    );
  }

  bool testAvailable(String category) =>
      questions(category).isNotEmpty &&
      cards(category)
          .every((card) => questions(category).any((q) => q.cardId == card.id));

  Future<bool> _commit(
    String category,
    CategoryLearning? Function(CategoryLearning) change, {
    bool bookmark = false,
  }) {
    if (_blocked || !catalog.categories.any((c) => c.id == category)) {
      return Future.value(false);
    }
    var ok = false;
    final write = _writes.then((_) async {
      final next = change(state(category));
      if (next == null) return;
      final states = {..._states, category: next};
      try {
        ok = await prefs.setString(
          key,
          jsonEncode({
            'version': 1,
            'lastCategory': bookmark ? category : lastCategory,
            'categories': {
              for (final e in states.entries) e.key: e.value.toJson(),
            },
          }),
        );
      } catch (_) {
        ok = false;
      }
      if (ok) {
        _states[category] = next;
        if (bookmark) lastCategory = category;
      } else {
        try {
          await prefs.reload();
        } catch (_) {
          /* Remain retryable. */
        }
      }
      saveFailed = !ok;
      if (!_disposed) notifyListeners();
    });
    _writes = write;
    return write.then((_) => ok);
  }

  Future<bool> remember(String category, String cardId, double offset) =>
      _commit(category, (old) {
        if (!cards(category).any((c) => c.id == cardId) ||
            !offset.isFinite ||
            offset < 0) {
          return null;
        }
        return CategoryLearning(
          completed: old.completed,
          completedOn: old.completedOn,
          parts: old.parts,
          earned: old.earned,
          position: cardId,
          offset: offset,
          test: old.test,
        );
      }, bookmark: true);
  Future<bool> complete(String category, String cardId) =>
      _commit(category, (old) {
        if (!cards(category).any((c) => c.id == cardId)) return null;
        return CategoryLearning(
          completed: {...old.completed, cardId},
          completedOn: old.completed.contains(cardId)
              ? old.completedOn
              : {...old.completedOn, cardId: dayKey(now())},
          parts: {...old.parts}..remove(cardId),
          earned: old.earned,
          position: old.position,
          offset: old.offset,
          test: old.test,
        );
      });

  /// Checks off one learning part of an unfinished card. When every part the
  /// card really has is checked, the card is completed in the same write.
  Future<bool> completePart(String category, String cardId, String part) =>
      _commit(category, (old) {
        final card = cards(category).where((c) => c.id == cardId).firstOrNull;
        if (card == null ||
            !cardParts(card).contains(part) ||
            old.completed.contains(cardId) ||
            (old.parts[cardId]?.contains(part) ?? false)) {
          return null;
        }
        final checked = {...?old.parts[cardId], part};
        final all = cardParts(card).every(checked.contains);
        return CategoryLearning(
          completed: all ? {...old.completed, cardId} : old.completed,
          completedOn: all
              ? {...old.completedOn, cardId: dayKey(now())}
              : old.completedOn,
          parts: all
              ? ({...old.parts}..remove(cardId))
              : {...old.parts, cardId: checked},
          earned: old.earned,
          position: old.position,
          offset: old.offset,
          test: old.test,
        );
      });
  Future<bool> startTest(String category) => _commit(category, (old) {
    if (!ready(category) || !testAvailable(category)) return null;
    final current = session(category);
    final test = current != null && !current.passed
        ? current
        : CategoryTest(
            signature(category),
            questions(category).map((q) => q.id).toList(),
          );
    return CategoryLearning(
      completed: old.completed,
      completedOn: old.completedOn,
      parts: old.parts,
      earned: old.earned,
      position: old.position,
      offset: old.offset,
      test: test,
    );
  });
  Future<bool> submit(String category, String answer) => _commit(category, (
    old,
  ) {
    final test = session(category);
    if (test == null || test.finished || test.passed || test.choice != null) {
      return null;
    }
    final q = questions(category)
        .where((q) => q.id == test.queue[test.cursor])
        .firstOrNull;
    if (q == null || !q.accepts(answer)) return null;
    return CategoryLearning(
      completed: old.completed,
      completedOn: old.completedOn,
      parts: old.parts,
      earned: old.earned,
      position: old.position,
      offset: old.offset,
      test: test.copy(
        choice: answer,
        correct: {...test.correct, if (q.correct(answer)) q.id},
        wrong: test.wrong + (q.correct(answer) ? 0 : 1),
      ),
    );
  });
  Future<bool> advance(String category) => _commit(category, (old) {
    final test = session(category);
    if (test == null || test.finished || test.choice == null || test.passed) {
      return null;
    }
    return CategoryLearning(
      completed: old.completed,
      completedOn: old.completedOn,
      parts: old.parts,
      earned: old.earned,
      position: old.position,
      offset: old.offset,
      test: test.copy(cursor: test.cursor + 1),
    );
  });
  Future<bool> retry(String category) => _commit(category, (old) {
    final test = session(category);
    final remaining = questions(category)
        .where((q) => !(test?.correct.contains(q.id) ?? false))
        .map((q) => q.id)
        .toList();
    if (test == null || !test.finished || remaining.isEmpty || test.passed) {
      return null;
    }
    return CategoryLearning(
      completed: old.completed,
      completedOn: old.completedOn,
      parts: old.parts,
      earned: old.earned,
      position: old.position,
      offset: old.offset,
      test: test.copy(queue: remaining, cursor: 0),
    );
  });
  Future<bool> collect(String category) => _commit(category, (old) {
    final test = session(category);
    if (!ready(category) ||
        !testAvailable(category) ||
        test == null ||
        !test.finished ||
        !questions(category).every((q) => test.correct.contains(q.id))) {
      return null;
    }
    return CategoryLearning(
      completed: old.completed,
      completedOn: old.completedOn,
      parts: old.parts,
      earned: {...old.earned, ...cards(category).map((c) => c.id)},
      position: old.position,
      offset: old.offset,
      test: test.copy(passed: true),
    );
  });
  Future<void> get pendingWrites => _writes;
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
