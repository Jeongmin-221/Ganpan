import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../content.dart';
import '../data/expanded_content.dart';
import '../learning_store.dart';

const extraTravelWords = [
  Word(
    'travel:help',
    '도와주세요',
    'Please help me',
    'dowajuseyo',
    'Everyday',
    '도와주세요.',
    'Please help me.',
  ),
  Word(
    'travel:slowly',
    '천천히 말해 주세요',
    'Please speak slowly',
    'cheoncheonhi malhae juseyo',
    'Everyday',
    '천천히 말해 주세요.',
    'Please speak slowly.',
  ),
  Word(
    'travel:card',
    '카드로 결제할게요',
    'I will pay by card',
    'kadeuro gyeoljehalgeyo',
    'Shopping',
    '카드로 결제할게요.',
    'I will pay by card.',
  ),
  Word(
    'travel:airport',
    '공항에 가고 싶어요',
    'I would like to go to the airport',
    'gonghange gago sipeoyo',
    'Transport',
    '공항에 가고 싶어요.',
    'I would like to go to the airport.',
  ),
];
final travelBasics = [...words, ...extraTravelWords, ...expandedVocabulary];

class SavedPhrase {
  final String id, ko, en;
  final DateTime savedAt;
  final String? engine, origin;
  const SavedPhrase(
    this.id,
    this.ko,
    this.en,
    this.savedAt, {
    this.engine,
    this.origin,
  });
  Word get word => Word(id, ko, en, '', 'Saved translations', ko, en);
  Map<String, dynamic> toJson() => {
    'id': id,
    'ko': ko,
    'en': en,
    'savedAt': savedAt.toIso8601String(),
    if (engine != null) 'engine': engine,
    if (origin != null) 'origin': origin,
  };
}

enum PhraseSave { saved, duplicate, failed }

class TravelStore extends ChangeNotifier {
  static const key = 'ganpan.travel.v1';
  final SharedPreferences prefs;
  final LearningStore? legacy;
  final DateTime Function() clock;
  final saved = <SavedPhrase>[];
  final states = <String, Map<String, dynamic>>{};
  bool _disposed = false, _blocked = false;
  String? warning;
  static Future<void>? _pendingWrite;
  TravelStore(this.prefs, {this.legacy, DateTime Function()? clock})
    : clock = clock ?? DateTime.now {
    _read();
  }
  void _read() {
    final raw = prefs.get(key);
    if (raw == null) {
      saved.clear();
      states.clear();
      _blocked = false;
      warning = null;
      return;
    }
    try {
      if (raw is! String) throw const FormatException('Invalid record type');
      final j = jsonDecode(raw) as Map<String, dynamic>;
      if (j['version'] != 1) throw const FormatException('Unknown version');
      final loaded = <SavedPhrase>[];
      for (final value in j['saved'] as List) {
        final v = Map<String, dynamic>.from(value as Map);
        final ko = v['ko'] as String,
            en = v['en'] as String,
            id = v['id'] as String;
        if (!id.startsWith('saved:') ||
            ko.trim().isEmpty ||
            en.trim().isEmpty) {
          throw const FormatException('Invalid phrase');
        }
        if (loaded.any((p) => p.id == id || pair(p.ko, p.en) == pair(ko, en))) {
          throw const FormatException('Duplicate phrase');
        }
        loaded.add(
          SavedPhrase(
            id,
            ko,
            en,
            DateTime.parse(v['savedAt'] as String),
            engine:
                v['engine'] is String &&
                    (v['engine'] as String).trim().isNotEmpty
                ? v['engine'] as String
                : null,
            origin:
                v['origin'] is String &&
                    (v['origin'] as String).trim().isNotEmpty
                ? v['origin'] as String
                : null,
          ),
        );
      }
      final loadedStates = <String, Map<String, dynamic>>{};
      for (final item in (j['states'] as Map).entries) {
        final v = Map<String, dynamic>.from(item.value as Map);
        if (v['learned'] is! bool ||
            v['review'] is! bool ||
            v['attempts'] is! int ||
            v['correct'] is! int) {
          throw const FormatException('Invalid state');
        }
        loadedStates[item.key as String] = v;
      }
      saved
        ..clear()
        ..addAll(loaded);
      states
        ..clear()
        ..addAll(loadedStates);
      _blocked = false;
      warning = null;
    } catch (_) {
      _blocked = true;
      warning = 'Travel records could not be read. Existing data is preserved; saving is disabled.';
    }
  }

