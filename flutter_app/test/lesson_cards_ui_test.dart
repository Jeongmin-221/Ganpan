import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/reference/reference_lesson_grid.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/reading/category_learning_store.dart';
import 'package:ganpan/reading/integrated_cards.dart';
import 'package:ganpan/reading/reading_position.dart';
import 'package:ganpan/reference/reference_category_test.dart';
import 'package:ganpan/reference/reference_catalog.dart';
import 'package:ganpan/reference/reference_lesson.dart';
import 'package:ganpan/reference/reference_saved.dart';
import 'package:ganpan/reference/reference_widgets.dart';
import 'package:ganpan/travel/travel_store.dart';
import 'package:ganpan/voice_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import 'integrated_learning_test.dart'
    show smallIntegratedCatalog, RejectIntegratedWrite;
import 'support/travel_navigation.dart';

import 'support/card_quiz.dart';

class _Voice extends VoiceService {
  final spoken = <String>[];
  final rates = <double>[];
  @override
  Future<void> say(String text) async {
    spoken.add(text);
    rates.add(rate);
  }

  void failPlayback() {
    status = VoiceService.volumeUnavailable;
    notifyListeners();
  }

  @override
  Future<void> stop() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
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
  late LearningStore store;
  late ReadingPositionStore reading;
  late _Voice voice;
  Finder key(String value) => find.byKey(ValueKey(value));
  void viewport(WidgetTester t, {double width = 390}) {
    t.view.physicalSize = Size(width, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
  }

  Future<void> tap(WidgetTester t, Finder target) async {
    await t.ensureVisible(target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
  }

  Future<void> fixture(
    WidgetTester t, {
    bool small = true,
    double width = 390,
    double scale = 1,
    bool reduced = false,
  }) async {
    viewport(t, width: width);
    final prefs = await SharedPreferences.getInstance();
    store = LearningStore(prefs);
    reading = ReadingPositionStore(prefs);
    voice = _Voice();
    addTearDown(store.dispose);
    addTearDown(reading.dispose);
    addTearDown(voice.dispose);
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: reduced,
          ),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const ValueKey('fixture-open'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => ReferenceLessonGrid(
                    category: travelCatalog.category('cafe')!,
                    store: store,
                    reading: reading,
                    voice: voice,
                    catalog: small ? smallIntegratedCatalog() : null,
                  ),
                ),
              ),
              child: const Text('Open fixture'),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await tap(t, key('fixture-open'));
  }

  /// Opens grid card [i] and studies every step of its mini lesson. A card
  /// that was already finished returns to the grid from its last step.
  Future<void> study(WidgetTester t, int i) async {
    await tap(t, key('grid-card-$i'));
    for (
      var n = 0;
      n < 6 &&
          key('lesson-complete').evaluate().isEmpty &&
          key('lesson-step-next').evaluate().isNotEmpty;
      n++
    ) {
      await answerCardQuiz(t);
      await tap(t, key('lesson-step-next'));
    }
    if (key('lesson-complete').evaluate().isNotEmpty) {
      await tap(t, key('lesson-finish'));
    }
    expect(find.byType(ReferenceLesson), findsNothing);
  }

  Future<CategoryLearningStore> beginTest(WidgetTester t) async {
    for (var i = 0; i < 3; i++) {
      await study(t, i);
    }
    expect(find.text('Learning progress 100%'), findsOneWidget);
    await tap(t, key('grid-category-test'));
    return t
        .widget<ReferenceCategoryTest>(find.byType(ReferenceCategoryTest))
        .study;
  }

  Future<void> round(
    WidgetTester t,
    CategoryLearningStore study, {
    bool wrongFirst = false,
  }) async {
    while (!study.session('cafe')!.finished) {
      final test = study.session('cafe')!;
      final q = study
          .questions('cafe')
          .firstWhere((q) => q.id == test.queue[test.cursor]);
      final options = q.localized(q.english)!;
      final choice = wrongFirst && test.cursor == 0
          ? options.options.firstWhere((c) => c.key != q.target.key).key
          : q.target.key;
      await tap(t, key('test-answer-$choice'));
      expect(
        find.textContaining(
          wrongFirst && test.cursor == 0 ? 'The answer is' : 'You got it!',
        ),
        findsOneWidget,
      );
      await tap(t, key('category-test-next'));
    }
  }

