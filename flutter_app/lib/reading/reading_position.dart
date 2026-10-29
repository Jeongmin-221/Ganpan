import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/travel_catalog.dart';

/// Reading navigation only. Does not write marks, quiz attempts or progress.
class ReadingPosition {
  final String categoryId;
  final int step;
  final String? signId;
  final double offset;
  final int item;
  const ReadingPosition(
    this.categoryId,
    this.step, {
    this.signId,
    this.offset = 0,
    this.item = 0,
  });
  Map<String, Object?> toJson() => {
    'categoryId': categoryId,
    'step': step,
    'signId': signId,
    'offset': offset,
    if (item > 0) 'item': item,
  };
}

class ReadingPositionStore extends ChangeNotifier {
  static const key = 'ganpan.reading.position.v1';
  final SharedPreferences prefs;
  ReadingPosition? value;
  bool saveFailed = false;
  bool _disposed = false;
  Future<void> _writes = Future.value();
  ReadingPositionStore(this.prefs) {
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
      final step = data['step'] as int;
      if (travelCatalog.category(category) == null || step < 0 || step > 3) {
        return;
      }
      final rawSign = data['signId'];
      final sign =
          rawSign is String &&
              step == 1 &&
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
      );
    } catch (_) {
      // A malformed optional bookmark must not modify the user's stored data.
    }
  }
  Future<bool> record(ReadingPosition next) {
    if (travelCatalog.category(next.categoryId) == null ||
        next.step < 0 ||
        next.step > 3 ||
        !next.offset.isFinite ||
        next.offset < 0 ||
        next.item < 0) {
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
