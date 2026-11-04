import 'support/travel_navigation.dart';

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/reading/reading_position.dart';
import 'package:ganpan/reference/reference_catalog.dart';
import 'package:ganpan/reference/reference_lesson.dart';
import 'package:ganpan/reference/reference_tools.dart';
import 'package:ganpan/translation/translation_service.dart';
import 'package:ganpan/travel/travel_store.dart';
import 'package:ganpan/voice_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Engine implements TranslationEngine {
  @override
  bool get supported => true;
  @override
  Future<String> translate(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
  }) async => '지하철역이 어디예요?';
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (call) async => call.method == 'getVoices'
          ? []
          : call.method == 'isLanguageAvailable'
          ? true
          : 1,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugin.csdcorp.com/speech_to_text'),
      (_) async => false,
    );
  });
  Future<LearningStore> root(
    WidgetTester t, {
    Map<String, Object>? saved,
  }) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    if (saved != null) SharedPreferences.setMockInitialValues(saved);
    final store = LearningStore(await SharedPreferences.getInstance());
    await t.pumpWidget(GanpanApp(store: store));
    await t.pumpAndSettle();
    return store;
  }

  Future<void> tap(WidgetTester t, Finder f) async {
    await revealCurrent(t, f);
    await t.pumpAndSettle();
    await t.tap(f);
    await t.pumpAndSettle();
  }

  Future<void> tab(WidgetTester t, int index) =>
      tap(t, find.byKey(ValueKey('reference-tab-$index')));
  Future<void> back(WidgetTester t) async {
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
  }

  testWidgets(
    'first visit, card navigation, bookmark and resume use actual records',
    (t) async {
      final store = await root(t);
      expect(find.text('Start learning'), findsOneWidget);
      expect(store.todayCount, 0);
      await tap(t, find.byKey(const ValueKey('home-continue')));
      await t.scrollUntilVisible(
        find.byKey(const ValueKey('learn-category-restaurant')),
        160,
        scrollable: find
            .descendant(
              of: find.byType(ReferenceLearn),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tap(t, find.byKey(const ValueKey('learn-category-restaurant')));
      expect(find.byType(ReferenceLesson), findsOneWidget);
      await t.scrollUntilVisible(
        find.byKey(const ValueKey('lesson-next-sign')),
        160,
        scrollable: find
            .descendant(
              of: find.byType(ReferenceLesson),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tap(t, find.byKey(const ValueKey('lesson-next-sign')));
      var saved = ReadingPositionStore(store.prefs);
      expect(saved.value!.categoryId, 'restaurant');
      expect(saved.value!.item, 1);
      saved.dispose();
      await back(t);
      await tab(t, 2);
      await tap(t, find.byKey(const ValueKey('home-continue')));
      expect(
        find.text(travelCatalog.signsFor('restaurant')[1].ko),
        findsOneWidget,
      );
      await tap(t, find.byKey(const ValueKey('lesson-step-1')));
      await back(t);
      saved = ReadingPositionStore(store.prefs);
      expect(saved.value!.step, 1);
      expect(
        store.todayCount,
        0,
      ); // Reading alone never marks vocabulary learned.
      saved.dispose();
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'word search, empty result, accordion and explicit marking work',
    (t) async {
      final store = await root(t);
      await tab(t, 1);
      await t.enterText(
        find.byKey(const ValueKey('category-search')),
        'subway',
      );
      await t.pumpAndSettle();
      expect(find.text('지하철'), findsOneWidget);
      await t.enterText(
        find.byKey(const ValueKey('category-search')),
        'zzzzzzz',
      );
      await t.pumpAndSettle();
      expect(find.text('No matching words'), findsOneWidget);
      await t.enterText(find.byKey(const ValueKey('category-search')), '');
      await t.pumpAndSettle();
      await tap(t, find.text('포장'));
      await tap(t, find.text('I know'));
      expect(store.marks['takeaway'], 'known');
      expect(find.text('Memorized'), findsOneWidget);
      await t.enterText(
        find.byKey(const ValueKey('category-search')),
        'Please help me',
      );
      await t.pumpAndSettle();
      await tap(t, find.text('도와주세요'));
      await tap(t, find.text('I know'));
      expect(TravelStore(store.prefs).state('travel:help')['learned'], isTrue);
      expect(find.text('Memorized'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('sign filters, saved sign and contextual lesson keep IDs', (
    t,
  ) async {
    final store = await root(t);
    await tab(t, 3);
    await t.scrollUntilVisible(
      find.byKey(const ValueKey('sign-filter-stay')),
      180,
      scrollable: find
          .descendant(
            of: find.byType(ReferenceSigns),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tap(t, find.byKey(const ValueKey('sign-filter-stay')));
    expect(find.text('10 signs'), findsOneWidget);
    expect(find.byKey(const ValueKey('browse-sign:hotel')), findsOneWidget);
    await tap(t, find.byKey(const ValueKey('sign-filter-all')));
    await tap(t, find.byKey(const ValueKey('browse-sign:open')));
    expect(find.byType(ReferenceSignDetail), findsOneWidget);
    await tap(t, find.bySemanticsLabel('Save sign'));
    expect(TravelStore(store.prefs).saved.single.ko, '영업중');
    await tap(t, find.text('Learn with Shopping'));
    final saved = ReadingPositionStore(store.prefs);
    expect(saved.value!.step, 0);
    expect(saved.value!.signId, 'sign:open');
    saved.dispose();
    expect(t.takeException(), isNull);
  });

  testWidgets(
    'settings persist goal and language and the original six locales remain selectable',
    (t) async {
      final store = await root(t);
      await tab(t, 4);
      await tap(t, find.byKey(const ValueKey('settings-goal')));
      await tap(t, find.text('15 words'));
      expect(LearningStore(store.prefs).settings['goal'], 15);
      await t.scrollUntilVisible(
        find.byKey(const ValueKey('settings-language')),
        -240,
      );
      await tap(t, find.byKey(const ValueKey('settings-language')));
      for (final name in languageNames.values) {
        expect(find.text(name), findsWidgets);
      }
      await tap(t, find.text('한국어'));
      expect(store.prefs.getString(LocaleController.key), 'ko-KR');
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'SOS confirms before dialing and Scan links to the actual sign tab',
    (t) async {
      await root(t);
      await tap(t, find.byKey(const ValueKey('reference-sos')));
      expect(find.byType(ReferenceEmergency), findsOneWidget);
      await tap(t, find.bySemanticsLabel('112 Police'));
      expect(find.text('Open phone app for 112?'), findsOneWidget);
      await tap(t, find.text('Cancel'));
      await back(t);
      await tap(t, find.byKey(const ValueKey('home-camera')));
      expect(find.byType(ReferenceCamera), findsOneWidget);
      await tap(t, find.text('Signs'));
      expect(find.byType(ReferenceSigns), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets('translation uses engine output and saving is explicit', (
    t,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final voice = VoiceService();
    await prefs.setBool('ganpan.interpreter.autoTts.v1', false);
    await t.pumpWidget(
      MaterialApp(
        home: ReferenceTranslator(
          store: LearningStore(prefs),
          voice: voice,
          engine: _Engine(),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(TravelStore(prefs).saved, isEmpty);
    await t.enterText(
      find.byKey(const ValueKey('translator-input')),
      'Where is the subway station?',
    );
    await tap(t, find.byKey(const ValueKey('translator-send')));
    expect(find.text('지하철역이 어디예요?'), findsOneWidget);
    await tap(t, find.bySemanticsLabel('Save phrase'));
    expect(TravelStore(prefs).saved.single.ko, '지하철역이 어디예요?');
    await t.pumpWidget(const SizedBox.shrink());
    await t.pumpAndSettle();
    voice.dispose();
    expect(t.takeException(), isNull);
  });

  testWidgets('all tabs fit at 320px in six languages and large text', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 844);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    for (final language in uiLocales) {
      SharedPreferences.setMockInitialValues({
        LocaleController.key: localeId(language),
      });
      final store = LearningStore(await SharedPreferences.getInstance());
      await t.pumpWidget(
        GanpanApp(key: ValueKey(localeId(language)), store: store),
      );
      await t.pumpAndSettle();
      for (var i = 0; i < 5; i++) {
        await tab(t, i);
        expect(
          t.takeException(),
          isNull,
          reason: '${localeId(language)} tab $i',
        );
      }
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpAndSettle();
    }
    SharedPreferences.setMockInitialValues({});
    final store = LearningStore(await SharedPreferences.getInstance());
    await t.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(
          size: Size(320, 844),
          textScaler: TextScaler.linear(2),
        ),
        child: GanpanApp(store: store),
      ),
    );
    await t.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await tab(t, i);
      expect(t.takeException(), isNull, reason: 'large text tab $i');
    }
  });

  test(
    'bookmark is backward compatible and rejects an invalid card index',
    () async {
      SharedPreferences.setMockInitialValues({
        ReadingPositionStore.key: jsonEncode({
          'categoryId': 'cafe',
          'step': 0,
          'offset': 8,
        }),
      });
      final prefs = await SharedPreferences.getInstance();
      final old = ReadingPositionStore(prefs);
      expect(old.value!.item, 0);
      expect(
        await old.record(const ReadingPosition('cafe', 0, item: -1)),
        isFalse,
      );
      await old.record(const ReadingPosition('cafe', 0, item: 3));
      expect(ReadingPositionStore(prefs).value!.item, 3);
      old.dispose();
    },
  );
}