  static String pair(String ko, String en) =>
      '${ko.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase()}\u0000${en.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase()}';
  List<Word> get cards => [...saved.map((p) => p.word), ...travelBasics];
  Map<String, dynamic> state(String id) =>
      states[id] ??
      {
        'learned': legacy?.marks[id] == 'known',
        'review': legacy?.marks[id] == 'review',
        'attempts': 0,
        'correct': 0,
      };
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  Future<bool> _mutate(void Function() change, {bool Function()? canApply}) {
    var ok = false;
    final previous = _pendingWrite;
    Future<void> run() async {
      // Read the latest shared cache under the queue, preserving other keys.
      // A late screen save must not overwrite another screen's new phrase.
      _read();
      if (_blocked || (canApply != null && !canApply())) return;
      final oldSaved = List<SavedPhrase>.of(saved),
          oldStates = {
            for (final e in states.entries)
              e.key: Map<String, dynamic>.of(e.value),
          };
      change();
      try {
        if (!await prefs.setString(
          key,
          jsonEncode({
            'version': 1,
            'saved': saved.map((p) => p.toJson()).toList(),
            'states': states,
          }),
        )) {
          throw StateError('Save failed');
        }
        warning = null;
        ok = true;
      } catch (_) {
        saved
          ..clear()
          ..addAll(oldSaved);
        states
          ..clear()
          ..addAll(oldStates);
        // setString also changes the package's in-memory cache before I/O.
        // Restore that cache from durable storage after a rejected write.
        try {
          await prefs.reload();
        } catch (_) {
          /* Keep the failure visible. */
        }
        warning = 'Could not save travel records. Please retry.';
      }
      _notify();
    }

    final op = previous == null ? run() : previous.then((_) => run());
    late Future<void> pending;
    pending = op
        .catchError((_) {
          warning = 'Could not save travel records.';
          _notify();
        })
        .whenComplete(() {
          if (identical(_pendingWrite, pending)) _pendingWrite = null;
        });
    _pendingWrite = pending;
    return pending.then((_) => ok);
  }

  Future<PhraseSave> add(
    String ko,
    String en, {
    String? engine,
    String? origin,
  }) async {
    ko = ko.trim();
    en = en.trim();
    if (ko.isEmpty || en.isEmpty || ko.length > 4000 || en.length > 4000) {
      return PhraseSave.failed;
    }
    var duplicate = false;
    final ok = await _mutate(() {
      duplicate = saved.any((p) => pair(p.ko, p.en) == pair(ko, en));
      if (!duplicate) {
        final date = clock();
        saved.insert(
          0,
          SavedPhrase(
            'saved:${date.microsecondsSinceEpoch}:${saved.length}',
            ko,
            en,
            date,
            engine: engine,
            origin: origin,
          ),
        );
      }
    });
    return !ok
        ? PhraseSave.failed
        : duplicate
        ? PhraseSave.duplicate
        : PhraseSave.saved;
  }

  Future<bool> mark(String id, {required bool learned, required bool review}) =>
      _mutate(() {
        states[id] = {...state(id), 'learned': learned, 'review': review};
      });
  Future<bool> removeSaved(String id) {
    if (!id.startsWith('saved:')) return Future.value(false);
    return _mutate(() {
      saved.removeWhere((phrase) => phrase.id == id);
      states.remove(id);
    }, canApply: () => saved.any((phrase) => phrase.id == id));
  }

  Future<bool> answer(String id, bool correct) => _mutate(() {
    final before = state(id);
    states[id] = {
      ...before,
      'attempts': (before['attempts'] as int) + 1,
      'correct': (before['correct'] as int) + (correct ? 1 : 0),
      'review': !correct,
    };
  });
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
