import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/travel_catalog.dart';
import 'lesson_collection.dart';
import 'category_learning_store.dart';

/// Reading navigation and explicit reading completion. Legacy word marks,
/// graded stages and quiz records are never modified by this store.
class ReadingPosition {
  final String categoryId;
  final int step;
  final String? signId;
  final double offset;
  final int item;
  final String conversationSection;
  final String? sourceSignId;
  const ReadingPosition(
    this.categoryId,
    this.step, {
    this.signId,
    this.offset = 0,
    this.item = 0,
    this.conversationSection = 'expressions',
    this.sourceSignId,
  });
  Map<String, Object?> toJson() => {
    'version': 2,
    'categoryId': categoryId,
    'step': step,
    'signId': signId,
    'offset': offset,
    if (item > 0) 'item': item,
    if (step == 2) 'conversationSection': conversationSection,
    if (sourceSignId != null) 'sourceSignId': sourceSignId,
  };
}

class ReadingPositionStore extends ChangeNotifier {
  static const key = 'ganpan.reading.position.v1';
  static const progressKey = 'ganpan.reading.progress.v2';
  static const bookmarksKey = 'ganpan.reading.bookmarks.v1';
  final SharedPreferences prefs;
  late final collection = LessonCollection(prefs);
  late final integrated = CategoryLearningStore(prefs);
  ReadingPosition? value;
  bool saveFailed = false;
  bool _disposed = false;
  bool _progressBlocked = false;
  bool _bookmarksBlocked = false;
  final Map<String, ReadingPosition> _positions = {};
  ReadingPosition? forCategory(String category) =>
      value?.categoryId == category ? value : _positions[category];
  Future<void> _writes = Future.value();
  final Map<String, Set<int>> _completed = {};
  Set<int> completedPhases(String category) => Set.unmodifiable({
    ...?_completed[category],
    for (var i = 0; i < 3; i++)
      if (collection.phaseComplete(category, i)) i,
  });
  ReadingPositionStore(this.prefs) {
    collection.addListener(_collectionChanged);
    integrated.addListener(_collectionChanged);
    try {
      final raw = prefs.get(bookmarksKey);
      if (raw != null) {
        final data = jsonDecode(raw as String) as Map;
        if (data['version'] != 1 || data['categories'] is! Map) {
          throw const FormatException();
        }
        for (final entry in (data['categories'] as Map).entries) {
          final p = entry.value as Map;
          final category = entry.key as String;
          final phase = p['step'] as int;
          if (travelCatalog.category(category) == null ||
              p['categoryId'] != category ||
              phase < 0 ||
              phase > 2 ||
              p['version'] != 2) {
            throw const FormatException();
          }
          _positions[category] = ReadingPosition(
            category,
            phase,
            item: (p['item'] as int? ?? 0).clamp(0, 99999),
            offset: p['offset'] is num && (p['offset'] as num).isFinite
                ? (p['offset'] as num).toDouble().clamp(0, double.infinity)
                : 0,
            signId:
                phase == 0 &&
                    p['signId'] is String &&
                    travelCatalog.sign(category, p['signId']) != null
                ? p['signId'] as String
                : null,
            sourceSignId:
                p['sourceSignId'] is String &&
                    travelCatalog.sign(category, p['sourceSignId']) != null
                ? p['sourceSignId'] as String
                : null,
            conversationSection: p['conversationSection'] == 'dialogues'
                ? 'dialogues'
                : 'expressions',
          );
        }
      }
    } catch (_) {
      _positions.clear();
      _bookmarksBlocked = true;
    }
    try {
      final raw = prefs.getString(progressKey);
      if (raw != null) {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        if (data['version'] == 2 && data['categories'] is Map) {
          for (final entry in (data['categories'] as Map).entries) {
            if (entry.key is! String ||
                travelCatalog.category(entry.key as String) == null) {
              throw const FormatException('Unknown reading category');
            } else {
              final values = entry.value as List;
              if (values.any(
                (phase) => phase is! int || phase < 0 || phase > 2,
              )) {
                throw const FormatException('Invalid reading phase');
              }
              _completed[entry.key] = values.cast<int>().toSet();
            }
          }
        } else {
          _progressBlocked = true;
        }
      }
    } catch (_) {
      _completed.clear();
      _progressBlocked = true;
      // Optional progress must never reset legacy marks, quiz or stage data.
    }
    try {
      final raw = prefs.get(key);
      if (raw is! String) return;
      final data = jsonDecode(raw);
      if (data is! Map ||
          data['categoryId'] is! String ||
          data['step'] is! int) {
        return;
      }
      final category = data['categoryId'] as String;
      final savedStep = data['step'] as int;
      final version = data['version'] ?? 1;
      if ((version != 1 && version != 2) ||
          travelCatalog.category(category) == null ||
          savedStep < 0 ||
          savedStep > (version == 1 ? 3 : 2)) {
        return;
      }
      // Legacy: words=0, signs=1, sentences=2, dialogue=3. Read without
      // rewriting the old record; persist the new schema only on navigation.
      final step = version == 1
          ? switch (savedStep) {
              0 => 1,
              1 => 0,
              _ => 2,
            }
          : savedStep;
      final rawSign = data['signId'];
      final sign =
          rawSign is String &&
              step == 0 &&
              travelCatalog.sign(category, rawSign) != null
          ? rawSign
          : null;
      final rawOffset = data['offset'];
      final offset = rawOffset is num && rawOffset.isFinite && rawOffset >= 0
          ? rawOffset.toDouble()
          : 0.0;
      final rawItem = data['item'];
      final item = rawItem is int && rawItem >= 0 ? rawItem : 0;
      value = ReadingPosition(
        category,
        step,
        signId: sign,
        offset: offset,
        item: item,
        conversationSection:
            version == 1 && savedStep == 3 ||
                data['conversationSection'] == 'dialogues'
            ? 'dialogues'
            : 'expressions',
        sourceSignId:
            data['sourceSignId'] is String &&
                travelCatalog.sign(category, data['sourceSignId'] as String) !=
                    null
            ? data['sourceSignId'] as String
            : sign,
      );
      _positions.putIfAbsent(category, () => value!);
    } catch (_) {
      // A malformed optional bookmark must not modify the user's stored data.
    }
  }
  Future<bool> record(ReadingPosition next) {
    if (travelCatalog.category(next.categoryId) == null ||
        next.step < 0 ||
        next.step > 2 ||
        !next.offset.isFinite ||
        next.offset < 0 ||
        next.item < 0 ||
        (next.signId != null &&
            (next.step != 0 ||
                travelCatalog.sign(next.categoryId, next.signId!) == null)) ||
        (next.sourceSignId != null &&
            travelCatalog.sign(next.categoryId, next.sourceSignId!) == null) ||
        !const [
          'expressions',
          'dialogues',
        ].contains(next.conversationSection)) {
      return Future.value(false);
    }
    value = next;
    _positions[next.categoryId] = next;
    final positions = {..._positions};
    if (!_disposed) notifyListeners();
    var ok = false;
    _writes = _writes.then((_) async {
      try {
        ok = await prefs.setString(key, jsonEncode(next.toJson()));
        if (ok && !_bookmarksBlocked) {
          ok = await prefs.setString(
            bookmarksKey,
            jsonEncode({
              'version': 1,
              'categories': {
                for (final e in positions.entries) e.key: e.value.toJson(),
              },
            }),
          );
        } else if (_bookmarksBlocked) {
          ok = false;
        }
      } catch (_) {
        ok = false;
      }
      if (!_disposed && saveFailed == ok) {
        saveFailed = !ok;
        notifyListeners();
      }
    });
    return _writes.then((_) => ok);
  }

