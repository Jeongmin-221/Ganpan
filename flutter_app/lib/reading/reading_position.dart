import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/travel_catalog.dart';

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
  final SharedPreferences prefs;
  ReadingPosition? value;
  bool saveFailed = false;
  bool _disposed = false;
  bool _progressBlocked = false;
  Future<void> _writes = Future.value();
  final Map<String, Set<int>> _completed = {};
  Set<int> completedPhases(String category) =>
      Set.unmodifiable(_completed[category] ?? const <int>{});
  ReadingPositionStore(this.prefs) {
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
    if (!_disposed) notifyListeners();
    var ok = false;
    _writes = _writes.then((_) async {
      try {
        ok = await prefs.setString(key, jsonEncode(next.toJson()));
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
    super.dispose();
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
