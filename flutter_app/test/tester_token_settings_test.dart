import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/l10n/ui_messages.dart';
import 'package:ganpan/translation/conversation_controller.dart';
import 'package:ganpan/translation/tester_translation_token_provider.dart';
import 'package:ganpan/translation/translation_configuration.dart';
import 'package:ganpan/widgets/tester_token_settings.dart';
import 'package:ganpan/widgets/translation_mode_bar.dart';

import 'conversation_test.dart' show ConversationVoice;
import 'tester_translation_auth_test.dart'
    show FakeTesterTokenStore, syntheticTesterToken;

void main() {
  Widget app(Widget child) => MaterialApp(
    supportedLocales: uiLocales,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: child),
  );

  testWidgets(
    'masked registration and deletion never prefill a stored token and fit a narrow IME viewport',
    (tester) async {
      final store = FakeTesterTokenStore();
      final provider = TesterTranslationTokenProvider(
        audience: Uri.parse('https://example.invalid/'),
        store: store,
      );
      addTearDown(provider.dispose);
      var changes = 0, opens = 0;
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        app(
          TesterTokenSettingsButton(
            provider: provider,
            beforeOpen: () async {
              opens++;
            },
            credentialsChanging: () {
              changes++;
            },
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('tester-token-settings')));
      await tester.pumpAndSettle();
      tester.view.viewInsets = const FakeViewPadding(bottom: 240);
      await tester.pumpAndSettle();
      final field = find.byKey(const ValueKey('tester-token-input'));
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.obscureText, true);
      expect(editable.enableSuggestions, false);
      expect(editable.enableIMEPersonalizedLearning, false);
      await tester.enterText(field, syntheticTesterToken);
      await tester.tap(find.byKey(const ValueKey('tester-token-register')));
      await tester.pumpAndSettle();
      expect(provider.state, TesterTokenState.registered);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        isEmpty,
      );
      expect(
        tester
            .widgetList<Text>(find.byType(Text))
            .any((w) => w.data?.contains(syntheticTesterToken) ?? false),
        false,
      );
      expect(find.text(UiMessages.testerTokenSaved), findsWidgets);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('tester-token-settings')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        isEmpty,
      );
      await tester.tap(find.byKey(const ValueKey('tester-token-delete')));
      await tester.pumpAndSettle();
      expect(store.values, isEmpty);
      expect(find.text(UiMessages.testerTokenDeleted), findsOneWidget);
      expect(changes, 2);
      expect(opens, 2);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'invalid registration and storage failures show safe errors; background clears the draft',
    (tester) async {
      final store = FakeTesterTokenStore()..failWrite = true;
      final provider = TesterTranslationTokenProvider(
        audience: Uri.parse('https://example.invalid/'),
        store: store,
      );
      addTearDown(provider.dispose);
      await tester.pumpWidget(
        app(
          TesterTokenSettingsButton(
            provider: provider,
            beforeOpen: () async {},
            credentialsChanging: () {},
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('tester-token-settings')));
      await tester.pumpAndSettle();
      final field = find.byKey(const ValueKey('tester-token-input'));
      await tester.enterText(field, 'Bearer synthetic');
      await tester.tap(find.byKey(const ValueKey('tester-token-register')));
      await tester.pumpAndSettle();
      expect(find.text(UiMessages.testerTokenInvalid), findsOneWidget);
      await tester.enterText(field, syntheticTesterToken);
      await tester.tap(find.byKey(const ValueKey('tester-token-register')));
      await tester.pumpAndSettle();
      expect(find.text(UiMessages.testerTokenStorageError), findsWidgets);
      expect(store.values, isEmpty);
      expect(
        find.textContaining('synthetic private storage error'),
        findsNothing,
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        isEmpty,
      );
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'stalled token save releases controls, clears the draft and requires deletion before another save',
    (tester) async {
      final store = FakeTesterTokenStore(), gate = Completer<void>();
      store.nextWriteGate = gate;
      final provider = TesterTranslationTokenProvider(
        audience: Uri.parse('https://example.invalid/'),
        store: store,
      );
      addTearDown(provider.dispose);
      await tester.pumpWidget(
        app(
          TesterTokenSettingsButton(
            provider: provider,
            beforeOpen: () async {},
            credentialsChanging: () {},
          ),
        ),
      );
      await tester.tap(find.byKey(const ValueKey('tester-token-settings')));
      await tester.pumpAndSettle();
      final field = find.byKey(const ValueKey('tester-token-input'));
      final save = find.byKey(const ValueKey('tester-token-register'));
      final remove = find.byKey(const ValueKey('tester-token-delete'));
      await tester.enterText(field, syntheticTesterToken);
      await tester.tap(save);
      await tester.pump();
      expect(tester.widget<FilledButton>(save).onPressed, isNull);
      await tester.pump(const Duration(seconds: 9));
      await tester.pump();
      expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
      expect(tester.widget<TextButton>(remove).onPressed, isNotNull);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        isEmpty,
      );
      expect(find.text(UiMessages.testerTokenStorageError), findsWidgets);
      await tester.enterText(field, 'synthetic.replacement.token');
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(store.writes, 1);
      await tester.tap(remove);
      await tester.pumpAndSettle();
      expect(store.deletes, 0);
      gate.complete();
      await tester.pumpAndSettle();
      expect(provider.state, TesterTokenState.storageError);
      await tester.tap(remove);
      await tester.pumpAndSettle();
      expect(store.values, isEmpty);
      expect(find.text(UiMessages.testerTokenDeleted), findsOneWidget);
      await tester.enterText(field, 'synthetic.replacement.token');
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(provider.state, TesterTokenState.registered);
      expect(store.writes, 2);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'development auth entry uses the existing mode bar without sending a translation',
    (tester) async {
      const channel = MethodChannel(
        'plugins.it_nomads.com/flutter_secure_storage',
      );
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'containsKey');
        return false;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final voice = ConversationVoice(),
          controller = ConversationController(voice: voice);
      addTearDown(voice.dispose);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        app(TranslationModeBar(conversation: controller)),
      );
      expect(
        find.byKey(const ValueKey('translation-server-mode')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('translation-device-mode')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const ValueKey('tester-token-settings')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('tester-token-input')), findsOneWidget);
      expect(controller.messages, isEmpty);
      expect(find.text(UiMessages.testerTokenAbsent), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
    skip: !TranslationConfiguration.serverEnabled,
  );
}
