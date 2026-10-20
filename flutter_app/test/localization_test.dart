import 'dart:io';

import 'package:ganpan/screens/settings_panel.dart';
import 'package:ganpan/screens/interpreter_page.dart';
import 'package:ganpan/screens/travel_vocabulary_page.dart';
import 'package:ganpan/screens/travel_practice_page.dart';
import 'package:ganpan/screens/photo_lesson.dart';
import 'package:ganpan/screens/deck_page.dart';
import 'package:ganpan/data/decks.dart';
import 'package:ganpan/data/signs.dart';

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:ganpan/voice_service.dart';
import 'package:ganpan/path/stage_lesson.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/message_catalog.dart';
import 'package:ganpan/path/curriculum.dart';
import 'package:ganpan/path/path_store.dart';
import 'package:ganpan/travel/travel_store.dart';
import 'package:ganpan/travel/travel_exercise.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'device fallback and explicit preference are independent of learning keys',
    () async {
      expect(supportedLocale(const Locale('fr')).languageCode, 'en');
      expect(
        supportedLocale(const Locale('zh', 'TW')),
        const Locale('zh', 'CN'),
      );
      for (final locale in uiLocales) {
        expect(supportedLocale(locale), locale);
      }
      SharedPreferences.setMockInitialValues({
        'ganpan.learning.v2': 'original',
        'ganpan.path.v1': 'stages',
        'ganpan.travel.v1': 'book',
      });
      final prefs = await SharedPreferences.getInstance();
      final controller = LocaleController(prefs);
      expect(controller.selected, isNull);
      for (final locale in uiLocales) {
        expect(await controller.select(locale), isTrue);
        expect(LocaleController(prefs).selected, locale);
        expect(prefs.getString('ganpan.learning.v2'), 'original');
        expect(prefs.getString('ganpan.path.v1'), 'stages');
        expect(prefs.getString('ganpan.travel.v1'), 'book');
      }
    },
  );
  for (final locale in uiLocales) {
    test(
      '${locale.languageCode} content choices are unique and grade by IDs',
      () async {
        final l = await AppLocalizations.delegate.load(locale);
        expect(curriculum.length, 28);
        expect(learningFields.length, 6);
        for (final stage in curriculum) {
          for (final q in stage.questions) {
            final labels = q.options.map((o) => translate(l, o)).toList();
            expect(
              labels.toSet().length,
              labels.length,
              reason: '${stage.id}/${q.id}: $labels',
            );
            expect(
              q.options.where((o) => q.optionId(o) == q.answerId).length,
              1,
            );
            if (q.type != ExerciseType.sentence) {
              expect(translate(l, q.answer), isNot(q.card.ko));
            }
          }
        }
        for (final word in travelBasics) {
          for (final type in TravelExerciseType.values) {
            final q = TravelExercise(word, type, travelBasics);
            expect(
              q.options.map((o) => translate(l, o)).toSet().length,
              q.options.length,
              reason: word.id,
            );
            expect(
              q.options.where((o) => q.optionId(o) == q.answerId).length,
              1,
            );
          }
        }
        for (final w in allContent) {
          expect(messages.containsKey(w.en), isTrue, reason: w.id);
          expect(messages.containsKey(w.translation), isTrue, reason: w.id);
          for (final value in [w.context, w.note]) {
            if (value.isNotEmpty) {
              expect(messages.containsKey(value), isTrue, reason: w.id);
            }
          }
          if (locale.languageCode != 'en') {
            expect(translate(l, w.en), isNot(w.en));
          }
        }
      },
    );
    testWidgets(
      '${locale.languageCode} five tabs fit 320 at 2x and preserve records',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        SharedPreferences.setMockInitialValues({
          LocaleController.key: locale.languageCode,
        });
        final prefs = await SharedPreferences.getInstance();
        final store = LearningStore(prefs);
        await tester.pumpWidget(GanpanApp(store: store));
        await tester.pumpAndSettle();
        final bar = find.byType(NavigationBar);
        for (final scale in [1.0, 2.0]) {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          await tester.pumpAndSettle();
          for (var i = 0; i < 5; i++) {
            final destination = find
                .descendant(
                  of: bar,
                  matching: find.byType(NavigationDestination),
                )
                .at(i);
            await tester.tap(destination);
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull, reason: 'tab $i');
            expect(
              find.byKey(const ValueKey('ui-language-menu')),
              findsOneWidget,
            );
          }
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pumpAndSettle();
      },
    );
  }
  test('legacy stage answers and new ID submissions survive restart', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final learning = LearningStore(prefs);
    final path = PathStore(learning);
    final a = (await path.start(curriculum.first))!;
    final q = a.stage.questions.first;
    expect(await path.submit(a, q.answerId), isTrue);
    expect(a.correct, 1);
    expect(a.answers[q.id], q.answer);
    final saved = jsonDecode(prefs.getString(PathStore.key)!) as Map;
    expect((saved['attempts'] as List).first['answerIds'][q.id], q.cardId);
    expect(PathStore(learning).attempts[a.id]!.correct, 1);
    final legacy = Map<String, dynamic>.from(
      (saved['attempts'] as List).first as Map,
    )..remove('answerIds');
    expect(StageAttempt.fromJson(legacy).correct, 1);
  });
  testWidgets(
    'device locale, all four menu choices, override and tab state survive',
    (tester) async {
      tester.platformDispatcher.localesTestValue = [const Locale('ja')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await tester.pumpWidget(GanpanApp(store: LearningStore(prefs)));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<NavigationDestination>(
              find.byType(NavigationDestination).at(2),
            )
            .label,
        'ホーム',
      );
      await tester.tap(find.byType(NavigationDestination).last);
      await tester.pumpAndSettle();
      for (final locale in uiLocales) {
        await tester.tap(find.byKey(const ValueKey('ui-language-menu')));
        await tester.pumpAndSettle();
        expect(find.byType(CheckedPopupMenuItem<Locale>), findsNWidgets(4));
        await tester.tap(
          find.byWidgetPredicate(
            (w) =>
                w is CheckedPopupMenuItem<Locale> &&
                w.value?.languageCode == locale.languageCode,
          ),
        );
        await tester.pumpAndSettle();
        expect(prefs.getString(LocaleController.key), locale.languageCode);
        expect(
          tester
              .widget<NavigationBar>(find.byType(NavigationBar))
              .selectedIndex,
          4,
        );
        final context = tester.element(find.byType(NavigationBar));
        expect(
          Localizations.localeOf(context).languageCode,
          locale.languageCode,
        );
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
    },
  );
  testWidgets(
    'changing language mid-stage preserves selected and submitted answers',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final learning = LearningStore(prefs);
      final path = PathStore(learning);
      final a = (await path.start(curriculum.first))!;
      final q = a.stage.questions.first;
      final locale = LocaleController(prefs);
      final voice = VoiceService();
      await tester.pumpWidget(
        LocaleScope(
          controller: locale,
          child: ListenableBuilder(
            listenable: locale,
            builder: (context, _) => MaterialApp(
              locale: locale.selected ?? const Locale('en'),
              supportedLocales: uiLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              home: StageLesson(store: path, attempt: a, voice: voice),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('option-${q.answer}')));
      await tester.pumpAndSettle();
      await locale.select(const Locale('ja'));
      await tester.pumpAndSettle();
      final l = await AppLocalizations.delegate.load(const Locale('ja'));
      await tester.ensureVisible(find.text(translate(l, 'Check answer')));
      await tester.tap(find.text(translate(l, 'Check answer')));
      await tester.pumpAndSettle();
      expect(a.correct, 1);
      expect(a.answers[q.id], q.answer);
      await locale.select(const Locale('ko'));
      await tester.pumpAndSettle();
      expect(a.correct, 1);
      expect(find.text('정답이에요!'), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      voice.dispose();
      path.dispose();
      locale.dispose();
    },
  );
  test(
    'UI language never changes Korean learning or interpreter voice locales',
    () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
            call,
          ) async {
            calls.add(call);
            if (call.method == 'getVoices') return <Map<String, String>>[];
            return call.method == 'isLanguageAvailable' ? true : 1;
          });
      SharedPreferences.setMockInitialValues({});
      final c = LocaleController(await SharedPreferences.getInstance());
      final voice = VoiceService();
      for (final locale in uiLocales) {
        await c.select(locale);
        calls.clear();
        await voice.say('약국');
        expect(
          calls.where((c) => c.method == 'setLanguage').last.arguments,
          'ko-KR',
        );
        expect(calls.where((c) => c.method == 'speak').last.arguments, '약국');
        await voice.stop();
        calls.clear();
        await voice.sayEnglish('Pharmacy');
        expect(
          calls.where((c) => c.method == 'setLanguage').last.arguments,
          'en-US',
        );
        await voice.stop();
      }
      voice.dispose();
      c.dispose();
    },
  );
  test('all four ARB catalogs have complete matching message keys', () {
    Set<String> keys(String code) =>
        (jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync()) as Map)
            .keys
            .cast<String>()
            .where((k) => !k.startsWith('@'))
            .toSet();
    for (final code in ['zh', 'ja', 'ko']) {
      expect(keys(code), keys('en'));
    }
  });
  for (final locale in uiLocales) {
    testWidgets(
      '${locale.languageCode} secondary screens and Korean cloze fit 320 at 2x',
      (tester) async {
        tester.view.physicalSize = const Size(320, 700);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final store = LearningStore(prefs);
        final voice = VoiceService();
        final localeController = LocaleController(prefs);
        final path = PathStore(store);
        final sentence = curriculum.firstWhere(
          (s) => s.type == ExerciseType.sentence,
        );
        final attempt = StageAttempt('localization-layout', sentence.id);
        final book = TravelStore(prefs, legacy: store);
        final pages = <Widget>[
          SettingsPage(store: store, voice: voice),
          InterpreterPage(voice: voice),
          TravelVocabularyPage(store: store, voice: voice),
          EmergencyPage(voice: voice),
          VoicePage(voice: voice),
          SignDeckPage(store: store, voice: voice, deck: signDecks.first),
          PhotoLesson(store: store, voice: voice, items: signCards),
          TravelPracticePage(
            book: book,
            voice: voice,
            items: travelBasics,
            type: TravelExerciseType.expression,
          ),
          StageLesson(store: path, voice: voice, attempt: attempt),
        ];
        for (final page in pages) {
          await tester.pumpWidget(
            LocaleScope(
              controller: localeController,
              child: MaterialApp(
                key: ValueKey(page.runtimeType),
                locale: locale,
                supportedLocales: uiLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                home: page,
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(
            tester.takeException(),
            isNull,
            reason: page.runtimeType.toString(),
          );
          expect(
            find.byKey(const ValueKey('ui-language-menu')),
            findsOneWidget,
          );
          if (page is StageLesson && locale.languageCode == 'ko') {
            final visible = tester
                .widgetList<Text>(find.byType(Text))
                .map((w) => w.data ?? '')
                .join('\n');
            expect(visible, contains('빈칸에 들어갈 한국어를 고르세요.'));
            expect(visible, contains('___'));
            expect(
              visible,
              isNot(contains(sentence.questions.first.card.example)),
            );
          }
          await tester.pumpWidget(const SizedBox());
          await tester.pumpAndSettle();
        }
        voice.dispose();
        book.dispose();
        path.dispose();
        localeController.dispose();
      },
    );
  }
}
