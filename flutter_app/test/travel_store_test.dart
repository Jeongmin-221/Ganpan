import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';
import 'package:ganpan/travel/travel_store.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/content.dart';
import 'package:ganpan/screens/travel_vocabulary_page.dart';
import 'package:ganpan/screens/interpreter_page.dart';
import 'package:ganpan/translation/translation_service.dart';
import 'package:ganpan/voice_service.dart';

class TranslationFixture implements TranslationEngine {
  @override
  bool get supported => true;
  @override
  Future<String> translate(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
  }) async => fromKorean ? 'A cup of tea, please.' : '차 한 잔 주세요.';
}

class SilentTravelVoice extends VoiceService {
  @override
  Future<void> sayEnglish(String text) async {}
  @override
  Future<void> say(String text) async {}
  @override
  Future<void> stop() async {}
}

class RejectingPreferences extends InMemorySharedPreferencesStore {
  RejectingPreferences() : super.empty();
  @override
  Future<bool> setValue(String valueType, String key, Object value) async =>
      false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Future<SharedPreferences> prefs() => SharedPreferences.getInstance();
  test(
    'expanded basics reuse all 26 original IDs without changing content',
    () {
      expect(travelBasics.length, 154);
      expect(travelBasics.map((w) => w.id).toSet().length, 154);
      expect(travelBasics.take(26), words);
    },
  );
  test(
    'canonical translations deduplicate concurrent saves and restore timestamp',
    () async {
      final p = await prefs(), date = DateTime.utc(2026, 10, 21, 1);
      final s = TravelStore(p, clock: () => date);
      final result = await Future.wait([
        s.add(' 차 한 잔 주세요. ', 'A cup of tea, please.'),
        s.add('차 한 잔 주세요.', 'a cup of tea, please.'),
      ]);
      expect(result, [PhraseSave.saved, PhraseSave.duplicate]);
      final restored = TravelStore(p);
      expect(restored.saved.single.ko, '차 한 잔 주세요.');
      expect(restored.saved.single.savedAt, date);
      expect(restored.state(restored.saved.single.id)['learned'], false);
    },
  );
  test(
    'travel states and review persist independently of legacy learning data',
    () async {
      final p = await prefs();
      final legacy = LearningStore(p);
      await legacy.mark('coffee', 'known');
      final raw = p.getString(LearningStore.currentKey);
      final s = TravelStore(p, legacy: legacy);
      expect(s.state('coffee')['learned'], true);
      await s.add('차', 'Tea');
      final id = s.saved.single.id;
      await s.answer(id, false);
      await s.mark(id, learned: true, review: false);
      final restored = TravelStore(p);
      expect(restored.state(id), {
        'learned': true,
        'review': false,
        'attempts': 1,
        'correct': 0,
      });
      expect(p.getString(LearningStore.currentKey), raw);
    },
  );
  test(
    'corrupt or future travel data is preserved and never overwritten',
    () async {
      final p = await prefs();
      await p.setString(TravelStore.key, jsonEncode({'version': 99}));
      final original = p.getString(TravelStore.key);
      final s = TravelStore(p);
      expect(await s.add('차', 'Tea'), PhraseSave.failed);
      expect(s.warning, isNotNull);
      expect(p.getString(TravelStore.key), original);
      await p.setBool(TravelStore.key, true);
      final malformed = TravelStore(p);
      expect(await malformed.add('차', 'Tea'), PhraseSave.failed);
      expect(p.getBool(TravelStore.key), true);
    },
  );
  test('blank phrases cannot be saved', () async {
    final s = TravelStore(await prefs());
    expect(await s.add(' ', 'tea'), PhraseSave.failed);
    expect(s.saved, isEmpty);
  });
  testWidgets(
    'saved vocabulary displays date and can mark memorized without changing stage data',
    (t) async {
      final p = await prefs();
      final book = TravelStore(p);
      await book.add('차 한 잔 주세요.', 'A cup of tea, please.');
      final v = SilentTravelVoice();
      await t.pumpWidget(
        MaterialApp(
          home: TravelVocabularyPage(store: LearningStore(p), voice: v),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('Saved only'));
      await t.pumpAndSettle();
      expect(find.text('차 한 잔 주세요.'), findsOneWidget);
      expect(find.textContaining('Saved 20'), findsOneWidget);
      await t.tap(find.text('차 한 잔 주세요.'));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Mark memorized'));
      await t.tap(find.text('Mark memorized'));
      await t.pumpAndSettle();
      expect(TravelStore(p).state(book.saved.single.id)['learned'], true);
      await t.pumpWidget(const SizedBox());
      v.dispose();
    },
  );
  testWidgets(
    'interpreter explicitly saves canonical Korean English pair once',
    (t) async {
      final v = SilentTravelVoice();
      await t.pumpWidget(
        MaterialApp(
          home: InterpreterPage(voice: v, engine: TranslationFixture()),
        ),
      );
      await t.tap(find.byTooltip('Keyboard input'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), '차 한 잔 주세요.');
      await t.ensureVisible(find.text('Translate with HY-C'));
      await t.pumpAndSettle();
      await t.tap(find.text('Translate with HY-C'));
      await t.pumpAndSettle();
      await t.drag(find.byType(ListView), const Offset(0, -350));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Save expression'));
      await t.tap(find.text('Save expression'));
      await t.pumpAndSettle();
      final s = TravelStore(await prefs());
      expect(s.saved.single.ko, '차 한 잔 주세요.');
      expect(s.saved.single.en, 'A cup of tea, please.');
      await t.tap(find.text('Save expression'));
      await t.pumpAndSettle();
      expect(TravelStore(await prefs()).saved.length, 1);
      await t.pumpWidget(const SizedBox());
      v.dispose();
    },
  );
  test(
    'simultaneous screen instances merge phrases instead of overwriting',
    () async {
      final p = await prefs(),
          a = TravelStore(await prefs()),
          b = TravelStore(await prefs());
      await Future.wait([a.add('차', 'Tea'), b.add('버스', 'Bus')]);
      final restored = TravelStore(p);
      expect(restored.saved.map((p) => p.ko).toSet(), {'차', '버스'});
      await a.mark('coffee', learned: true, review: false);
      expect(TravelStore(p).saved.length, 2);
    },
  );
  test(
    'rejected durable write rolls back both store and preferences cache',
    () async {
      final p = await prefs();
      SharedPreferencesStorePlatform.instance = RejectingPreferences();
      final s = TravelStore(p);
      expect(await s.add('차', 'Tea'), PhraseSave.failed);
      expect(s.saved, isEmpty);
      expect(s.warning, isNotNull);
      expect(p.getString(TravelStore.key), isNull);
      expect(TravelStore(p).saved, isEmpty);
    },
  );
}
