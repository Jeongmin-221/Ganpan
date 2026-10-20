import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'content.dart';
import 'data/signs.dart';

class LearningStore extends ChangeNotifier {
  final SharedPreferences prefs;
  final Map<String, String> marks = {};
  final List<Map<String, dynamic>> quizzes = [];
  String? warning;
  static const key = 'ganpan.learning.v1';
  LearningStore(this.prefs) {
    try {
      final raw = prefs.getString(key);
      if (raw == null) return;
      final json = jsonDecode(raw) as Map<String, dynamic>;
      if (json['version'] != 1) throw const FormatException('Unknown version');
      final loaded = Map<String, String>.from(json['marks'] as Map);
      for (final entry in loaded.entries) {
        if ([...words, ...signCards].any((w) => w.id == entry.key) &&
            ['known', 'review'].contains(entry.value)) {
          marks[entry.key] = entry.value;
        }
      }
      for (final item in json['quizzes'] as List) {
        final q = Map<String, dynamic>.from(item as Map);
        if (q['correct'] is int && q['total'] is int && q['date'] is String) {
          quizzes.add(q);
        }
      }
    } catch (_) {
      marks.clear();
      quizzes.clear();
      warning = 'Saved data could not be read. A fresh session is available; the old data will be replaced when you save.';
    }
  }
  int get known => marks.values.where((s) => s == 'known').length;
  List<Word> get review => words.where((w) => marks[w.id] == 'review').toList();
  Future<void> mark(String id, String value) async {
    marks[id] = value;
    await save();
  }

  Future<void> recordQuiz(int correct, int total, List<String> missed) async {
    quizzes.add({
      'date': DateTime.now().toIso8601String(),
      'correct': correct,
      'total': total,
      'missed': missed,
    });
    if (quizzes.length > 50) quizzes.removeAt(0);
    for (final id in missed) {
      marks[id] = 'review';
    }
    await save();
  }

  Future<void> save() async {
    try {
      final ok = await prefs.setString(
        key,
        jsonEncode({'version': 1, 'marks': marks, 'quizzes': quizzes}),
      );
      warning = ok ? null : 'Could not save. Progress is only available until you close the app.';
    } catch (_) {
      warning =
          'Could not save. Progress is only available until you close the app.';
    }
    notifyListeners();
  }
}