  testWidgets(
    'one card is a short mini lesson: sign, then related words, then a conversation, with TTS',
    (t) async {
      await fixture(t, small: false);
      await tap(t, key('grid-card-0'));
      expect(key('lesson-step-sign'), findsOneWidget);
      expect(key('integrated-word-vocab:iced'), findsNothing);
      await tap(t, key('integrated-slow'));
      expect(voice.spoken.last, '카페');
      expect(voice.rates.last, .315);
      expect(voice.rate, store.settings['speed']);
      expect(reading.integrated.state('cafe').position, 'sign/sign:cafe');
      await tap(t, key('lesson-step-next'));
      expect(key('integrated-word-vocab:iced'), findsOneWidget);
      expect(key('integrated-word-vocab:decaf'), findsOneWidget);
      const order = '디카페인 아이스 아메리카노 한 잔 주세요.';
      expect(find.text(order), findsNothing);
      await tap(t, key('lesson-step-next'));
      expect(key('lesson-step-dialogue'), findsOneWidget);
      expect(find.text(order), findsOneWidget);
      await tap(t, key('dialogue-line-dialogue:card-cafe:line-1'));
      expect(voice.spoken.last, order);
      // Viewing steps never completes the card on its own.
      expect(reading.integrated.completed('cafe'), isEmpty);
      voice.failPlayback();
      await t.pumpAndSettle();
      expect(find.text(VoiceService.volumeUnavailable), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'failed completion is retryable and only unique saved completions unlock the test',
    (t) async {
      final platform = RejectIntegratedWrite();
      SharedPreferencesStorePlatform.instance = platform;
      await fixture(t);
      platform.fail = true;
      await tap(t, key('grid-card-0'));
      await tap(t, key('lesson-step-next'));
      expect(key('lesson-step-sign'), findsOneWidget);
      expect(find.textContaining('Could not save.'), findsOneWidget);
      platform.fail = false;
      for (var n = 0; n < 4 && key('lesson-complete').evaluate().isEmpty; n++) {
        await tap(t, key('lesson-step-next'));
      }
      await tap(t, key('lesson-finish'));
      expect(find.text('Learning progress 33%'), findsOneWidget);
      // Studying the same card again adds nothing.
      await study(t, 0);
      expect(find.text('Learning progress 33%'), findsOneWidget);
      expect(key('grid-category-test'), findsNothing);
      await study(t, 1);
      await study(t, 2);
      expect(key('grid-category-test'), findsOneWidget);
      expect(reading.collection.acquired, isEmpty);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'comprehensive test retries mistakes then saves all cards before a single 420ms reward',
    (t) async {
      await fixture(t);
      final study = await beginTest(t);
      await round(t, study, wrongFirst: true);
      expect(study.earned('cafe'), isEmpty);
      expect(study.progress('cafe'), 1);
      await tap(t, key('category-test-retry'));
      expect(study.session('cafe')!.queue.length, 1);
      await round(t, study);
      final collect = key('category-test-collect');
      await t.ensureVisible(collect);
      await t.pumpAndSettle();
      await t.tap(collect);
      await t.pump();
      await t.pump(const Duration(milliseconds: 180));
      expect(study.session('cafe')!.passed, true);
      expect(study.earned('cafe').length, 3);
      expect(
        t
            .widget<Transform>(key('category-collection-flight'))
            .transform
            .storage[0],
        lessThan(1),
      );
      await t.pumpAndSettle();
      expect(key('category-test-collection'), findsOneWidget);
      await tap(t, key('category-test-collection'));
      expect(find.text('커피'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'test exit keeps its exact answer and card completion; reduced motion skips the batch flight',
    (t) async {
      await fixture(t, reduced: true);
      final study = await beginTest(t);
      final q = study.questions('cafe').first;
      await tap(t, key('test-answer-${q.target.key}'));
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(ReferenceLessonGrid), findsOneWidget);
      expect(study.progress('cafe'), 1);
      await tap(t, key('grid-category-test'));
      expect(study.session('cafe')!.choice, q.target.key);
      await tap(t, key('category-test-next'));
      await round(t, study);
      await tap(t, key('category-test-collect'));
      expect(
        t
            .widget<Transform>(key('category-collection-flight'))
            .transform
            .storage[0],
        1,
      );
      expect(study.earned('cafe').length, 3);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'home language opens a checked dropdown without leaving Home and shares settings state',
    (t) async {
      viewport(t);
      store = LearningStore(await SharedPreferences.getInstance());
      addTearDown(store.dispose);
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      await tap(t, key('home-language'));
      expect(find.text('English'), findsOneWidget);
      expect(find.text('日本語'), findsOneWidget);
      await tap(t, find.text('日本語'));
      expect(store.prefs.getString(LocaleController.key), 'ja-JP');
      expect(find.byKey(const ValueKey('home-language')), findsOneWidget);
      expect(find.text('JP'), findsOneWidget);
      await tap(t, key('home-language'));
      await t.tapAt(const Offset(5, 700));
      await t.pumpAndSettle();
      expect(find.text('English'), findsNothing);
      await tap(t, key('reference-tab-4'));
      expect(find.byType(ReferenceLesson), findsNothing);
      final context = t.element(key('reference-tab-4'));
      expect(localeId(Localizations.localeOf(context)), 'ja-JP');
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'background road is swipeable and localized category titles do not repeat',
    (t) async {
      viewport(t);
      SharedPreferences.setMockInitialValues({LocaleController.key: 'ko-KR'});
      store = LearningStore(await SharedPreferences.getInstance());
      addTearDown(store.dispose);
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      await tap(t, key('reference-tab-0'));
      final pager = key('learning-carousel');
      final rect = t.getRect(pager);
      await t.dragFrom(
        Offset(rect.center.dx, rect.top + rect.height * .55),
        const Offset(-300, 0),
      );
      await t.pumpAndSettle();
      expect(key('learning-category-cafe'), findsOneWidget);
      await t.dragFrom(
        Offset(rect.center.dx, rect.top + rect.height * .55),
        const Offset(-300, 0),
      );
      await t.pumpAndSettle();
      expect(key('world-transport'), findsOneWidget);
      expect(
        find.descendant(
          of: key('learning-category-transport'),
          matching: find.text('교통'),
        ),
        findsOneWidget,
      );
      t.widget<PageView>(pager).controller!.jumpToPage(5);
      await t.pumpAndSettle();
      await tap(t, key('learn-category-directions'));
      await openGridCard(t);
      expect(
        key(
          'lesson-card-${integratedCards(travelCatalog, 'directions').first.id}',
        ),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'app Back and Android Back both return to the same category start screen',
    (t) async {
      viewport(t);
      store = LearningStore(await SharedPreferences.getInstance());
      addTearDown(store.dispose);
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      await tap(t, key('reference-tab-0'));
      await chooseLearningCategory(t, 'cafe');
      // App Back from a card returns to the card grid, then to the start.
      await tap(t, find.bySemanticsLabel('Back').first);
      expect(find.byType(ReferenceLesson), findsNothing);
      expect(find.byType(ReferenceLessonGrid), findsOneWidget);
      await tap(t, find.bySemanticsLabel('Back').first);
      expect(key('learn-category-cafe'), findsOneWidget);
      expect(find.byType(ReferenceLesson), findsNothing);
      await tap(t, key('learn-category-cafe'));
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(key('learn-category-cafe'), findsOneWidget);
      expect(find.byType(ReferenceLesson), findsNothing);
      await tap(t, key('reference-tab-3'));
      await tapVisible(t, key('browse-sign:pickup'));
      await tap(t, key('learn-this-sign'));
      final category = t
          .widget<ReferenceLesson>(find.byType(ReferenceLesson))
          .category
          .id;
      // Android Back matches app Back: card, then grid, then start.
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(ReferenceLessonGrid), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(ReferenceSignDetail), findsNothing);
      expect(key('learn-category-$category'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'long saved expressions and large-text cards retain stable vector controls without overflow',
    (t) async {
      await fixture(t, small: false, width: 320, scale: 2);
      await study(t, 0);
      expect(t.takeException(), isNull);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      final book = TravelStore(store.prefs);
      await book.add(
        '한국 여행 중에 길을 잃었어요. 가까운 지하철역으로 가는 길을 알려 주실 수 있나요?',
        'Please help me find the nearest subway station.',
      );
      book.dispose();
      await t.pumpWidget(
        MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: Scaffold(
            body: SavedExpressions(
              store: store,
              voice: voice,
              onTranslate: () {},
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      final deletion = find.byWidgetPredicate(
        (w) => w is IconButton && w.key.toString().contains('delete-saved'),
      );
      expect(
        find.descendant(of: deletion, matching: find.byType(Icon)),
        findsNothing,
      );
      expect(
        find.descendant(of: deletion, matching: find.byType(Ri)),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);
    },
  );
}
