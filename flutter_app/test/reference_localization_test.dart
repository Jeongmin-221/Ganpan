import 'support/travel_navigation.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/l10n/message_catalog.dart';
import 'package:ganpan/reference/reference_catalog.dart';
import 'package:ganpan/reference/reference_strings.dart';
import 'package:ganpan/reference/reference_tools.dart';
import 'package:ganpan/reference/reference_widgets.dart';
import 'package:ganpan/translation/translation_service.dart';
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
  }) async => throw StateError('These copy tests must not translate anything');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final launches = <MethodCall>[];
  var launchSucceeds = true;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    launches.clear();
    launchSucceeds = true;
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
    // No platform dialer (and therefore no actual phone call) can run in tests.
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (call) async {
        launches.add(call);
        return launchSucceeds;
      },
    );
  });

  Future<AppLocalizations> mount(
    WidgetTester t,
    Locale locale,
    Widget page,
  ) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        locale: locale,
        supportedLocales: uiLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: page,
      ),
    );
    await t.pumpAndSettle();
    return AppLocalizations.of(t.element(find.byType(page.runtimeType)));
  }

  Future<void> tap(WidgetTester t, Finder finder) async {
    await Scrollable.ensureVisible(t.element(finder), alignment: .5);
    await t.pumpAndSettle();
    await t.tap(finder);
    await t.pumpAndSettle();
  }

  test('D01/D02 explicit keys cover six locales and preserve literal arguments', () async {
    missingTranslationKeys.clear();
    final keys = {
      // Keep this inventory scoped to D01/D02 as learning controls are added.
      ...referenceMessageKeys.values.where((key) => !key.startsWith('rLesson')),
      'rEmergencyPhoneTitle',
      'rEmergencyPhoneBody',
      'rEmergencyDialerUnavailable',
      'rEmergencyContact',
      'rSignsEmptyCategory',
      'rLearnCategory',
      'rLearnWithCategory',
    };
    expect(keys.length, 30);
    for (final entry in referenceMessageKeys.entries) {
      expect(englishMessagesByKey[entry.value], entry.key);
    }
    for (final locale in uiLocales) {
      final l = await AppLocalizations.delegate.load(locale);
      for (final key in keys) {
        final value = translateKey(l, key, args: ['119', 'SERVICE']);
        expect(value, isNotEmpty, reason: '${localeId(locale)} $key');
        expect(value, isNot(contains('{p')), reason: key);
        if (locale.languageCode != 'en' && key != 'rEmergencyContact') {
          final english = translateKey(
            await AppLocalizations.delegate.load(uiLocales.first),
            key,
            args: ['119', 'SERVICE'],
          );
          expect(
            value,
            isNot(english),
            reason: '${localeId(locale)} $key must not fall back',
          );
        }
      }
      final service = translateKey(l, 'rEmergencyFireAmbulance');
      for (final number in ['112', '119']) {
        final body = translateKey(
          l,
          'rEmergencyPhoneBody',
          args: [number, service],
        );
        expect(number.allMatches(body).length, 1);
        expect(service.allMatches(body).length, 1);
      }
      // Caller values are inserted once, not passed through count/date regexes.
      const literal = 'Saved phrases · Photo cards {p0}';
      expect(
        translateKey(l, 'rLearnCategory', args: [literal]),
        contains(literal),
      );
    }
    for (final key in keys) {
      expect(messagesByKey.containsKey(key), isTrue);
      // New templates may not change the preserved legacy pattern resolver.
      if (englishMessagesByKey[key]!.contains('{p') &&
          key != 'rEmergencyDialerUnavailable') {
        expect(messages.containsKey(englishMessagesByKey[key]), isFalse);
      }
    }
    expect(missingTranslationKeys, isEmpty);
  });

  testWidgets(
    'D01 localized 112/119 confirmations cancel safely in six locales',
    (t) async {
      final voice = VoiceService();
      addTearDown(voice.dispose);
      for (final locale in uiLocales) {
        final l = await mount(t, locale, ReferenceEmergency(voice: voice));
        expect(find.text('도와주세요!'), findsWidgets);
        expect(find.text('Dowajuseyo!'), findsOneWidget);
        expect(find.text(translateKey(l, 'rEmergencyHelpMe')), findsWidgets);
        for (final entry in [
          ('112', 'rEmergencyPolice'),
          ('119', 'rEmergencyFireAmbulance'),
        ]) {
          final service = translateKey(l, entry.$2);
          final label = translateKey(
            l,
            'rEmergencyContact',
            args: [entry.$1, service],
          );
          await tap(t, find.bySemanticsLabel(label));
          expect(
            find.text(
              translateKey(l, 'rEmergencyPhoneTitle', args: [entry.$1]),
            ),
            findsOneWidget,
          );
          expect(
            find.text(
              translateKey(l, 'rEmergencyPhoneBody', args: [entry.$1, service]),
            ),
            findsOneWidget,
          );
          await tap(t, find.text(translate(l, 'Cancel')));
          expect(find.byType(ReferenceEmergency), findsOneWidget);
          expect(launches, isEmpty);
        }
      }
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'D01 confirm only opens a mocked tel URI and failure stays localized',
    (t) async {
      final voice = VoiceService();
      addTearDown(voice.dispose);
      final l = await mount(t, uiLocales[1], ReferenceEmergency(voice: voice));
      final context = t.element(find.byType(ReferenceEmergency));
      final phoneLabel = rLabel(context, 'Open phone app');
      final service = translateKey(l, 'rEmergencyFireAmbulance');
      final contact = translateKey(
        l,
        'rEmergencyContact',
        args: ['119', service],
      );
      await tap(t, find.bySemanticsLabel(contact));
      await tap(t, find.text(phoneLabel));
      expect(launches.single.method, 'launch');
      expect((launches.single.arguments as Map)['url'], 'tel:119');
      expect(
        find.text(translateKey(l, 'rEmergencyPhoneTitle', args: ['119'])),
        findsNothing,
      );
      launches.clear();
      launchSucceeds = false;
      await tap(t, find.bySemanticsLabel(contact));
      await tap(t, find.text(phoneLabel));
      expect(launches.length, 1);
      expect(
        find.text(
          translateKey(l, 'rEmergencyDialerUnavailable', args: ['119']),
        ),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'D02 practice copy widgets bypass count and saved-date patterns in six locales',
    (t) async {
      const expected = [
        ['Photo cards', 'Saved phrases', 'Quiz', 'Speaking practice'],
        ['사진 카드', '저장한 표현', '퀴즈', '말하기 연습'],
        ['图片卡片', '已保存的短语', '小测验', '口语练习'],
        ['写真カード', '保存したフレーズ', 'クイズ', '話す練習'],
        ['圖片卡片', '已儲存的短語', '小測驗', '口說練習'],
        ['圖片卡', '已儲存的語句', '小測驗', '口語練習'],
      ];
      for (var i = 0; i < uiLocales.length; i++) {
        // Isolate copy from the existing RSurface/ListTile ink diagnostic,
        // which is a separate design issue and outside D01/D02.
        await mount(
          t,
          uiLocales[i],
          const Scaffold(
            body: Column(
              children: [
                Rt('Photo cards'),
                Rt('Saved phrases'),
                Rt('Quiz'),
                Rt('Speaking practice'),
              ],
            ),
          ),
        );
        for (final text in expected[i]) {
          expect(find.text(text), findsOneWidget);
        }
      }
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'D02 Korean category templates, sign details and translator hints are wired',
    (t) async {
      final store = LearningStore(await SharedPreferences.getInstance());
      final voice = VoiceService();
      addTearDown(store.dispose);
      addTearDown(voice.dispose);
      String? learned;
      await mount(
        t,
        uiLocales[1],
        Scaffold(
          body: ReferenceSigns(
            store: store,
            voice: voice,
            onLearn: (category, {resume, signId}) => learned = category.id,
          ),
        ),
      );
      await revealCurrent(t, find.byKey(const ValueKey('sign-filter-stay')));
      await tap(t, find.byKey(const ValueKey('sign-filter-stay')));
      expect(find.text('간판 10개'), findsOneWidget);
      expect(find.byKey(const ValueKey('browse-sign:hotel')), findsOneWidget);
      await mount(
        t,
        uiLocales[1],
        ReferenceSignDetail(
          word: travelCatalog.signs.firstWhere((w) => w.id == 'sign:open'),
          store: store,
          voice: voice,
          onLearn: () => learned = 'shopping',
        ),
      );
      expect(find.text('간판'), findsWidgets);
      await t.scrollUntilVisible(find.text('영업 종료').last, 250);
      expect(find.text('Closed'), findsNothing);
      await tap(t, find.text('쇼핑 주제로 학습하기'));
      expect(learned, 'shopping');
      await mount(
        t,
        uiLocales[1],
        ReferenceTranslator(store: store, voice: voice, engine: _Engine()),
      );
      expect(find.text('오프라인 번역 준비 완료'), findsOneWidget);
      expect(
        t
            .widget<TextField>(find.byKey(const ValueKey('translator-input')))
            .decoration!
            .hintText,
        '영어로 입력하세요',
      );
      final swap = find.byWidgetPredicate(
        (w) => w is RButton && w.label == 'Swap languages',
      );
      await tap(t, swap);
      expect(
        t
            .widget<TextField>(find.byKey(const ValueKey('translator-input')))
            .decoration!
            .hintText,
        '한국어로 입력하세요',
      );
      expect(t.takeException(), isNull);
    },
  );
}
