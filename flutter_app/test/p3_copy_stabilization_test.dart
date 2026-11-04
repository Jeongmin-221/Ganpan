import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/reading/reading_position.dart';
import 'package:ganpan/reference/reference_catalog.dart';
import 'package:ganpan/reference/reference_home.dart';
import 'package:ganpan/reference/reference_lesson.dart';
import 'package:ganpan/reference/reference_settings.dart';
import 'package:ganpan/theme/app_theme.dart';
import 'package:ganpan/voice_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Voice extends VoiceService {
  @override
  Future<void> stop() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({'p3-test-sentinel': 'unchanged'});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (_) async => 1,
        );
  });
  void viewport(WidgetTester t, {double width = 384}) {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = Size(width, 832);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
  }

  Future<void> mount(
    WidgetTester t,
    Widget page, {
    Locale locale = const Locale('en'),
  }) async {
    await t.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: ganpanTheme(),
        locale: locale,
        supportedLocales: uiLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(body: page),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> reveal(WidgetTester t, Finder target) async {
    if (target.evaluate().isEmpty) {
      await t.scrollUntilVisible(
        target,
        180,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await Scrollable.ensureVisible(t.element(target), alignment: .5);
    await t.pumpAndSettle();
  }

  test(
    'D06 hotel-only regional resources and D07 six-locale example copy',
    () async {
      const expected = {
        'zh-CN': ['预订', '我预订了房间。', '您预订房间了吗？'],
        'zh-TW': ['訂房', '我有訂房。', '您有訂房嗎？'],
        'zh-HK': ['預訂', '我已預訂房間。', '您有預訂房間嗎？'],
      };
      const intros = [
        'Learn Korean with sign examples',
        '간판 예시로 배우는 한국어',
        '通过招牌示例学韩语',
        '看板の例で学ぶ韓国語',
        '透過招牌範例學韓語',
        '從招牌示例學韓語',
      ];
      missingTranslationKeys.clear();
      for (var i = 0; i < uiLocales.length; i++) {
        final l = await AppLocalizations.delegate.load(uiLocales[i]);
        expect(l.rHomeSignIntro, intros[i]);
        expect(l.rHomeSignIntro, isNot(contains('real signs')));
        final row = expected[localeId(uiLocales[i])];
        if (row == null) continue;
        for (final key in ['content_reservation_meaning', 'm024']) {
          expect(translateKey(l, key), row[0]);
        }
        for (final key in ['content_reservation_exampleMeaning', 'm025']) {
          expect(translateKey(l, key), row[1]);
        }
        for (final key in [
          'content_dialogue_stay_prompt_meaning',
          'tHaveReservation',
        ]) {
          expect(translateKey(l, key), row[2]);
        }
        expect(translate(l, 'Reservation'), row[0]);
        expect(translate(l, 'I have a reservation.'), row[1]);
      }
      expect(travelCatalog.word('reservation')!.ko, '예약');
      expect(travelCatalog.word('reservation')!.example, '예약했어요.');
      expect(missingTranslationKeys, isEmpty);
    },
  );

  test(
    'D10 ICU 0/1/2/10 counts and numeric-only legacy aliases in six locales',
    () async {
      for (final locale in uiLocales) {
        final l = await AppLocalizations.delegate.load(locale);
        for (final n in [0, 1, 2, 10]) {
          final expected = switch (localeId(locale)) {
            'en' => [
              '$n ${n == 1 ? 'word' : 'words'}',
              '$n ${n == 1 ? 'sign' : 'signs'}',
              '$n ${n == 1 ? 'result' : 'results'}',
            ],
            'ko-KR' => ['단어 $n개', '간판 $n개', '결과 $n개'],
            'zh-CN' => ['$n个单词', '$n个招牌', '$n条结果'],
            'ja-JP' => ['単語$n個', '看板$n個', '結果$n件'],
            'zh-TW' => ['單字 $n 個', '招牌 $n 個', '$n筆結果'],
            _ => ['詞彙 $n 個', '招牌 $n 個', '$n個結果'],
          };
          expect(l.rWordCount(n), expected[0]);
          expect(l.rSignCount(n), expected[1]);
          expect(l.rResultCount(n), expected[2]);
          expect(l.rCategoryCounts(n, n), '${expected[0]} · ${expected[1]}');
          for (var i = 0; i < 3; i++) {
            expect(
              translate(l, '$n ${['words', 'signs', 'results'][i]}'),
              expected[i],
            );
            expect(
              translateKey(
                l,
                ['rWordCount', 'rSignCount', 'rResultCount'][i],
                args: ['$n'],
              ),
              expected[i],
            );
          }
          expect(
            translate(l, '$n words · $n signs'),
            '${expected[0]} · ${expected[1]}',
          );
        }
        // These must not be mistaken for numeric counts or passed to num.parse.
        expect(translate(l, 'These words'), 'These words');
        expect(translate(l, 'Several signs'), 'Several signs');
        expect(
          l.rCategoryCounts(1, 2),
          '${l.rWordCount(1)} · ${l.rSignCount(2)}',
        );
        expect(translate(l, '1 words · 2 signs'), l.rCategoryCounts(1, 2));
        expect(translate(l, '2 words · 1 signs'), l.rCategoryCounts(2, 1));
        for (final n in [0, 1, 2, 10]) {
          expect(
            translate(l, '$n signs · offline examples'),
            l.rSignExamplesCount(n),
          );
          expect(
            translate(l, '$n signs · 1 known'),
            l.rSignsKnownCount(n, '1'),
          );
          expect(
            translate(l, '$n signs · about 2 min'),
            l.rSignsMinutesCount(n, '2'),
          );
          expect(
            translate(l, '$n signs · 1 travel words learned'),
            l.rLearnedCounts(n, 1),
          );
          expect(
            translate(l, '1 / $n signs learned · 1 words & signs collected'),
            l.rCollectionCounts('1', n, 1),
          );
        }
        if (locale.languageCode == 'en') {
          expect(l.rSignExamplesCount(1), '1 sign · offline examples');
          expect(l.rLearnedCounts(1, 1), '1 sign · 1 travel word learned');
          expect(
            l.rCollectionCounts('1', 1, 1),
            '1 / 1 sign learned · 1 word or sign collected',
          );
        }
      }
    },
  );

  testWidgets(
    'D07/D09 home code, full AX name, settings, persistence and narrow fallback',
    (t) async {
      viewport(t);
      final prefs = await SharedPreferences.getInstance(),
          store = LearningStore(await SharedPreferences.getInstance());
      addTearDown(store.dispose);
      await store.setSetting('goal', 10);
      final before = prefs.getString(LearningStore.currentKey);
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      for (final locale in uiLocales) {
        final controller = LocaleScope.of(
          t.element(find.byType(ReferenceHome)),
        )!;
        expect(await controller.select(locale), true);
        await t.pumpAndSettle();
        final context = t.element(find.byType(ReferenceHome));
        final button = find.byKey(const ValueKey('home-language'));
        final id = localeId(locale);
        expect(
          find.descendant(of: button, matching: find.text(languageCodes[id]!)),
          findsOneWidget,
        );
        expect(
          t.getSemantics(button).label,
          uiKey(
            context,
            'rDisplayLanguageSelected',
            args: [languageNames[id]!],
          ),
        );
        expect(find.byKey(const ValueKey('home-continue')), findsOneWidget);
        expect(find.text('Learn Korean from real signs'), findsNothing);
        final restored = LocaleController(prefs);
        expect(restored.selected, locale);
        restored.dispose();
        expect(Localizations.localeOf(context), locale);
        await t.tap(button);
        await t.pumpAndSettle();
        expect(find.text(languageNames[id]!), findsOneWidget);
        await t.tap(find.byKey(const ValueKey('reference-tab-2')));
        await t.pumpAndSettle();
      }
      t.view.physicalSize = const Size(320, 832);
      await t.pumpAndSettle();
      final button = find.byKey(const ValueKey('home-language'));
      expect(
        find.descendant(of: button, matching: find.text('HK')),
        findsNothing,
      );
      expect(t.getSemantics(button).label, contains(languageNames['zh-HK']!));
      expect(prefs.getString(LearningStore.currentKey), before);
      expect(prefs.getString('p3-test-sentinel'), 'unchanged');
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'D06 vocabulary and stay dialogue use the same hotel terminology',
    (t) async {
      viewport(t);
      final store = LearningStore(await SharedPreferences.getInstance()),
          voice = _Voice();
      final reading = ReadingPositionStore(store.prefs);
      addTearDown(store.dispose);
      addTearDown(voice.dispose);
      addTearDown(reading.dispose);
      final locale = uiLocales[2];
      await mount(
        t,
        ReferenceWords(store: store, voice: voice, onTranslate: () {}),
        locale: locale,
      );
      await t.enterText(
        find.byKey(const ValueKey('category-search')),
        'reservation',
      );
      await t.pumpAndSettle();
      expect(find.text('预订'), findsOneWidget);
      expect(find.text('1条结果'), findsOneWidget);
      await mount(
        t,
        ReferenceLesson(
          category: travelCatalog.category('stay')!,
          store: store,
          voice: voice,
          reading: reading,
          initialStep: 2,
        ),
        locale: locale,
      );
      await reveal(t, find.byKey(const ValueKey('conversation-dialogues')));
      await t.tap(find.byKey(const ValueKey('conversation-dialogues')));
      await t.pumpAndSettle();
      await reveal(t, find.text('我预订了房间。'));
      expect(find.text('您预订房间了吗？'), findsOneWidget);
      expect(find.text('예약하셨어요?'), findsOneWidget);
      expect(find.text('예약했어요.'), findsOneWidget);
      expect(store.prefs.getString(LearningStore.currentKey), isNull);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'D10 actual goal, search and sign count labels use native messages',
    (t) async {
      viewport(t);
      final store = LearningStore(await SharedPreferences.getInstance()),
          voice = _Voice();
      addTearDown(store.dispose);
      addTearDown(voice.dispose);
      for (final locale in [uiLocales[0], uiLocales[1]]) {
        for (final n in [1, 2, 10]) {
          await store.setSetting('goal', n);
          await mount(
            t,
            ReferenceSettings(store: store, voice: voice),
            locale: locale,
          );
          final goal = find.byKey(const ValueKey('settings-goal'));
          await reveal(t, goal);
          expect(
            find.descendant(
              of: goal,
              matching: find.text(
                locale.languageCode == 'en'
                    ? '$n ${n == 1 ? 'word' : 'words'}'
                    : '단어 $n개',
              ),
            ),
            findsOneWidget,
          );
          expect(store.settings['goal'], n);
        }
      }
      await mount(
        t,
        ReferenceWords(store: store, voice: voice, onTranslate: () {}),
      );
      await t.enterText(
        find.byKey(const ValueKey('category-search')),
        'coffee',
      );
      await t.pumpAndSettle();
      expect(find.text('1 result'), findsOneWidget);
      await t.enterText(
        find.byKey(const ValueKey('category-search')),
        'no_such_fixture',
      );
      await t.pumpAndSettle();
      expect(find.text('0 results'), findsOneWidget);
      await mount(
        t,
        ReferenceSigns(
          store: store,
          voice: voice,
          onLearn: (_, {resume, signId}) {},
        ),
      );
      expect(find.text('68 signs'), findsOneWidget);
      final stay = find.byKey(const ValueKey('sign-filter-stay'));
      await reveal(t, stay);
      await t.tap(stay);
      await t.pumpAndSettle();
      expect(find.text('10 signs'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
}
