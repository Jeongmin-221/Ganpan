// Card grid, per-card part progress, circular category swipe and the compact
// language popover (2026-11-10 learning grid UI/UX update).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/reading/category_learning_store.dart';
import 'package:ganpan/reading/integrated_cards.dart';
import 'package:ganpan/reading/reading_position.dart';
import 'package:ganpan/reference/reference_category_test.dart';
import 'package:ganpan/reference/reference_lesson.dart';
import 'package:ganpan/reference/reference_lesson_grid.dart';
import 'package:ganpan/reference/reference_widgets.dart';
import 'package:ganpan/voice_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/travel_navigation.dart';

class _Voice extends VoiceService {
  @override
  Future<void> say(String text) async {}
  @override
  Future<void> stop() async {}
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (c) async => c.method == 'getVoices' ? [] : 1,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugin.csdcorp.com/speech_to_text'),
      (_) async => false,
    );
  });

  void viewport(WidgetTester t, Size size) {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
  }

  Finder key(String value) => find.byKey(ValueKey(value));
  final back = find.byWidgetPredicate((w) => w is RButton && w.label == 'Back');

  group('card parts', () {
    test(
      'mini lessons keep short steps with real, unrepeated content',
      () async {
        String plain(String s) => s.replaceAll(RegExp(r'[\s.,!?]'), '');
        final study = CategoryLearningStore(
          await SharedPreferences.getInstance(),
        );
        for (final category in travelCategories) {
          for (final card in study.cards(category.id)) {
            final lesson = cardLesson(card);
            final parts = cardParts(card);
            expect(parts, isNotEmpty, reason: card.id);
            expect(parts.length, lessThanOrEqualTo(3), reason: card.id);
            expect(parts.toSet(), hasLength(parts.length), reason: card.id);
            expect(parts.contains('sign'), card.sign != null);
            expect(parts.contains('dialogue'), card.dialogue != null);
            expect(parts.contains('expressions'), lesson.sentences.isNotEmpty);
            expect(lesson.words.length, lessThanOrEqualTo(3), reason: card.id);
            expect(lesson.sentences.length, lessThanOrEqualTo(2));
            final core = lesson.core;
            if (core == null) continue;
            final excluded = lessonExcluded[core.id] ?? const <String>{};
            // Related words never repeat the main expression or a weak link.
            for (final w in lesson.words) {
              expect(plain(w.ko), isNot(plain(core.ko)), reason: card.id);
              expect(excluded, isNot(contains(w.id)), reason: card.id);
              expect(card.words, contains(w), reason: card.id);
            }
            final examples = lesson.sentences.map((w) => plain(w.example));
            expect(examples.toSet(), hasLength(examples.length));
            expect(examples, isNot(contains(plain(core.ko))), reason: card.id);
          }
        }
      },
    );

    test('everything the category test asks is taught in that card', () {
      String plain(String s) => s.replaceAll(RegExp(r'[\s.,!?]'), '');
      for (final category in travelCategories) {
        final cards = {
          for (final c in integratedCards(travelCatalog, category.id)) c.id: c,
        };
        for (final q in integratedQuestions(travelCatalog, category.id)) {
          final lesson = cardLesson(cards[q.cardId]!);
          final target = q.target;
          final taught = switch (q.kind) {
            IntegratedQuestionKind.sign => lesson.core?.id == target.word!.id,
            IntegratedQuestionKind.situation =>
              lesson.dialogue?.id == target.dialogue!.id,
            // The same Korean taught as the main sign also counts.
            IntegratedQuestionKind.word =>
              lesson.core?.ko == target.word!.ko ||
                  lesson.words.any((w) => w.id == target.word!.id),
            // A phrase that is the card's own main expression is taught
            // in the first step instead of being repeated.
            IntegratedQuestionKind.phrase =>
              lesson.sentences.any((w) => w.example == target.word!.example) ||
                  plain(target.word!.example) == plain(lesson.core?.ko ?? ''),
            // Asked about a dialogue card, answered by its own line.
            IntegratedQuestionKind.expressionForSituation =>
              lesson.dialogue != null,
          };
          expect(taught, isTrue, reason: q.id);
        }
      }
    });

    test('grid pictures only use the card\'s own sign or matching art', () {
      for (final category in travelCategories) {
        for (final card in integratedCards(travelCatalog, category.id)) {
          final image = cardImage(travelCatalog, card);
          if (card.sign != null) expect(image, card.sign);
          if (image != null) expect(image.image, isNotNull);
          if (card.sign == null) {
            expect(image != null, cardImageSigns.containsKey(card.id));
          }
        }
      }
      for (final id in cardImageSigns.values) {
        expect(travelCatalog.signs.any((s) => s.id == id), isTrue, reason: id);
      }
    });

    test(
      'checked parts are saved, restored, and complete the card at the end',
      () async {
        final prefs = await SharedPreferences.getInstance();
        final study = CategoryLearningStore(prefs);
        final card = study
            .cards('cafe')
            .firstWhere((c) => cardParts(c).length >= 2);
        final parts = cardParts(card);
        expect(study.partsDone('cafe', card), isEmpty);
        expect(await study.completePart('cafe', card.id, parts.first), isTrue);
        // The same part twice and parts the card does not have are no-ops.
        expect(await study.completePart('cafe', card.id, parts.first), isFalse);
        expect(await study.completePart('cafe', card.id, 'unknown'), isFalse);
        expect(study.partsDone('cafe', card), {parts.first});
        // A partly learned card does not move the category percentage.
        expect(study.completed('cafe'), isEmpty);
        expect(study.progress('cafe'), 0);
        study.dispose();

        final restarted = CategoryLearningStore(prefs);
        addTearDown(restarted.dispose);
        expect(restarted.saveFailed, isFalse);
        expect(restarted.partsDone('cafe', card), {parts.first});
        for (final part in parts.skip(1)) {
          expect(await restarted.completePart('cafe', card.id, part), isTrue);
        }
        expect(restarted.completed('cafe'), {card.id});
        expect(restarted.partsDone('cafe', card), parts.toSet());
        expect(restarted.state('cafe').parts, isEmpty);
        expect(restarted.todayCount, 1);
        expect(restarted.ready('cafe'), isFalse);
        expect(
          await restarted.completePart('cafe', card.id, parts.first),
          isFalse,
        );
      },
    );

    test(
      'older records: completed cards are full, others start empty',
      () async {
        SharedPreferences.setMockInitialValues({
          CategoryLearningStore.key:
              '{"version":1,"lastCategory":"cafe","categories":{"cafe":'
              '{"completed":["sign/sign:coffee"],"earned":[],'
              '"position":null,"offset":0}}}',
        });
        final study = CategoryLearningStore(
          await SharedPreferences.getInstance(),
        );
        addTearDown(study.dispose);
        expect(study.saveFailed, isFalse);
        final cards = study.cards('cafe');
        final coffee = cards.firstWhere((c) => c.id == 'sign/sign:coffee');
        expect(study.partsDone('cafe', coffee), cardParts(coffee).toSet());
        for (final card in cards.where((c) => c != coffee)) {
          expect(study.partsDone('cafe', card), isEmpty);
        }
        expect(study.progress('cafe'), 1 / cards.length);
      },
    );

    test('completing the card the usual way fills every part', () async {
      final study = CategoryLearningStore(
        await SharedPreferences.getInstance(),
      );
      addTearDown(study.dispose);
      final card = study
          .cards('cafe')
          .firstWhere((c) => cardParts(c).length >= 2);
      await study.completePart('cafe', card.id, cardParts(card).first);
      await study.complete('cafe', card.id);
      expect(study.partsDone('cafe', card), cardParts(card).toSet());
      expect(study.state('cafe').parts, isEmpty);
    });
  });

  group('card grid', () {
    Future<(CategoryLearningStore, ReadingPositionStore)> gridFixture(
      WidgetTester t,
    ) async {
      viewport(t, const Size(390, 844));
      final prefs = await SharedPreferences.getInstance();
      final store = LearningStore(prefs);
      final reading = ReadingPositionStore(prefs);
      addTearDown(reading.dispose);
      await t.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                key: const ValueKey('open'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => ReferenceLessonGrid(
                      category: travelCatalog.category('cafe')!,
                      store: store,
                      reading: reading,
                      voice: _Voice(),
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await t.tap(key('open'));
      await t.pumpAndSettle();
      return (reading.integrated, reading);
    }

    testWidgets('shows three columns and about three rows', (t) async {
      final (study, _) = await gridFixture(t);
      expect(find.byType(ReferenceLesson), findsNothing);
      final a = t.getRect(key('grid-card-0'));
      final b = t.getRect(key('grid-card-1'));
      final c = t.getRect(key('grid-card-2'));
      final d = t.getRect(key('grid-card-3'));
      expect(a.top, b.top);
      expect(b.top, c.top);
      expect(d.top, greaterThan(a.bottom));
      expect(d.left, a.left);
      // Uniform heights regardless of title length.
      for (var i = 0; i < 6; i++) {
        expect(t.getRect(key('grid-card-$i')).height, a.height);
      }
      expect(t.getRect(key('grid-card-8')).bottom, lessThan(844));
      expect(
        find.text('0 / ${study.cards('cafe').length} cards completed'),
        findsOneWidget,
      );
      expect(key('grid-cards-left'), findsOneWidget);
      expect(key('grid-category-test'), findsNothing);
      expect(t.takeException(), isNull);
    });

    Finder grid(int i) => key('grid-card-$i');
    Future<void> next(WidgetTester t) async {
      await t.tap(key('lesson-step-next'));
      await t.pumpAndSettle();
    }

    testWidgets(
      'a card is one mini lesson: steps change in place, one save per step',
      (t) async {
        final (study, _) = await gridFixture(t);
        final cards = study.cards('cafe');
        final card = cards.first; // 커피: sign, words, sentences
        final parts = cardParts(card);
        expect(parts, ['sign', 'words', 'expressions']);
        await t.tap(grid(0));
        await t.pumpAndSettle();
        final route = ModalRoute.of(t.element(key('lesson-card-${card.id}')));
        // No card-to-card navigation inside the lesson.
        expect(key('lesson-next-card'), findsNothing);
        expect(key('lesson-previous-card'), findsNothing);
        expect(find.text('1 / ${cards.length}'), findsNothing);
        expect(key('lesson-step-sign'), findsOneWidget);
        expect(find.text('Step 1 of 3 · Sign'), findsOneWidget);
        expect(key('lesson-step-back'), findsNothing);

        await next(t);
        expect(key('lesson-step-words'), findsOneWidget);
        expect(key('integrated-word-vocab:milk'), findsOneWidget);
        expect(study.partsDone('cafe', card), {'sign'});
        // Same route: steps are not pushed as pages.
        expect(
          ModalRoute.of(t.element(key('lesson-card-${card.id}'))),
          same(route),
        );
        await t.tap(key('lesson-step-back'));
        await t.pumpAndSettle();
        expect(key('lesson-step-sign'), findsOneWidget);
        await next(t); // already saved: no second save
        expect(study.partsDone('cafe', card), {'sign'});
        await next(t);
        expect(key('lesson-step-expressions'), findsOneWidget);
        expect(find.text('커피 한 잔 주세요.'), findsOneWidget);
        expect(study.completed('cafe'), isEmpty);
        await next(t);
        expect(key('lesson-complete'), findsOneWidget);
        expect(study.completed('cafe'), {card.id});
        expect(study.todayCount, 1);
        await t.tap(key('lesson-finish'));
        await t.pumpAndSettle();
        expect(find.byType(ReferenceLesson), findsNothing);
        expect(
          find.descendant(of: grid(0), matching: key('grid-card-done')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: grid(0), matching: find.text('3/3')),
          findsOneWidget,
        );
        expect(
          find.text('1 / ${cards.length} cards completed'),
          findsOneWidget,
        );
        expect(t.takeException(), isNull);
      },
    );

    testWidgets(
      'leaving mid-lesson keeps the saved step; app and system Back agree',
      (t) async {
        final (study, _) = await gridFixture(t);
        final card = study.cards('cafe').first;
        await t.tap(grid(0));
        await t.pumpAndSettle();
        await next(t);
        await t.tap(back);
        await t.pumpAndSettle();
        expect(find.byType(ReferenceLesson), findsNothing);
        expect(
          find.descendant(of: grid(0), matching: find.text('1/3')),
          findsOneWidget,
        );
        await t.tap(grid(0));
        await t.pumpAndSettle();
        expect(find.text('Step 2 of 3 · Related words'), findsOneWidget);
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        expect(find.byType(ReferenceLesson), findsNothing);
        expect(key('lesson-card-grid'), findsOneWidget);
        // A fresh store (app restart) restores the same step.
        final restarted = CategoryLearningStore(study.prefs);
        addTearDown(restarted.dispose);
        expect(restarted.partsDone('cafe', card), {'sign'});
      },
    );

    testWidgets('taps that land while the lesson slides in are ignored', (
      t,
    ) async {
      final (study, _) = await gridFixture(t);
      final card = study.cards('cafe').first;
      await t.tap(grid(0));
      await t.pump(const Duration(milliseconds: 60));
      final nextStep = key('lesson-step-next');
      if (nextStep.evaluate().isNotEmpty) {
        await t.tap(nextStep, warnIfMissed: false);
      }
      await t.pumpAndSettle();
      expect(study.partsDone('cafe', card), isEmpty);
    });

    testWidgets('100% opens the category test from the grid', (t) async {
      final (study, _) = await gridFixture(t);
      for (final card in study.cards('cafe')) {
        await study.complete('cafe', card.id);
      }
      await t.pumpAndSettle();
      expect(find.text('Learning progress 100%'), findsOneWidget);
      expect(key('grid-cards-left'), findsNothing);
      for (var i = 0; i < 3; i++) {
        expect(
          find.descendant(
            of: key('grid-card-$i'),
            matching: key('grid-card-done'),
          ),
          findsOneWidget,
        );
      }
      await t.tap(key('grid-category-test'));
      await t.pumpAndSettle();
      expect(find.byType(ReferenceCategoryTest), findsOneWidget);
      expect(study.session('cafe'), isNotNull);
      expect(study.earned('cafe'), isEmpty);
    });
  });

  group('home app', () {
    Future<void> launch(WidgetTester t) async {
      viewport(t, const Size(390, 844));
      SharedPreferences.setMockInitialValues({'ganpan.ui.locale.v1': 'en'});
      final store = LearningStore(await SharedPreferences.getInstance());
      addTearDown(store.dispose);
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
    }

    testWidgets('Start opens the card grid, not the first card', (t) async {
      await launch(t);
      await t.tap(mainTab(0));
      await t.pumpAndSettle();
      await tapVisible(t, key('learn-category-${travelCategories.first.id}'));
      expect(find.byType(ReferenceLessonGrid), findsOneWidget);
      expect(find.byType(ReferenceLesson), findsNothing);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(ReferenceLessonGrid), findsNothing);
    });

    testWidgets('swipes and arrows wrap around both ends', (t) async {
      await launch(t);
      await t.tap(mainTab(0));
      await t.pumpAndSettle();
      final first = travelCategories.first, last = travelCategories.last;
      Finder start(TravelCategory c) => key('learn-category-${c.id}');
      Future<void> swipe(double dx) async {
        await t.fling(key('learning-carousel'), Offset(dx, 0), 800);
        await t.pumpAndSettle();
      }

      expect(start(first).hitTestable(), findsOneWidget);
      await swipe(300); // previous, from the first category
      expect(start(last).hitTestable(), findsOneWidget);
      expect(
        find.text('${travelCategories.length} / ${travelCategories.length}'),
        findsOneWidget,
      );
      await swipe(-300); // next, from the last category
      expect(start(first).hitTestable(), findsOneWidget);
      await swipe(-300);
      expect(start(travelCategories[1]).hitTestable(), findsOneWidget);

      // Arrows wrap the same way and rapid taps add up.
      await t.tap(key('category-previous').hitTestable());
      await t.pumpAndSettle();
      await t.tap(key('category-previous').hitTestable());
      await t.pumpAndSettle();
      expect(start(last).hitTestable(), findsOneWidget);
      // A burst of taps: the page ignores taps while it slides, so the
      // title, start button and position always agree afterwards.
      final next = t.getCenter(key('category-next').hitTestable());
      for (var i = 0; i < 3; i++) {
        await t.tapAt(next);
        await t.pump(const Duration(milliseconds: 60));
      }
      await t.pumpAndSettle();
      expect(start(first).hitTestable(), findsOneWidget);
      expect(
        find.text('1 / ${travelCategories.length}').hitTestable(),
        findsOneWidget,
      );
      // Reversing mid-slide settles on a whole category.
      await t.tapAt(next);
      await t.pump(const Duration(milliseconds: 100));
      await t.fling(key('learning-carousel'), const Offset(300, 0), 800);
      await t.pumpAndSettle();
      final shown = travelCategories
          .where((c) => start(c).hitTestable().evaluate().isNotEmpty)
          .toList();
      expect(shown, hasLength(1));
      final at = travelCategories.indexOf(shown.single);
      expect(
        find.text('${at + 1} / ${travelCategories.length}').hitTestable(),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);
    });

    testWidgets('the language popover is small, under the button, and closes', (
      t,
    ) async {
      await launch(t);
      final button = key('home-language');
      await t.tap(button);
      await t.pumpAndSettle();
      final items = find.byType(PopupMenuItem<Locale>);
      expect(items, findsNWidgets(6));
      final menu = t.getRect(items.first);
      expect(menu.width, inInclusiveRange(220, 250));
      expect(menu.height, inInclusiveRange(44, 48));
      expect(menu.top, greaterThanOrEqualTo(t.getRect(button).bottom));
      expect(t.getRect(items.last).right, lessThanOrEqualTo(390));
      expect(menu.left, greaterThanOrEqualTo(0));

      // Tapping outside closes it without changing the language.
      await t.tapAt(const Offset(40, 600));
      await t.pumpAndSettle();
      expect(items, findsNothing);
      expect(find.text('Home'), findsWidgets);

      await t.tap(button);
      await t.pumpAndSettle();
      await t.tap(find.text('한국어'));
      await t.pumpAndSettle();
      expect(items, findsNothing);
      expect(Localizations.localeOf(t.element(button)).languageCode, 'ko');
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('ganpan.ui.locale.v1'), isNot('en'));
      expect(t.takeException(), isNull);
    });
  });
}
