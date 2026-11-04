import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/reference/reference_settings.dart';
import 'package:ganpan/reference/reference_tools.dart';
import 'package:ganpan/reference/reference_widgets.dart';

import 'support/travel_navigation.dart';

import 'package:ganpan/learning_store.dart';
import 'package:ganpan/path/path_store.dart';
import 'package:ganpan/path/curriculum.dart';
import 'package:ganpan/screens/review_page.dart';
import 'package:ganpan/screens/privacy_about_page.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';

Finder nav(String label) => namedMainTab(label);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <MethodCall>[];
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    calls.clear();
    PackageInfo.setMockInitialValues(
      appName: 'Ganpan',
      packageName: 'test.ganpan',
      version: '9.8.7',
      buildNumber: '42',
      buildSignature: '',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
          c,
        ) async {
          calls.add(c);
          if (c.method == 'getVoices') return [];
          return c.method == 'isLanguageAvailable' ? true : 1;
        });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugin.csdcorp.com/speech_to_text'),
          (_) async => false,
        );
  });
  Future<LearningStore> root(WidgetTester t) async {
    final s = LearningStore(await SharedPreferences.getInstance());
    await t.pumpWidget(GanpanApp(store: s));
    await t.pumpAndSettle();
    return s;
  }

  Future<void> revealMy(WidgetTester t, Finder target) async {
    await revealCurrent(t, target);
    await t.pumpAndSettle();
  }

  Future<void> section(WidgetTester t, String key) async {
    await t.tap(find.byKey(ValueKey(key)));
    await t.pumpAndSettle();
  }

  testWidgets(
    'travel hub opens the existing interpreter; draft and direction survive UI updates',
    (t) async {
      await root(t);
      expect(selectedMainTab(t), 2);
      expect(mainTabLabels(t), ['Learn', 'Words', 'Home', 'Signs', 'Settings']);
      expect(mainTabLabels(t), isNot(contains('Review')));
      await t.ensureVisible(find.byKey(const ValueKey('home-interpreter')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('home-interpreter')));
      await t.pumpAndSettle();
      expect(find.byType(ReferenceTranslator), findsOneWidget);
      await t.enterText(
        find.byKey(const ValueKey('translator-input')),
        '커피 주세요',
      );
      await tapVisible(t, find.byKey(const ValueKey('translator-swap')));
      await t.pumpAndSettle();
      await t.enterText(
        find.byKey(const ValueKey('translator-input')),
        'One coffee please',
      );
      final controller = LocaleScope.of(
        t.element(find.byType(ReferenceTranslator)),
      )!;
      await controller.select(const Locale('ja', 'JP'));
      await t.pumpAndSettle();
      expect(
        t.widget<TextField>(find.byType(TextField)).controller!.text,
        'One coffee please',
      );
      expect(find.byKey(const ValueKey('translator-input')), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(selectedMainTab(t), 2);
    },
  );
  testWidgets(
    'Home and Collection open the same Review route and return without modifying progress',
    (t) async {
      final s = await root(t);
      await s.mark('coffee', 'review');
      await t.pumpAndSettle();
      final before = Map.of(s.marks);
      await openPracticeEntry(t, 'Review');
      expect(find.byType(ReviewPage), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(selectedMainTab(t), 4);
      await openLegacyCollection(t);
      await revealCurrent(
        t,
        find.byKey(const ValueKey('collection-open-review')),
      );
      await t.tap(find.byKey(const ValueKey('collection-open-review')));
      await t.pumpAndSettle();
      expect(find.byType(ReviewPage), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await returnToMain(t);
      expect(selectedMainTab(t), 4);
      expect(s.marks, before);
      expect(PathStore(s).completed, isEmpty);
    },
  );
  testWidgets(
    'My volume and checkpoint controls persist and share the interpreter voice',
    (t) async {
      final s = await root(t);
      await s.mark('coffee', 'known');
      await t.pumpAndSettle();
      await t.tap(nav('My'));
      await t.pumpAndSettle();
      final threshold = find.widgetWithText(InkWell, 'Quiz pass score');
      await revealMy(t, threshold);
      await t.tap(threshold);
      await t.pumpAndSettle();
      await t.tap(find.text('60%').last);
      await t.pumpAndSettle();
      expect(s.settings['examPassPercent'], 60);
      final volume = find.byKey(const ValueKey('tts-volume'));
      await revealMy(t, volume);
      t.widget<Slider>(volume).onChanged!(.25);
      await t.pumpAndSettle();
      expect(s.settings['volume'], .25);
      await revealMy(t, find.text('0.75×'));
      await t.tap(find.text('0.75×'));
      await t.pumpAndSettle();
      final preview = find.widgetWithText(RButton, 'Play');
      await revealMy(t, preview);
      await t.tap(preview);
      await t.pumpAndSettle();
      expect(calls.where((c) => c.method == 'setVolume').last.arguments, .25);
      expect(
        calls.where((c) => c.method == 'setLanguage').last.arguments,
        'ko-KR',
      );
      final voice = t
          .widget<ReferenceSettings>(find.byType(ReferenceSettings))
          .voice;
      expect(voice.volume, .25);
      expect(voice.rate, .315);
      await t.tap(nav('Home'));
      await t.pumpAndSettle();
      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
      final restored = LearningStore(await SharedPreferences.getInstance());
      expect(restored.settings['volume'], .25);
      expect(restored.settings['speed'], .315);
      expect(restored.settings['examPassPercent'], 60);
      expect(restored.isLearned('coffee'), true);
    },
  );
  for (final locale in uiLocales) {
    testWidgets(
      '${localeId(locale)} My sections, offline policy, metadata and licenses at 320 and 2x',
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
        final l = await AppLocalizations.delegate.load(locale);
        await t.tap(mainTab(4));
        await t.pumpAndSettle();
        expect(
          find.text(rLabel(t.element(mainTab(4)), 'GENERAL')),
          findsWidgets,
        );
        expect(find.byKey(const ValueKey('settings-language')), findsOneWidget);
        final policy = find.widgetWithText(
          InkWell,
          rLabel(t.element(mainTab(4)), 'Privacy'),
        );
        await revealMy(t, policy);
        expect(t.takeException(), isNull);
        await t.tap(policy);
        await t.pumpAndSettle();
        expect(find.byType(PrivacyPolicyPage), findsOneWidget);
        expect(find.text(translateKey(l, 'sPrivacyCurrent')), findsOneWidget);
        await t.scrollUntilVisible(
          find.text(translateKey(l, 'privacyExternalTitle')),
          240,
          scrollable: find.byType(Scrollable).first,
          maxScrolls: 200,
        );
        expect(t.takeException(), isNull);
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
        final about = find.widgetWithText(
          InkWell,
          rLabel(t.element(mainTab(4)), 'About this app'),
        );
        await revealMy(t, about);
        await t.tap(about);
        await t.pumpAndSettle();
        expect(find.text('9.8.7 (42)'), findsOneWidget);
        expect(t.takeException(), isNull);
        final license = find.text(translate(l, 'Open-source licenses'));
        await t.scrollUntilVisible(
          license,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await Scrollable.ensureVisible(t.element(license), alignment: .5);
        await t.pumpAndSettle();
        await t.tap(license);
        await t.pumpAndSettle();
        expect(find.byType(LicensePage), findsOneWidget);
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
        await t.pumpAndSettle();
      },
    );
  }
  testWidgets('data reset cancellation preserves user data', (t) async {
    final s = await root(t);
    await s.mark('coffee', 'known');
    await t.pumpAndSettle();
    await t.tap(nav('My'));
    await t.pumpAndSettle();
    final reset = find.widgetWithText(InkWell, 'Reset learning records');
    await revealMy(t, reset);
    await t.tap(reset);
    await t.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await t.tap(find.text('Cancel'));
    await t.pumpAndSettle();
    expect(s.isLearned('coffee'), true);
    expect(PathStore(s).completed, isEmpty);
  });
  test('all new policy/settings translations have all four locales and distinct translated text', () async {
    for (final locale in uiLocales) {
      final l = await AppLocalizations.delegate.load(locale);
      for (final source in [
        'Exam pass threshold',
        'Speech volume',
        'Privacy policy',
        'App information',
        'Learning Settings',
        'Audio Settings',
        'Open-source licenses',
      ]) {
        expect(translate(l, source), isNotEmpty);
        if (locale.languageCode != 'en') {
          expect(translate(l, source), isNot(source));
        }
      }
    }
    expect(learningFields.length, 6);
    expect(curriculum.length, 28);
  });
  testWidgets(
    'My language setting updates the whole app and persists without leaving My',
    (t) async {
      final store = await root(t);
      await t.tap(nav('My'));
      await t.pumpAndSettle();
      await section(t, 'settings-language');
      final japanese = find.widgetWithText(ListTile, '日本語');
      await revealMy(t, japanese);
      await t.tap(japanese);
      await t.pumpAndSettle();
      expect(store.prefs.getString(LocaleController.key), 'ja-JP');
      expect(selectedMainTab(t), 4);
      expect(nav('ホーム'), findsOneWidget);
      await revealMy(t, find.text(rLabel(t.element(mainTab(4)), 'VOICE')));
      expect(t.takeException(), isNull);
    },
  );
}
