import 'package:ganpan/travel/travel_store.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/reference/reference_widgets.dart';
import 'package:ganpan/reference/reference_tools.dart';
import 'package:ganpan/reference/reference_catalog.dart';
import 'package:ganpan/reference/reference_lesson.dart';

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/reading/reading_position.dart';

import 'support/travel_navigation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <MethodCall>[];
  setUp(() {
    calls.clear();
    SharedPreferences.setMockInitialValues({});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
      call,
    ) async {
      calls.add(call);
      if (call.method == 'getVoices') return [];
      return call.method == 'isLanguageAvailable' ? true : 1;
    });
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugin.csdcorp.com/speech_to_text'),
      (_) async => false,
    );
  });
  Future<LearningStore> root(WidgetTester t) async {
    final store = LearningStore(await SharedPreferences.getInstance());
    await t.pumpWidget(GanpanApp(store: store));
    await t.pumpAndSettle();
    return store;
  }

  Future<void> tap(WidgetTester t, Finder finder) async {
    await revealCurrent(t, finder);
    await t.tap(finder);
    await t.pumpAndSettle();
  }

  Future<void> tab(WidgetTester t, int index) => tap(t, mainTab(index));
  Future<void> back(WidgetTester t) async {
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
  }

  test('optional reading bookmark handles corrupt data without changing existing keys', () async {
    for (final invalid in [
      '{',
      'null',
      '{}',
      '{"categoryId":"missing","step":0}',
      '{"categoryId":"cafe","step":8}',
    ]) {
      SharedPreferences.setMockInitialValues({
        ReadingPositionStore.key: invalid,
        LearningStore.key: 'learning-original',
        TravelStore.key: 'travel-original',
      });
      final prefs = await SharedPreferences.getInstance();
      final store = ReadingPositionStore(prefs);
      expect(store.value, isNull);
      expect(prefs.getString(ReadingPositionStore.key), invalid);
      expect(prefs.getString(LearningStore.key), 'learning-original');
      expect(prefs.getString(TravelStore.key), 'travel-original');
      store.dispose();
    }
  });
  test('serialized bookmark writes restore exact category, step, anchor and scroll offset', () async {
    final prefs = await SharedPreferences.getInstance();
    final store = ReadingPositionStore(prefs);
    await Future.wait([
      store.record(const ReadingPosition('restaurant', 0)),
      store.record(
        const ReadingPosition('cafe', 0, signId: 'sign:takeaway', offset: 152),
      ),
    ]);
    final restored = ReadingPositionStore(prefs);
    expect(restored.value!.categoryId, 'cafe');
    expect(restored.value!.step, 0);
    expect(restored.value!.signId, 'sign:takeaway');
    expect(restored.value!.offset, 152);
    expect(await store.record(const ReadingPosition('cafe', 8)), isFalse);
    expect(
      await store.record(ReadingPosition('cafe', 0, offset: double.nan)),
      isFalse,
    );
    restored.dispose();
    store.dispose();
  });
  testWidgets(
    'carousel swipes and explicit controls select the actual shared category',
    (t) async {
      final store = await root(t);
      await tab(t, 0);
      expect(find.text('Korean for your trip'), findsNothing);
      expect(
        t
            .widget<RButton>(find.byKey(const ValueKey('category-previous')))
            .onTap,
        isNotNull,
      );
      await tap(t, find.byKey(const ValueKey('category-next')));
      expect(find.byKey(const ValueKey('learn-category-cafe')), findsOneWidget);
      await t.drag(
        find.byKey(const ValueKey('learning-carousel')),
        const Offset(-450, 0),
      );
      await t.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('learn-category-transport')),
        findsOneWidget,
      );
      await store.setSetting('reduceMotion', true);
      await t.pumpAndSettle();
      await tap(t, find.byKey(const ValueKey('category-previous')));
      await tap(t, find.byKey(const ValueKey('learn-category-cafe')));
      expect(
        t.widget<ReferenceLesson>(find.byType(ReferenceLesson)).category.id,
        'cafe',
      );
    },
  );
  testWidgets(
    'accordion opens only one category and word audio and marks use original IDs',
    (t) async {
      final store = await root(t);
      final original = store.prefs.getString(LearningStore.key);
      await tab(t, 1);
      expect(find.byKey(const ValueKey('browse-gimbap')), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('vocabulary-category-cafe')));
      expect(find.byKey(const ValueKey('browse-gimbap')), findsNothing);
      await tap(t, find.byKey(const ValueKey('word-audio-coffee')));
      expect(
        calls.where((call) => call.method == 'speak').last.arguments,
        '커피',
      );
      expect(
        calls.where((call) => call.method == 'setLanguage').last.arguments,
        'ko-KR',
      );
      await tap(t, find.byKey(const ValueKey('browse-coffee')));
      await tap(t, find.widgetWithText(RButton, 'I know'));
      expect(store.isLearned('coffee'), isTrue);
      expect(store.prefs.getString(LearningStore.currentKey), isNot(original));
      await tap(t, find.byKey(const ValueKey('vocabulary-category-cafe')));
      expect(find.byKey(const ValueKey('browse-coffee')), findsNothing);
    },
  );
  testWidgets(
    'home resumes a real reading position across app restart without fabricating progress',
    (t) async {
      final store = await root(t);
      final original = store.prefs.getString(LearningStore.key);
      expect(find.text('Continue learning'), findsNothing);
      expect(store.prefs.get(ReadingPositionStore.key), isNull);
      await tap(t, find.byKey(const ValueKey('home-continue')));
      await chooseLearningCategory(t, 'cafe');
      await tap(t, find.byKey(const ValueKey('lesson-step-2')));
      await tap(t, find.byKey(const ValueKey('conversation-dialogues')));
      await t.drag(
        find
            .descendant(
              of: find.byType(ReferenceLesson),
              matching: find.byType(SingleChildScrollView),
            )
            .first,
        const Offset(0, -220),
      );
      await t.pumpAndSettle();
      final saved =
          jsonDecode(store.prefs.getString(ReadingPositionStore.key)!) as Map;
      expect(saved['categoryId'], 'cafe');
      expect(saved['step'], 2);
      final offset = (saved['offset'] as num).toDouble();
      expect(offset, greaterThan(0));
      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      expect(find.text('Continue learning'), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('home-continue')));
      final page = t.widget<ReferenceLesson>(find.byType(ReferenceLesson));
      expect(page.category.id, 'cafe');
      expect(page.initialStep, 2);
      expect(page.initialOffset, offset);
      final body = t.widget<SingleChildScrollView>(
        find
            .descendant(
              of: find.byType(ReferenceLesson),
              matching: find.byType(SingleChildScrollView),
            )
            .first,
      );
      expect(body.controller!.offset, closeTo(offset, .1));
      expect(
        t
            .getSemantics(find.byKey(const ValueKey('lesson-step-2')))
            .flagsCollection
            .isSelected
            .toBoolOrNull(),
        isTrue,
      );
      expect(store.prefs.getString(LearningStore.key), original);
    },
  );
  testWidgets(
    'resuming a sign lesson at offset zero stays at the top instead of jumping to the old anchor',
    (t) async {
      final prefs = await SharedPreferences.getInstance();
      final bookmark = ReadingPositionStore(prefs);
      await bookmark.record(
        const ReadingPosition('cafe', 0, signId: 'sign:takeaway', offset: 0),
      );
      bookmark.dispose();
      await root(t);
      await tap(t, find.byKey(const ValueKey('home-continue')));
      final body = t.widget<SingleChildScrollView>(
        find
            .descendant(
              of: find.byType(ReferenceLesson),
              matching: find.byType(SingleChildScrollView),
            )
            .first,
      );
      expect(body.controller!.offset, 0);
      expect(
        t
            .getSemantics(find.byKey(const ValueKey('lesson-step-0')))
            .flagsCollection
            .isSelected
            .toBoolOrNull(),
        isTrue,
      );
    },
  );
  testWidgets(
    'shared SOS returns to each tab and exact reading/detail route; cancelling never dials',
    (t) async {
      final store = await root(t);
      final before = store.prefs.getString(LearningStore.key);
      for (var i = 0; i < 5; i++) {
        await tab(t, i);
        expect(find.byKey(const ValueKey('reference-sos')), findsOneWidget);
        final sos = t.getRect(find.byKey(const ValueKey('reference-sos')));
        if (i == 2) {
          expect(
            sos.overlaps(
              t.getRect(find.byKey(const ValueKey('home-language'))),
            ),
            isFalse,
          );
        }
        await tap(t, find.byKey(const ValueKey('reference-sos')));
        expect(find.byType(ReferenceEmergency), findsOneWidget);
        await tap(t, find.bySemanticsLabel('112 Police'));
        expect(find.text('Open phone app for 112?'), findsOneWidget);
        await tap(t, find.text('Cancel'));
        await back(t);
        expect(selectedMainTab(t), i);
      }
      await tab(t, 3);
      await tap(t, find.byKey(const ValueKey('sign-filter-cafe')));
      await tap(t, find.byKey(const ValueKey('browse-sign:takeaway')));
      final detail = t.widget<ReferenceSignDetail>(
        find.byType(ReferenceSignDetail),
      );
      await tap(t, find.byKey(const ValueKey('reference-sos')));
      await back(t);
      expect(
        identical(
          detail,
          t.widget<ReferenceSignDetail>(find.byType(ReferenceSignDetail)),
        ),
        isTrue,
      );
      await tap(t, find.byKey(const ValueKey('learn-this-sign')));
      final lesson = t.state(find.byType(ReferenceLesson));
      await tap(t, find.byKey(const ValueKey('reference-sos')));
      await back(t);
      expect(identical(lesson, t.state(find.byType(ReferenceLesson))), isTrue);
      expect(
        t
            .getSemantics(find.byKey(const ValueKey('lesson-step-0')))
            .flagsCollection
            .isSelected
            .toBoolOrNull(),
        isTrue,
      );
      expect(store.prefs.getString(LearningStore.key), before);
    },
  );
  for (final locale in uiLocales) {
    testWidgets(
      '${localeId(locale)} sign grid keeps three columns at 320px and 2x text',
      (t) async {
        t.view.physicalSize = const Size(320, 740);
        t.view.devicePixelRatio = 1;
        t.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        SharedPreferences.setMockInitialValues({
          LocaleController.key: localeId(locale),
        });
        await root(t);
        await tab(t, 3);
        await tap(t, find.byKey(const ValueKey('sign-filter-cafe')));
        expect(travelCatalog.signsFor('cafe').length, 10);
        final first = t.getRect(find.byKey(const ValueKey('browse-sign:open')));
        final second = t.getRect(
          find.byKey(const ValueKey('browse-sign:takeaway')),
        );
        final third = t.getRect(
          find.byKey(const ValueKey('browse-sign:coffee')),
        );
        expect(first.top, second.top);
        expect(first.top, third.top);
        expect(first.right, lessThan(second.left));
        expect(second.right, lessThan(third.left));
        expect(third.right, lessThanOrEqualTo(320));
        expect(t.takeException(), isNull);
      },
    );
  }
}
