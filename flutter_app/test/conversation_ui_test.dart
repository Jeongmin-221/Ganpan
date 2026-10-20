import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as drawing;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/l10n/ui_messages.dart';
import 'package:ganpan/screens/interpreter_page.dart';
import 'package:ganpan/theme/app_theme.dart';
import 'package:ganpan/travel/travel_store.dart';
import 'package:ganpan/learning_store.dart';

import 'conversation_test.dart' show ConversationVoice;
import 'translation_test.dart' show FakeEngine;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const capture = bool.fromEnvironment('CAPTURE_INTERPRETER');
  late ConversationVoice voice;
  late FakeEngine engine;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    voice = ConversationVoice();
    engine = FakeEngine();
  });
  tearDown(() => voice.dispose());
  Future<void> mount(
    WidgetTester t, {
    Locale locale = const Locale('en'),
    bool active = true,
    bool embedded = false,
  }) async {
    final baseTheme = ganpanTheme();
    const fallback = ['CaptureKR', 'CaptureCN', 'CaptureJP'];
    final family = locale.languageCode == 'zh'
        ? 'CaptureCN'
        : locale.languageCode == 'ja'
        ? 'CaptureJP'
        : 'CaptureKR';
    if (capture) {
      await t.runAsync(() async {
        for (final entry in {
          'CaptureKR': '${Platform.environment['WINDIR']}/Fonts/malgun.ttf',
          'CaptureCN': '${Platform.environment['WINDIR']}/Fonts/msyh.ttc',
          'CaptureJP':
              '${Platform.environment['WINDIR']}/Fonts/NotoSansJP-Bold.ttf',
          'MaterialIcons': 'build/web/assets/fonts/MaterialIcons-Regular.otf',
        }.entries) {
          final loader = FontLoader(entry.key);
          loader.addFont(
            Future.value(
              ByteData.sublistView(await File(entry.value).readAsBytes()),
            ),
          );
          await loader.load();
        }
      });
    }
    final fontStyle = TextStyle(
      fontFamily: family,
      fontFamilyFallback: fallback,
      fontSize: 14,
      fontWeight: FontWeight.w600,
    );
    final capturedTheme = baseTheme.copyWith(
      textTheme: baseTheme.textTheme.apply(
        fontFamily: family,
        fontFamilyFallback: fallback,
      ),
      primaryTextTheme: baseTheme.primaryTextTheme.apply(
        fontFamily: family,
        fontFamilyFallback: fallback,
      ),
      appBarTheme: baseTheme.appBarTheme.copyWith(
        titleTextStyle: baseTheme.appBarTheme.titleTextStyle?.copyWith(
          fontFamily: family,
          fontFamilyFallback: fallback,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: baseTheme.filledButtonTheme.style?.copyWith(
          textStyle: WidgetStatePropertyAll(fontStyle),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: baseTheme.textButtonTheme.style?.copyWith(
          textStyle: WidgetStatePropertyAll(fontStyle),
        ),
      ),
    );
    await t.pumpWidget(
      RepaintBoundary(
        key: const ValueKey('conversation-capture'),
        child: MaterialApp(
          theme: capture ? capturedTheme : baseTheme,
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: uiLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: InterpreterPage(
            voice: voice,
            engine: engine,
            active: active,
            embedded: embedded,
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> type(WidgetTester t, String text) async {
    await t.tap(find.byTooltip('Keyboard input'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), text);
    await t.ensureVisible(find.text('Translate with Google'));
    await t.tap(find.text('Translate with Google'));
    await t.pumpAndSettle();
  }

  testWidgets(
    'auto-play preference persists and reloads without touching learning records',
    (t) async {
      final prefs = await SharedPreferences.getInstance();
      final store = LearningStore(prefs);
      await store.mark('coffee', 'known');
      final before = prefs.getString(LearningStore.key);
      await mount(t);
      await t.tap(find.byType(Switch));
      await t.pumpAndSettle();
      expect(prefs.getBool('ganpan.interpreter.autoTts.v1'), false);
      await type(t, '안녕');
      expect(voice.readings, isEmpty);
      await t.pumpWidget(const SizedBox());
      await mount(t);
      expect(t.widget<Switch>(find.byType(Switch)).value, false);
      expect(prefs.getString(LearningStore.key), before);
      store.dispose();
    },
  );
  testWidgets(
    'clear confirmation only removes conversation; saved phrases remain and cancel keeps messages',
    (t) async {
      await mount(t);
      await type(t, '안녕하세요');
      await t.ensureVisible(find.text('Save expression'));
      await t.tap(find.text('Save expression'));
      await t.pumpAndSettle();
      final book = TravelStore(await SharedPreferences.getInstance());
      expect(book.saved.single.ko, '안녕하세요');
      await t.tap(find.byTooltip('Clear conversation'));
      await t.pumpAndSettle();
      await t.tap(find.text('Cancel'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('message-1')), findsOneWidget);
      await t.tap(find.byTooltip('Clear conversation'));
      await t.pumpAndSettle();
      await t.tap(find.text('Clear conversation'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('message-1')), findsNothing);
      expect(find.text('Ready for a conversation'), findsOneWidget);
      expect(
        TravelStore(await SharedPreferences.getInstance()).saved.single.en,
        'Hello',
      );
      book.dispose();
    },
  );
  testWidgets('failure bubble retains original and retries in place', (
    t,
  ) async {
    engine.fail = true;
    await mount(t);
    await type(t, '원문 유지');
    expect(find.text('원문 유지', findRichText: true), findsOneWidget);
    expect(find.text('Retry translation'), findsOneWidget);
    expect(voice.readings, isEmpty);
    engine.fail = false;
    await t.tap(find.text('Retry translation'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('message-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('message-2')), findsNothing);
    expect(find.text('Hello', findRichText: true), findsOneWidget);
  });
  testWidgets(
    'listening recognizes on explicit stop and TTS is always stoppable',
    (t) async {
      await mount(t);
      await t.tap(find.byKey(const ValueKey('mic-ko')));
      await t.pumpAndSettle();
      expect(find.text('Listening…'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('mic-ko')));
      await t.pumpAndSettle();
      expect(find.text('Recognizing…'), findsOneWidget);
      voice.complete('안녕');
      await t.pumpAndSettle();
      expect(find.text('Speaking…'), findsOneWidget);
      await t.tap(find.byTooltip('Stop audio and microphone'));
      await t.pumpAndSettle();
      expect(voice.speaking, false);
      expect(find.text('Speaking…'), findsNothing);
    },
  );
  testWidgets(
    'many conversations scroll to latest while input buttons remain reachable',
    (t) async {
      t.view.physicalSize = const Size(390, 740);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await mount(t);
      for (var i = 0; i < 8; i++) {
        await t.tap(find.byKey(ValueKey(i.isEven ? 'mic-ko' : 'mic-en')));
        await t.pumpAndSettle();
        voice.complete(i.isEven ? '안녕 $i' : 'Hello $i');
        await t.pumpAndSettle();
      }
      expect(
        find.byKey(const ValueKey('message-8')).hitTestable(),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('mic-ko')).hitTestable(),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('mic-en')).hitTestable(),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);
    },
  );
  testWidgets(
    'hiding embedded Interpreter stops audio and pending result cannot auto-play',
    (t) async {
      engine.pending = Completer<String>();
      await mount(t, embedded: true);
      await t.tap(find.byKey(const ValueKey('mic-en')));
      await t.pumpAndSettle();
      voice.complete('Hello');
      await t.pump();
      await t.pumpWidget(
        MaterialApp(
          theme: ganpanTheme(),
          home: InterpreterPage(
            voice: voice,
            engine: engine,
            active: false,
            embedded: true,
          ),
        ),
      );
      await t.pump();
      engine.pending!.complete('안녕');
      await t.pumpAndSettle();
      expect(voice.readings, isEmpty);
      expect(voice.listening, false);
    },
  );
  for (final locale in uiLocales) {
    testWidgets(
      '${locale.languageCode}: unsupported controls, keyboard and 320px 2x with IME fit',
      (t) async {
        engine.supported = false;
        t.view.physicalSize = const Size(320, 568);
        t.view.devicePixelRatio = 1;
        t.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await mount(t, locale: locale);
        final context = t.element(find.byType(InterpreterPage));
        final title = ui(context, UiMessages.cUnavailable);
        expect(find.text(title), findsOneWidget);
        for (final key in ['mic-ko', 'mic-en']) {
          expect(
            t.widget<FilledButton>(find.byKey(ValueKey(key))).onPressed,
            isNull,
          );
        }
        expect(t.takeException(), isNull);
        await t.tap(find.byTooltip(ui(context, UiMessages.cKeyboard)));
        await t.pumpAndSettle();
        t.view.viewInsets = const FakeViewPadding(bottom: 260);
        await t.pumpAndSettle();
        await t.ensureVisible(find.byType(TextField));
        await t.pumpAndSettle();
        await t.enterText(find.byType(TextField), '한국어 test 日本語 中文');
        expect(t.takeException(), isNull);
        expect(engine.requests, isEmpty);
        final send = find.widgetWithText(
          FilledButton,
          ui(context, UiMessages.m335),
        );
        expect(t.widget<FilledButton>(send).onPressed, isNull);
        t.view.resetViewInsets();
        await t.pumpAndSettle();
        await t.pumpWidget(const SizedBox());
      },
    );
    testWidgets(
      '${locale.languageCode}: raw conversation text is preserved and engine stays ko/en',
      (t) async {
        if (capture) {
          t.view.physicalSize = const Size(390, 844);
          t.view.devicePixelRatio = 1;
          addTearDown(t.view.resetPhysicalSize);
          addTearDown(t.view.resetDevicePixelRatio);
        }
        await mount(t, locale: locale);
        await t.tap(find.byKey(const ValueKey('mic-en')));
        await t.pumpAndSettle();
        voice.complete('Hello');
        await t.pumpAndSettle();
        expect(engine.requests, ['en:Hello']);
        expect(voice.readings, ['ko:안녕하세요']);
        expect(find.text('Hello', findRichText: true), findsOneWidget);
        expect(find.text('안녕하세요', findRichText: true), findsOneWidget);
        expect(
          jsonEncode(engine.requests),
          isNot(contains(locale.languageCode == 'zh' ? 'zh:' : 'ja:')),
        );
        if (capture) {
          await t.tap(find.byKey(const ValueKey('mic-ko')));
          await t.pumpAndSettle();
          voice.complete('안녕하세요');
          await t.pumpAndSettle();
          await t.tap(
            find.byTooltip(
              ui(t.element(find.byType(InterpreterPage)), UiMessages.cStop),
            ),
          );
          await t.pumpAndSettle();
          final boundary = t.renderObject<RenderRepaintBoundary>(
            find.byKey(const ValueKey('conversation-capture')),
          );
          await t.runAsync(() async {
            final image = await boundary.toImage(pixelRatio: 2);
            final bytes = await image.toByteData(
              format: drawing.ImageByteFormat.png,
            );
            final directory = Directory('../docs/screenshots/conversation');
            await directory.create(recursive: true);
            await File(
              '${directory.path}/widget-${locale.languageCode}-mock.png',
            ).writeAsBytes(bytes!.buffer.asUint8List());
            image.dispose();
          });
        }
      },
    );
  }
}
