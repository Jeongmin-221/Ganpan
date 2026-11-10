import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/reading/category_learning_store.dart';
import 'package:ganpan/reading/integrated_cards.dart';
import 'package:ganpan/reference/reference_catalog.dart';
import 'package:ganpan/reference/reference_lesson.dart';
import 'package:ganpan/reference/reference_lesson_grid.dart';
import 'package:ganpan/reference/reference_category_test.dart';
import 'package:ganpan/theme/category_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/travel_navigation.dart';
import 'support/card_quiz.dart';

Finder key(String name) => find.byKey(ValueKey(name));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final family in ['Plus Jakarta Sans', 'Noto Sans KR']) {
      final loader = FontLoader(family);
      final name = family == 'Plus Jakarta Sans'
          ? 'PlusJakartaSans'
          : 'NotoSansKR';
      for (final weight in [400, 600, 700, 800]) {
        loader.addFont(rootBundle.load('assets/reference/$name-$weight.ttf'));
      }
      await loader.load();
    }
  });
  setUp(() {
    SharedPreferences.setMockInitialValues({LocaleController.key: 'en'});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
      c,
    ) async {
      if (c.method == 'getVoices') return [];
      if (c.method == 'isLanguageAvailable') return true;
      if (c.method == 'stop') {
        await Future<void>.delayed(const Duration(milliseconds: 40));
      }
      return 1;
    });
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugin.csdcorp.com/speech_to_text'),
      (_) async => false,
    );
  });

  Future<LearningStore> app(WidgetTester t) async {
    t.view.physicalSize = const Size(384, 832);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final store = LearningStore(await SharedPreferences.getInstance());
    addTearDown(store.dispose);
    await t.pumpWidget(GanpanApp(store: store));
    await t.pumpAndSettle();
    return store;
  }

  void regression(String name, Future<void> Function(WidgetTester) body) {
    testWidgets(name, (t) async {
      try {
        await body(t);
      } finally {
        // Dispose before the widget-test clock checks for pending work.
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(milliseconds: 100));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      }
    });
  }

  Future<void> openSign(WidgetTester t, String category, String sign) async {
    await tapVisible(t, mainTab(3));
    await tapVisible(t, key('sign-filter-$category'));
    await tapVisible(t, key('browse-sign:$sign'));
  }

  Future<void> burst(WidgetTester t, Finder target, int count, int ms) async {
    await t.ensureVisible(target);
    await t.pump();
    final point = t.getCenter(target);
    for (var i = 0; i < count; i++) {
      await t.tapAt(point);
      await t.pump(Duration(milliseconds: ms));
    }
    await t.pumpAndSettle();
  }

  regression('F01 Cashier detail renders legacy nullable dialogue IDs', (
    t,
  ) async {
    await app(t);
    await openSign(t, 'shopping', 'cashier');
    expect(t.takeException(), isNull);
    expect(find.byType(ErrorWidget), findsNothing);
    expect(find.text('계산해 주세요.'), findsWidgets);
    expect(find.text('카드로 결제하시겠어요?'), findsOneWidget);
  });

  regression('F02 ten arrow taps retain all ten requested moves', (t) async {
    await app(t);
    await tapVisible(t, mainTab(0));
    final state = t.state<ReferenceLearnState>(find.byType(ReferenceLearn));
    final initial = state.index;
    await burst(t, key('category-next'), 10, 20);
    expect(state.index, (initial + 10) % 8);
    expect(state.page % 8, state.index);
    expect(t.takeException(), isNull);
  });

  regression('F03 paced Learn burst stays on the first review step', (t) async {
    final prefs = await SharedPreferences.getInstance();
    final study = CategoryLearningStore(prefs);
    final card = integratedSignCard(travelCatalog, 'sign:pharmacy')!;
    for (final part in cardParts(card)) {
      await study.completePart('shopping', card.id, part);
    }
    study.dispose();
    await app(t);
    await openSign(t, 'shopping', 'pharmacy');
    await burst(t, key('learn-this-sign'), 10, 200);
    expect(find.byType(ReferenceLesson), findsOneWidget);
    expect(key('lesson-step-sign'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  regression('F01 all 38 actual sign details have unique row and audio keys', (
    t,
  ) async {
    await app(t);
    await tapVisible(t, mainTab(3));
    var checked = 0;
    for (final category in travelCategories) {
      await tapVisible(t, key('sign-filter-${category.id}'));
      for (final card in integratedCards(travelCatalog, category.id)) {
        await tapVisible(t, key('browse-${card.sign!.id}'));
        await t.drag(key('sign-detail-content'), const Offset(0, -300));
        await t.pumpAndSettle();
        final keys = find
            .byWidgetPredicate(
              (w) =>
                  w.key is ValueKey<String> &&
                  (w.key! as ValueKey<String>).value.startsWith(
                    'sign-detail-line-',
                  ),
            )
            .evaluate()
            .map((e) => e.widget.key)
            .toList();
        expect(
          keys,
          hasLength(card.dialogue!.lines.length * 2),
          reason: card.key,
        );
        expect(keys.toSet().length, keys.length, reason: card.key);
        expect(find.byType(ErrorWidget), findsNothing, reason: card.key);
        expect(t.takeException(), isNull, reason: card.key);
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        checked++;
      }
    }
    expect(checked, 38);
  });

  regression(
    'F01 Cashier reentry in six UI locales and rapid Back remains safe',
    (t) async {
      await app(t);
      for (final locale in uiLocales) {
        await tapVisible(t, mainTab(2));
        await tapVisible(t, key('home-language'));
        await tapVisible(t, find.text(languageNames[localeId(locale)]!).last);
        await openSign(t, 'shopping', 'cashier');
        expect(find.text('카드로 결제하시겠어요?'), findsOneWidget);
        expect(find.byType(ErrorWidget), findsNothing);
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        await t.tap(key('browse-sign:cashier'));
        await t.pump(const Duration(milliseconds: 10));
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      }
    },
  );

  for (final sample in [
    ('category-next', 5, 5),
    ('category-previous', 5, 3),
    ('category-previous', 10, 6),
  ]) {
    regression(
      'F02 ${sample.$1} ${sample.$2} taps use a fixed hit target and exact destination',
      (t) async {
        await app(t);
        await tapVisible(t, mainTab(0));
        final state = t.state<ReferenceLearnState>(find.byType(ReferenceLearn));
        await burst(t, key(sample.$1), sample.$2, 20);
        expect(state.index, sample.$3);
        expect(state.page % 8, sample.$3);
        final id = travelCategories[state.index].id;
        expect(
          CategoryThemeScope.read(t.element(find.byType(ReferenceLearn)))!
              .visual
              .id,
          id,
        );
        await tapVisible(t, key('learn-category-$id'));
        expect(
          t
              .widget<ReferenceLessonGrid>(find.byType(ReferenceLessonGrid))
              .category
              .id,
          id,
        );
        expect(t.takeException(), isNull);
      },
    );
  }

  regression(
    'F02 alternating inputs, wrap, swipe takeover and tab exit stay synchronized',
    (t) async {
      await app(t);
      await tapVisible(t, mainTab(0));
      final state = t.state<ReferenceLearnState>(find.byType(ReferenceLearn));
      for (final direction in [-1, 1, 1, -1, 1, 1, -1]) {
        await t.tap(
          key(direction == 1 ? 'category-next' : 'category-previous'),
        );
        await t.pump(const Duration(milliseconds: 20));
      }
      await t.pumpAndSettle();
      expect(state.index, 1);
      await t.tap(key('category-next'));
      await t.pump(const Duration(milliseconds: 20));
      final gesture = await t.startGesture(
        t.getCenter(key('learning-carousel')),
      );
      await gesture.moveBy(const Offset(-160, 0));
      await t.pump(const Duration(milliseconds: 20));
      await t.tap(key('category-previous'));
      await t.pump(const Duration(milliseconds: 20));
      await gesture.up();
      await t.pumpAndSettle();
      expect(state.page % 8, state.index);
      final afterSwipe = state.index;
      await burst(t, key('category-next'), 5, 20);
      expect(state.index, (afterSwipe + 5) % 8);
      await t.tap(key('category-next'));
      await t.pump(const Duration(milliseconds: 20));
      await t.tap(mainTab(1));
      await t.pump(const Duration(milliseconds: 20));
      await tapVisible(t, mainTab(0));
      expect(state.page % 8, state.index);
      expect(t.takeException(), isNull);
    },
  );

  regression('F02 narrow large-text carousel keeps fixed controls reachable', (
    t,
  ) async {
    await app(t);
    t.view.physicalSize = const Size(320, 640);
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await tapVisible(t, mainTab(0));
    final state = t.state<ReferenceLearnState>(find.byType(ReferenceLearn));
    await burst(t, key('category-next'), 5, 20);
    expect(state.index, 5);
    expect(key('category-next').hitTestable(), findsOneWidget);
    final start = key('learn-category-${travelCategories[state.index].id}');
    await tapVisible(t, start);
    expect(find.byType(ReferenceLessonGrid), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  for (final sample in [(5, 16), (10, 150)]) {
    regression(
      'F03 Learn ${sample.$1} taps ${sample.$2}ms do not write parts and unlock after the burst',
      (t) async {
        final store = await app(t);
        await openSign(t, 'shopping', 'pharmacy');
        await burst(t, key('learn-this-sign'), sample.$1, sample.$2);
        expect(key('lesson-step-sign'), findsOneWidget);
        final study = CategoryLearningStore(store.prefs);
        final card = integratedSignCard(travelCatalog, 'sign:pharmacy')!;
        expect(study.partsDone('shopping', card), isEmpty);
        // A new intention after the repeat interval must work immediately.
        await t.pump(const Duration(milliseconds: 350));
        await tapVisible(t, key('lesson-step-next'));
        expect(key('lesson-step-words'), findsOneWidget);
        final restored = CategoryLearningStore(store.prefs);
        expect(restored.partsDone('shopping', card), {'sign'});
        restored.dispose();
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        expect(find.byType(ReferenceLesson), findsNothing);
        await tapVisible(t, key('grid-card-0'));
        expect(key('lesson-step-words'), findsOneWidget);
        study.dispose();
        expect(t.takeException(), isNull);
      },
    );
  }

  regression(
    'F03 grid burst restores a saved unfinished step without consuming it',
    (t) async {
      final prefs = await SharedPreferences.getInstance();
      final seed = CategoryLearningStore(prefs);
      final card = integratedSignCard(travelCatalog, 'sign:pharmacy')!;
      await seed.completePart('shopping', card.id, 'sign');
      final original = seed.partsDone('shopping', card).toSet();
      seed.dispose();
      final store = await app(t);
      await tapVisible(t, mainTab(0));
      final state = t.state<ReferenceLearnState>(find.byType(ReferenceLearn));
      state.move(3);
      await t.pumpAndSettle();
      await tapVisible(t, key('learn-category-shopping'));
      await burst(t, key('grid-card-0'), 10, 150);
      expect(key('lesson-step-words'), findsOneWidget);
      final study = CategoryLearningStore(store.prefs);
      expect(study.partsDone('shopping', card).toSet(), original);
      expect(study.completed('shopping'), isEmpty);
      study.dispose();
      expect(t.takeException(), isNull);
    },
  );

  regression('F03 Back during entry leaves no permanent lock on reentry', (
    t,
  ) async {
    await app(t);
    await openSign(t, 'shopping', 'cashier');
    await t.tap(key('learn-this-sign'));
    await t.pump(const Duration(milliseconds: 60));
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await returnToMain(t);
    await openSign(t, 'shopping', 'cashier');
    await tapVisible(t, key('learn-this-sign'));
    expect(key('lesson-step-sign'), findsOneWidget);
    await tapVisible(t, key('lesson-step-next'));
    expect(key('lesson-step-words'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  regression(
    'F03 Back before async voice stop cancels the pending Learn request',
    (t) async {
      await app(t);
      await openSign(t, 'shopping', 'pharmacy');
      await t.tap(key('learn-this-sign'));
      await t.pump(const Duration(milliseconds: 10));
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(ReferenceLesson), findsNothing);
      expect(find.byType(ReferenceLessonGrid), findsNothing);
      expect(mainTab(3), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  regression(
    'F03 accessibility activation is not swallowed by a pointer burst',
    (t) async {
      await app(t);
      await openSign(t, 'shopping', 'pharmacy');
      final semantics = t.ensureSemantics();
      try {
        await burst(t, key('learn-this-sign'), 10, 150);
        final node = t.getSemantics(key('lesson-step-next'));
        t.semantics.tap(find.semantics.byPredicate((n) => n.id == node.id));
        await t.pumpAndSettle();
        expect(key('lesson-step-words'), findsOneWidget);
        expect(t.takeException(), isNull);
      } finally {
        semantics.dispose();
      }
    },
  );

  regression('F03 mini quiz and completion bursts save the card only once', (
    t,
  ) async {
    final store = await app(t);
    await openSign(t, 'shopping', 'pharmacy');
    await tapVisible(t, key('learn-this-sign'));
    for (var i = 0; i < 3; i++) {
      await tapVisible(t, key('lesson-step-next'));
    }
    await answerCardQuiz(t);
    await burst(t, key('lesson-step-next'), 10, 20);
    final study = CategoryLearningStore(store.prefs);
    final card = integratedSignCard(travelCatalog, 'sign:pharmacy')!;
    expect(study.completed('shopping'), {card.id});
    expect(study.partsDone('shopping', card).toSet(), cardParts(card).toSet());
    final before = store.prefs.getString(CategoryLearningStore.key);
    if (key('lesson-finish').evaluate().isNotEmpty) {
      await burst(t, key('lesson-finish'), 10, 20);
    }
    expect(store.prefs.getString(CategoryLearningStore.key), before);
    expect(find.byType(ReferenceLesson), findsNothing);
    study.dispose();
    expect(t.takeException(), isNull);
  });

  regression('F03 final category answer burst cannot also collect the result', (
    t,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final seed = CategoryLearningStore(prefs);
    for (final card in seed.cards('cafe')) {
      for (final part in cardParts(card)) {
        await seed.completePart('cafe', card.id, part);
      }
    }
    seed.dispose();
    await app(t);
    await tapVisible(t, mainTab(0));
    t.state<ReferenceLearnState>(find.byType(ReferenceLearn)).move(1);
    await t.pumpAndSettle();
    await tapVisible(t, key('learn-category-cafe'));
    await tapVisible(t, key('grid-category-test'));
    final study = t
        .widget<ReferenceCategoryTest>(find.byType(ReferenceCategoryTest))
        .study;
    while (!study.session('cafe')!.finished) {
      final session = study.session('cafe')!;
      final q = study
          .questions('cafe')
          .firstWhere((q) => q.id == session.queue[session.cursor]);
      await tapVisible(t, key('test-answer-${q.target.key}'));
      if (session.cursor == session.queue.length - 1) {
        await burst(t, key('category-test-next'), 10, 20);
      } else {
        await tapVisible(t, key('category-test-next'));
      }
    }
    expect(study.earned('cafe'), isEmpty);
    await burst(t, key('category-test-collect'), 10, 20);
    expect(study.earned('cafe').length, 3);
    expect(study.session('cafe')!.passed, true);
    expect(t.takeException(), isNull);
  });
}