  Future<bool> completePhase(String category, int phase) {
    if (_progressBlocked) {
      saveFailed = true;
      if (!_disposed) notifyListeners();
      return Future.value(false);
    }
    if (travelCatalog.category(category) == null || phase < 0 || phase > 2) {
      return Future.value(false);
    }
    var ok = false;
    _writes = _writes.then((_) async {
      final previous = {...?_completed[category]};
      (_completed[category] ??= {}).add(phase);
      try {
        ok = await prefs.setString(
          progressKey,
          jsonEncode({
            'version': 2,
            'categories': {
              for (final entry in _completed.entries)
                entry.key: entry.value.toList()..sort(),
            },
          }),
        );
      } catch (_) {
        ok = false;
      }
      if (!ok) {
        if (previous.isEmpty) {
          _completed.remove(category);
        } else {
          _completed[category] = previous;
        }
        try {
          await prefs.reload();
        } catch (_) {
          /* Failure stays visible. */
        }
      }
      if (!_disposed) {
        saveFailed = !ok;
        notifyListeners();
      }
    });
    return _writes.then((_) => ok);
  }

  @override
  void dispose() {
    _disposed = true;
    collection.removeListener(_collectionChanged);
    collection.dispose();
    integrated.removeListener(_collectionChanged);
    integrated.dispose();
    super.dispose();
  }

  Future<void> get pendingWrites => _writes;

  void _collectionChanged() {
    if (!_disposed) notifyListeners();
  }
}

class ReadingScope extends InheritedWidget {
  final ReadingPositionStore store;
  const ReadingScope({super.key, required this.store, required super.child});
  static ReadingPositionStore? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ReadingScope>()?.store;
  @override
  bool updateShouldNotify(ReadingScope oldWidget) => store != oldWidget.store;
}
