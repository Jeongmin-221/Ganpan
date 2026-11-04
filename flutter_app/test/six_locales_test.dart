import 'package:ganpan/reference/reference_lesson.dart';

import 'support/travel_navigation.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/l10n/content_localization.dart';
import 'package:ganpan/l10n/content_catalog.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/path/path_store.dart';
import 'package:ganpan/travel/travel_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <MethodCall>[];
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    calls.clear();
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
  Future<void> tap(WidgetTester t, Finder target) async {
    await revealCurrent(t, target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
  }

  test('six distinct language-region-script combinations resolve without merging Chinese variants', () {
    expect(uiLocales.map(localeId), [
      'en',
      'ko-KR',
      'zh-CN',
      'ja-JP',
      'zh-TW',
      'zh-HK',
    ]);
    expect(uiLocales.map(localeId).toSet(), hasLength(6));
    expect(supportedLocale(const Locale('zh', 'TW')).scriptCode, 'Hant');
    expect(supportedLocale(const Locale('zh', 'HK')), uiLocales[5]);
    expect(
      supportedLocale(
        const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
      ),
      uiLocales[4],
    );
    expect(supportedLocale(const Locale('zh', 'CN')).scriptCode, 'Hans');
    expect(supportedLocale(const Locale('fr', 'FR')), const Locale('en'));
  });

  test('legacy preferences, BCP-47 tags and invalid records read safely without writing learning records', () async {
    final examples = {
      'en': 'en',
      'ko': 'ko-KR',
      'ja': 'ja-JP',
      'zh': 'zh-CN',
      'zh-TW': 'zh-TW',
      'zh_Hant_HK': 'zh-HK',
      'zh-Hans-CN': 'zh-CN',
      ' zh-TW ': 'zh-TW',
      '-': 'en',
      '--HK': 'en',
      '': 'en',
      'fr': 'en',
    };
    for (final entry in examples.entries) {
      SharedPreferences.setMockInitialValues({
        LocaleController.key: entry.key,
        LearningStore.key: 'unchanged',
      });
      final prefs = await SharedPreferences.getInstance();
      final controller = LocaleController(prefs);
      expect(localeId(controller.selected), entry.value);
      expect(prefs.getString(LocaleController.key), entry.key);
      expect(prefs.getString(LearningStore.key), 'unchanged');
      controller.dispose();
    }
    SharedPreferences.setMockInitialValues({LocaleController.key: 123});
    expect(
      LocaleController(await SharedPreferences.getInstance()).selected,
      const Locale('en'),
    );
  });

  test('region-specific text and ID-based meanings are independent of the English source bridge', () async {
    final tw = await AppLocalizations.delegate.load(uiLocales[4]);
    final hk = await AppLocalizations.delegate.load(uiLocales[5]);
    expect(translateKey(tw, 'content_takeaway_meaning'), '外帶');
    expect(translateKey(hk, 'content_takeaway_meaning'), '外賣');
    expect(translateKey(tw, 'content_menu_meaning'), '菜單');
    expect(translateKey(hk, 'content_menu_meaning'), '餐牌');
    expect(translateKey(hk, 'content_sign_takeaway_note'), contains('外賣'));
    expect(translateKey(tw, 'examPass'), '考試通過標準');
    final ko = await AppLocalizations.delegate.load(uiLocales[1]);
    expect(translateKey(ko, 'tMeaning'), '뜻');
    for (final word in [...travelCatalog.vocabulary, ...travelCatalog.signs]) {
      expect(contentMessageKeys[word.id], containsPair('meaning', isNotEmpty));
    }
    expect(
      translateKey(hk, 'invalid-key', fallback: 'Not available'),
      'Not available',
    );
    expect(translateKey(hk, 'invalid-key'), 'Content unavailable');
    expect(
      translateKey(hk, 'tCategoryCounts', args: ['4']),
      'Content unavailable',
    );
    expect(
      missingTranslationKeys,
      containsAll(['invalid-key', 'tCategoryCounts']),
    );
  });

  testWidgets('English is the first-run UI even on a Japanese device', (
    t,
  ) async {
    t.platformDispatcher.localesTestValue = [const Locale('ja', 'JP')];
    addTearDown(t.platformDispatcher.clearLocalesTestValue);
    final store = LearningStore(await SharedPreferences.getInstance());
    await t.pumpWidget(GanpanApp(store: store));
    await t.pumpAndSettle();
    expect(t.getSemantics(mainTab(2)).label, 'Home');
    expect(store.prefs.get(LocaleController.key), isNull);
  });

  testWidgets(
    'changing all six languages keeps the exact sign, step, Korean original and saved records',
    (t) async {
      final prefs = await SharedPreferences.getInstance();
      final store = LearningStore(prefs);
      await store.mark('coffee', 'known');
      final book = TravelStore(prefs);
      await book.add('안녕하세요.', 'Hello from my notes.');
      final original = {
        LearningStore.key: prefs.getString(LearningStore.key),
        TravelStore.key: prefs.getString(TravelStore.key),
        PathStore.key: prefs.getString(PathStore.key),
      };
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      await tap(t, mainTab(3));
      await tap(t, find.byKey(const ValueKey('sign-filter-cafe')));
      await tap(t, find.byKey(const ValueKey('browse-sign:takeaway')));
      await tap(t, find.byKey(const ValueKey('learn-this-sign')));
      final before = t.state(find.byType(ReferenceLesson));
      for (final locale in uiLocales) {
        final controller = LocaleScope.of(
          t.element(find.byType(ReferenceLesson)),
        )!;
        expect(await controller.select(locale), isTrue);
        await t.pumpAndSettle();
        expect(
          identical(t.state(find.byType(ReferenceLesson)), before),
          isTrue,
        );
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
        expect(find.text('포장'), findsOneWidget);

        expect(localeId(LocaleController(prefs).selected), localeId(locale));
        for (final entry in original.entries) {
          expect(prefs.getString(entry.key), entry.value);
        }
        final ctx = t.element(find.byType(ReferenceLesson));
        final word = travelCatalog.word('takeaway')!;
        expect(word.ko, '포장');
        expect(wordMeaning(ctx, word), isNotEmpty);
        expect(
          contentText(ctx, 'saved:123', 'meaning', 'Original saved text'),
          'Original saved text',
        );
      }
      // The shared service is still given Korean, regardless of Traditional Chinese UI.
      await tap(t, find.byKey(const ValueKey('lesson-step-1')));
      final listen = find
          .bySemanticsLabel(
            translate(
              await AppLocalizations.delegate.load(uiLocales.last),
              'Listen',
            ),
          )
          .first;
      await tap(t, listen);
      expect(
        calls.where((c) => c.method == 'setLanguage').last.arguments,
        'ko-KR',
      );
      expect(
        calls.where((c) => c.method == 'speak').last.arguments,
        travelCatalog
            .relatedWordsForSign('sign:takeaway')
            .where((w) => travelCatalog.contains('cafe', w.id))
            .first
            .ko,
      );
      book.dispose();
    },
  );
}
