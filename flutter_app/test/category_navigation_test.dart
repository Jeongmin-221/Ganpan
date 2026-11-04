import 'package:ganpan/reference/reference_widgets.dart';
import 'package:ganpan/reference/reference_lesson.dart';
import 'package:ganpan/reference/reference_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/content.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/path/path_store.dart';
import 'package:ganpan/path/curriculum.dart';
import 'package:ganpan/travel/travel_store.dart';
import 'package:ganpan/screens/category_pages.dart';
import 'package:ganpan/theme/app_theme.dart';
import 'package:ganpan/voice_service.dart';
import 'package:ganpan/widgets/sign_photo.dart';

import 'support/travel_navigation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <MethodCall>[];
  bool available = true;
  setUp(() {
    calls.clear();
    available = true;
    SharedPreferences.setMockInitialValues({LocaleController.key: 'en'});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
      call,
    ) async {
      calls.add(call);
      if (call.method == 'getVoices') return [];
      return call.method == 'isLanguageAvailable' ? available : 1;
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

  Future<void> tap(WidgetTester t, Finder target) async {
    await revealCurrent(t, target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
  }

  Future<void> tab(WidgetTester t, int index) => tap(t, mainTab(index));
  Future<void> back(WidgetTester t) async {
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
  }

  Future<void> page(WidgetTester t, Widget child) async {
    await t.pumpWidget(MaterialApp(theme: ganpanTheme(), home: child));
    await t.pumpAndSettle();
  }

  testWidgets(
    'five tab order and shared categories agree with the same source',
    (t) async {
      await root(t);
      expect(selectedMainTab(t), 2);
      expect(mainTabLabels(t), ['Learn', 'Words', 'Home', 'Signs', 'Settings']);
      for (final entry in [
        (0, 'learn'),
        (1, 'vocabulary'),
        (3, 'sign-filter'),
      ]) {
        await tab(t, entry.$1);
        if (entry.$1 == 0) {
          expect(
            travelCatalog.categories.map((category) => category.id),
            travelCategories.map((category) => category.id),
          );
        }
        if (entry.$1 == 1) {
          await tap(
            t,
            find.byKey(const ValueKey('vocabulary-category-restaurant')),
          );
        }
        for (final category
            in entry.$1 == 0 ? <TravelCategory>[] : travelCategories) {
          await revealCurrent(
            t,
            find.byKey(
              ValueKey(
                entry.$1 == 3
                    ? 'sign-filter-${category.id}'
                    : 'vocabulary-category-${category.id}',
              ),
            ),
          );
          expect(
            find.byKey(
              ValueKey(
                entry.$1 == 3
                    ? 'sign-filter-${category.id}'
                    : 'vocabulary-category-${category.id}',
              ),
            ),
            findsOneWidget,
          );
        }
        await back(t);
        expect(selectedMainTab(t), 2);
      }
    },
  );

  testWidgets(
    'vocabulary search stays in category, details play real TTS and save old IDs',
    (t) async {
      final store = await root(t);
      await store.mark('sign:coffee', 'known');
      final original = store.prefs.getString(LearningStore.key);
      await tab(t, 1);
      await tap(t, find.byKey(const ValueKey('vocabulary-category-cafe')));
      await t.enterText(
        find.byKey(const ValueKey('category-search')),
        'coffee',
      );
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('browse-coffee')), findsOneWidget);
      expect(find.byKey(const ValueKey('browse-gimbap')), findsNothing);
      await tap(t, find.byKey(const ValueKey('browse-coffee')));
      expect(find.text('keopi'), findsWidgets);
      await tap(t, find.widgetWithText(RButton, 'Listen').first);
      expect(
        calls.any((c) => c.method == 'speak' && c.arguments == '커피'),
        isTrue,
      );
      await tap(t, find.widgetWithText(RButton, 'I know'));
      expect(store.isLearned('coffee'), isTrue);
      expect(store.marks['sign:coffee'], 'known');
      expect(store.prefs.getString(LearningStore.currentKey), isNot(original));
      expect(
        t.widget<EditableText>(find.byType(EditableText)).controller.text,
        'coffee',
      );
      await back(t);
      await tab(t, 1);
      expect(
        t.widget<EditableText>(find.byType(EditableText)).controller.text,
        'coffee',
      );
    },
  );

  testWidgets(
    'sign detail goes to exact sign in step 1 and Back restores detail and list',
    (t) async {
      await root(t);
      await tab(t, 3);
      await tap(t, find.byKey(const ValueKey('sign-filter-cafe')));
      await tap(t, find.byKey(const ValueKey('browse-sign:takeaway')));
      expect(find.byType(ReferenceSignDetail), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('sign-detail-audio')));
      expect(
        calls.any((c) => c.method == 'speak' && c.arguments == '포장'),
        isTrue,
      );
      await tap(t, find.byKey(const ValueKey('learn-this-sign')));
      final lesson = t.widget<ReferenceLesson>(find.byType(ReferenceLesson));
      expect(lesson.category.id, 'cafe');
      expect(lesson.initialSignId, 'sign:takeaway');
      expect(
        t
            .getSemantics(find.byKey(const ValueKey('lesson-step-0')))
            .flagsCollection
            .isSelected
            .toBoolOrNull(),
        isTrue,
      );
      final position = t.getTopLeft(find.text('포장').last).dy;
      expect(position, greaterThan(0));
      expect(position, lessThan(t.view.physicalSize.height));
      expect(mainTab(2), findsNothing);
      await back(t);
      expect(find.byType(ReferenceSignDetail), findsOneWidget);
      await back(t);
      expect(
        find.byKey(const ValueKey('browse-sign:takeaway')),
        findsOneWidget,
      );
      await back(t);
      await tab(t, 3);
      expect(find.byKey(const ValueKey('sign-filter-cafe')), findsOneWidget);
    },
  );

  testWidgets(
    'reading steps are freely selectable and missing photos do not block sentences or dialogue',
    (t) async {
      await root(t);
      await tab(t, 0);
      await chooseLearningCategory(t, 'stay');
      expect(find.text('호텔'), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('lesson-step-1')));
      expect(
        find.text(
          travelCatalog
              .relatedWordsForSign(travelCatalog.signsFor('stay').first.id)
              .first
              .ko,
        ),
        findsOneWidget,
      );
      await tap(t, find.byKey(const ValueKey('lesson-step-2')));
      expect(find.text('예약했어요.'), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('conversation-dialogues')));
      expect(find.text('예약하셨어요?'), findsOneWidget);
      expect(find.text('Traveler'), findsWidgets);
      await tap(
        t,
        find.byKey(const ValueKey('dialogue-line-dialogue:stay:prompt')),
      );
      expect(
        calls.any((c) => c.method == 'speak' && c.arguments == '예약하셨어요?'),
        isTrue,
      );
      await tap(t, find.byKey(const ValueKey('lesson-step-0')));
      expect(find.text('호텔'), findsOneWidget);
    },
  );

  testWidgets(
    'empty datasets, bad IDs and missing image paths render safe messages',
    (t) async {
      final store = LearningStore(await SharedPreferences.getInstance());
      final voice = VoiceService();
      addTearDown(voice.dispose);
      final empty = TravelCatalog(vocabulary: [], signs: [], dialogues: []);
      await page(
        t,
        CategoryLessonPage(
          categoryId: 'stay',
          store: store,
          voice: voice,
          catalog: empty,
        ),
      );
      for (var i = 0; i < 3; i++) {
        await tap(t, find.byKey(ValueKey('lesson-step-$i')));
        expect(
          find.text(
            i == 0
                ? 'No signs in this topic yet.'
                : i == 1
                ? 'No words in this topic yet.'
                : 'Nothing here yet',
          ),
          findsOneWidget,
        );
        expect(t.takeException(), isNull);
      }
      await page(
        t,
        SignDetailPage(
          categoryId: 'stay',
          signId: 'sign:coffee',
          store: store,
          voice: voice,
          catalog: travelCatalog,
        ),
      );
      expect(find.byKey(const ValueKey('learn-this-sign')), findsNothing);
      expect(
        find.textContaining('not available in this category'),
        findsOneWidget,
      );
      await page(
        t,
        CategoryLessonPage(categoryId: 'bad', store: store, voice: voice),
      );
      expect(find.text('No topic available.'), findsOneWidget);
      for (final image in [null, 'assets/missing.jpg']) {
        await page(
          t,
          SignPhoto(
            card: Word('bad', '간판', 'Sign', '', '', '', '', image: image),
          ),
        );
        expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
        expect(t.takeException(), isNull);
      }
    },
  );

  testWidgets(
    'browsing the new structure preserves settings, stages and saved phrases byte for byte',
    (t) async {
      final store = LearningStore(await SharedPreferences.getInstance());
      await store.setSetting('speed', .3);
      await store.setSetting('roman', false);
      await store.mark('coffee', 'known');
      final path = PathStore(store);
      final attempt = (await path.start(curriculum.first))!;
      await path.submit(attempt, attempt.stage.questions.first.answer);
      final book = TravelStore(store.prefs);
      await book.add('여기로 가 주세요.', 'Please go here.');
      final before = {
        for (final key in [LearningStore.key, PathStore.key, TravelStore.key])
          key: store.prefs.getString(key),
      };
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      for (final index in [0, 1, 3, 4, 2]) {
        await tab(t, index);
      }
      for (final entry in before.entries) {
        expect(store.prefs.getString(entry.key), entry.value);
      }
      expect(LearningStore(store.prefs).settings['roman'], isFalse);
      expect(PathStore(store).attempts[attempt.id]!.answers, attempt.answers);
      expect(TravelStore(store.prefs).saved.single.ko, '여기로 가 주세요.');
      book.dispose();
      path.dispose();
    },
  );

  testWidgets('unsupported Korean audio reports the real service failure', (
    t,
  ) async {
    available = false;
    await root(t);
    await tab(t, 3);
    await tap(t, find.byKey(const ValueKey('sign-filter-cafe')));
    await tap(t, find.byKey(const ValueKey('browse-sign:coffee')));
    await tap(t, find.byKey(const ValueKey('sign-detail-audio')));
    await revealCurrent(t, find.textContaining('Korean voice is unavailable'));
    expect(find.textContaining('Korean voice is unavailable'), findsOneWidget);
    expect(calls.where((c) => c.method == 'speak'), isEmpty);
  });

  for (final locale in uiLocales) {
    testWidgets(
      '${localeId(locale)} reading and detail routes fit 320px at 2x',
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
        await tab(t, 0);
        await chooseLearningCategory(t, 'stay');
        for (var i = 0; i < 3; i++) {
          await tap(t, find.byKey(ValueKey('lesson-step-$i')));
          expect(t.takeException(), isNull, reason: 'step $i');
        }
        await back(t);
        await tab(t, 3);
        await tap(t, find.byKey(const ValueKey('sign-filter-cafe')));
        await tap(t, find.byKey(const ValueKey('browse-sign:takeaway')));
        expect(t.takeException(), isNull, reason: 'sign detail');
        await tap(t, find.byKey(const ValueKey('learn-this-sign')));
        expect(t.takeException(), isNull, reason: 'sign lesson');
        await back(t);
        await back(t);
        await tab(t, 1);
        await tap(t, find.byKey(const ValueKey('vocabulary-category-stay')));
        await tap(t, find.byKey(const ValueKey('browse-reservation')));
        expect(t.takeException(), isNull, reason: 'word detail');
      },
    );
  }
}
