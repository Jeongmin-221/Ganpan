import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/reference/reference_widgets.dart';
import 'package:ganpan/travel/travel_store.dart';
import 'package:ganpan/travel/travel_exercise.dart';
import 'package:ganpan/screens/travel_practice_page.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/voice_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/travel_navigation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (c) async => c.method == 'getVoices'
          ? []
          : c.method == 'isLanguageAvailable'
          ? true
          : 1,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugin.csdcorp.com/speech_to_text'),
      (_) async => false,
    );
  });

  testWidgets(
    'main Words exposes saved phrases and refreshes source metadata after returning',
    (t) async {
      final prefs = await SharedPreferences.getInstance();
      final old = {
        'id': 'saved:legacy',
        'ko': '예전 표현',
        'en': 'My old phrase',
        'savedAt': '2026-10-01T00:00:00.000Z',
      };
      await prefs.setString(
        TravelStore.key,
        jsonEncode({
          'version': 1,
          'saved': [old],
          'states': {},
        }),
      );
      final store = LearningStore(prefs);
      addTearDown(store.dispose);
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      await tapVisible(t, mainTab(1));
      expect(find.byKey(const ValueKey('words-study')), findsOneWidget);
      await tapVisible(t, find.byKey(const ValueKey('words-saved')));
      expect(find.text('예전 표현'), findsOneWidget);
      expect(find.text('Translation source unknown'), findsOneWidget);
      expect(find.textContaining('HY-C'), findsNothing);
      await tapVisible(t, mainTab(2));
      final book = TravelStore(prefs);
      await book.add(
        '새 번역',
        'New translation',
        engine: 'hy-c',
        origin: 'device',
      );
      book.dispose();
      await tapVisible(t, mainTab(1));
      await revealCurrent(t, find.text('새 번역'));
      expect(find.text('새 번역'), findsOneWidget);
      expect(find.text('Translation source unknown'), findsOneWidget);
      expect(find.text('Hy-MT2 1.8B · HY-C · On-device'), findsOneWidget);
      final restored = TravelStore(prefs);
      expect(
        restored.saved.singleWhere((p) => p.id == 'saved:legacy').toJson(),
        old,
      );
      restored.dispose();
      await tapVisible(t, find.byKey(const ValueKey('words-study')));
      expect(find.byKey(const ValueKey('category-search')), findsOneWidget);
    },
  );

  testWidgets('landscape shows Start before scenery without scrolling', (
    t,
  ) async {
    t.view.physicalSize = const Size(740, 360);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final store = LearningStore(await SharedPreferences.getInstance());
    addTearDown(store.dispose);
    await t.pumpWidget(GanpanApp(store: store));
    await t.pumpAndSettle();
    await tapVisible(t, mainTab(0));
    final start = find.byKey(const ValueKey('learn-category-restaurant'));
    final button = t.getRect(start);
    expect(button.top, greaterThanOrEqualTo(0));
    expect(button.bottom, lessThanOrEqualTo(360));
    expect(start.hitTestable(), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'speech speed announces one selected preset and preserves learning records',
    (t) async {
      final store = LearningStore(await SharedPreferences.getInstance());
      addTearDown(store.dispose);
      await store.mark('coffee', 'known');
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      await tapVisible(t, mainTab(4));
      final slow = find.widgetWithText(RButton, '0.75×');
      await tapVisible(t, slow);
      expect(
        t.getSemantics(slow).flagsCollection.isSelected.toBoolOrNull(),
        isTrue,
      );
      expect(
        t
            .getSemantics(find.widgetWithText(RButton, '1.0×'))
            .flagsCollection
            .isSelected
            .toBoolOrNull(),
        isFalse,
      );
      expect(store.settings['speed'], .315);
      expect(store.isLearned('coffee'), isTrue);
      expect(LearningStore(store.prefs).settings['speed'], .315);
    },
  );

  testWidgets(
    'new vocabulary in preserved meaning practice uses ID-based locale and original grading',
    (t) async {
      final prefs = await SharedPreferences.getInstance();
      final book = TravelStore(prefs), voice = VoiceService();
      addTearDown(book.dispose);
      addTearDown(voice.dispose);
      final word = travelBasics.singleWhere(
        (w) => w.id == 'vocab:prescription',
      );
      await t.pumpWidget(
        MaterialApp(
          locale: const Locale('ja', 'JP'),
          supportedLocales: uiLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: TravelPracticePage(
            book: book,
            voice: voice,
            items: [word],
            type: TravelExerciseType.meaning,
          ),
        ),
      );
      await t.pumpAndSettle();
      final answer = find.widgetWithText(OutlinedButton, '処方箋');
      await tapVisible(t, answer);
      expect(book.state(word.id)['correct'], 1);
      expect(book.state(word.id)['learned'], false);
      expect(find.text('Prescription'), findsNothing);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'preserved expression practice never asks a blank question for a word without an example',
    (t) async {
      final prefs = await SharedPreferences.getInstance();
      final book = TravelStore(prefs), voice = VoiceService();
      addTearDown(book.dispose);
      addTearDown(voice.dispose);
      final word = travelBasics.singleWhere(
        (w) => w.id == 'vocab:prescription',
      );
      await t.pumpWidget(
        MaterialApp(
          home: TravelPracticePage(
            book: book,
            voice: voice,
            items: [word, travelBasics.first],
            type: TravelExerciseType.expression,
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('1 of 1'), findsOneWidget);
      expect(find.text(travelBasics.first.translation), findsOneWidget);
      expect(prefs.getString(TravelStore.key), isNull);
      expect(t.takeException(), isNull);
    },
  );
}
