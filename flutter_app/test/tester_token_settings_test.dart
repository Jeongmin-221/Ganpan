import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/l10n/ui_messages.dart';
import 'package:ganpan/translation/conversation_controller.dart';
import 'package:ganpan/translation/pairing_client.dart';
import 'package:ganpan/translation/tester_translation_token_provider.dart';
import 'package:ganpan/translation/translation_configuration.dart';
import 'package:ganpan/widgets/tester_token_settings.dart';
import 'package:ganpan/widgets/translation_mode_bar.dart';

import 'conversation_test.dart' show ConversationVoice;
import 'pairing_test.dart'
    show
        FakePairingClient,
        pairingNow,
        pairingExpiryTime,
        fakePairingCode,
        fakePairingToken;
import 'tester_translation_auth_test.dart' show FakeTesterTokenStore;

void main() {
  Widget app(Widget child) => MaterialApp(
    supportedLocales: uiLocales,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: Scaffold(body: child),
  );
  TesterTranslationTokenProvider provider(FakeTesterTokenStore store) {
    final auth = TesterTranslationTokenProvider(
      audience: Uri.parse('https://example.invalid/'),
      store: store,
      now: () => pairingNow,
    );
    addTearDown(auth.dispose);
    return auth;
  }

  Widget button(
    TesterTranslationTokenProvider auth,
    FakePairingClient client,
  ) => TesterTokenSettingsButton(
    provider: auth,
    beforeOpen: () async {},
    credentialsChanging: () {},
    pairingClientFactory: () => client,
  );
  final entry = find.byKey(const ValueKey('tester-token-settings'));
  final field = find.byKey(const ValueKey('pairing-code-input'));
  final connect = find.byKey(const ValueKey('pairing-connect'));
  final disconnect = find.byKey(const ValueKey('pairing-disconnect'));
  final forget = find.byKey(const ValueKey('pairing-forget-local'));

  testWidgets(
    'eight digits including pasted leading zero; no typing request, duplicate guard, expiry and no token display',
    (tester) async {
      final store = FakeTesterTokenStore(),
          client = FakePairingClient(),
          gate = Completer<PairingGrant>();
      client.exchangeGate = gate;
      final auth = provider(store);
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(app(button(auth, client)));
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(connect).onPressed, isNull);
      await tester.ensureVisible(field);
      await tester.enterText(field, '0123456');
      await tester.pump();
      expect(tester.widget<FilledButton>(connect).onPressed, isNull);
      await tester.enterText(field, 'a0123b456789');
      await tester.pump();
      final editable = tester.widget<EditableText>(find.byType(EditableText));
      expect(editable.controller.text, fakePairingCode);
      expect(editable.enableSuggestions, false);
      expect(editable.enableIMEPersonalizedLearning, false);
      expect(editable.enableInteractiveSelection, true);
      expect(client.exchanges, 0);
      await tester.ensureVisible(connect);
      await tester.tap(connect);
      await tester.pump();
      expect(client.exchanges, 1);
      expect(tester.widget<FilledButton>(connect).onPressed, isNull);
      gate.complete(PairingGrant(fakePairingToken, pairingExpiryTime));
      await tester.pumpAndSettle();
      expect(find.text(UiMessages.pairConnected), findsOneWidget);
      expect(find.byKey(const ValueKey('pairing-expiry')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const ValueKey('pairing-expiry'))).data,
        contains('2030'),
      );
      expect(find.byType(EditableText), findsNothing);
      expect(
        tester
            .widgetList<Text>(find.byType(Text))
            .any((w) => w.data?.contains(fakePairingToken) ?? false),
        false,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'failed code shows safe recovery, clears code and clears background draft',
    (tester) async {
      final auth = provider(FakeTesterTokenStore()),
          client = FakePairingClient();
      client.exchangeError = const PairingFailure(
        PairingFailureCode.invalidCode,
      );
      await tester.pumpWidget(app(button(auth, client)));
      await tester.tap(entry);
      await tester.pumpAndSettle();
      await tester.enterText(field, fakePairingCode);
      await tester.pump();
      await tester.tap(connect);
      await tester.pumpAndSettle();
      expect(find.text(UiMessages.pairInvalidCode), findsOneWidget);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        isEmpty,
      );
      expect(tester.widget<FilledButton>(connect).onPressed, isNull);
      await tester.enterText(field, '0123');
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
      await tester.pumpAndSettle();
      expect(client.exchanges, 1);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'failed revocation shows local stop and retry instead of success',
    (tester) async {
      final auth = provider(FakeTesterTokenStore()),
          client = FakePairingClient();
      await auth.registerPairing(
        fakePairingToken,
        pairingExpiryTime,
        commitAllowed: () => true,
      );
      client.revokeError = const PairingFailure(PairingFailureCode.connection);
      await tester.pumpWidget(app(button(auth, client)));
      await tester.tap(entry);
      await tester.pumpAndSettle();
      await tester.tap(disconnect);
      await tester.pumpAndSettle();
      expect(find.text(UiMessages.pairLocallyStopped), findsOneWidget);
      expect(find.text(UiMessages.pairLocalWarning), findsOneWidget);
      expect(find.text(UiMessages.pairDisconnected), findsNothing);
      expect(find.text(UiMessages.pairRetryDisconnect), findsOneWidget);
      expect(field, findsNothing);
      client.revokeError = null;
      await tester.tap(disconnect);
      await tester.pumpAndSettle();
      expect(find.text(UiMessages.pairDisconnected), findsOneWidget);
      expect(field, findsOneWidget);
      expect(auth.pairing.hasCredential, false);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'native save timeout releases the dialog and preserves quarantine until verified local cleanup',
    (tester) async {
      final store = FakeTesterTokenStore(),
          gate = Completer<void>(),
          client = FakePairingClient();
      store.nextWriteGate = gate;
      final auth = provider(store);
      await tester.pumpWidget(app(button(auth, client)));
      await tester.tap(entry);
      await tester.pumpAndSettle();
      await tester.enterText(field, fakePairingCode);
      await tester.pump();
      await tester.tap(connect);
      await tester.pump();
      await tester.pump(const Duration(seconds: 9));
      await tester.pumpAndSettle();
      expect(auth.state, TesterTokenState.storageError);
      expect(find.text(UiMessages.pairStorageError), findsWidgets);
      expect(find.byKey(const ValueKey('pairing-progress')), findsNothing);
      expect(tester.widget<TextButton>(forget).onPressed, isNotNull);
      await tester.tap(forget);
      await tester.pumpAndSettle();
      expect(store.deletes, 0);
      gate.complete();
      await tester.pumpAndSettle();
      expect(auth.state, TesterTokenState.storageError);
      await tester.tap(forget);
      await tester.pumpAndSettle();
      expect(store.values, isEmpty);
      expect(find.text(UiMessages.pairLocalCleared), findsOneWidget);
      expect(field, findsOneWidget);
      expect(client.exchanges, 1);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('closing during exchange cannot activate a late grant', (
    tester,
  ) async {
    final store = FakeTesterTokenStore(),
        client = FakePairingClient(),
        gate = Completer<PairingGrant>();
    client.exchangeGate = gate;
    await tester.pumpWidget(app(button(provider(store), client)));
    await tester.tap(entry);
    await tester.pumpAndSettle();
    await tester.enterText(field, fakePairingCode);
    await tester.pump();
    await tester.tap(connect);
    await tester.pump();
    expect(client.exchanges, 1);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    gate.complete(PairingGrant(fakePairingToken, pairingExpiryTime));
    await tester.pumpAndSettle();
    expect(store.writes, 0);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'development mode bar exposes pairing only on Android debug with valid HTTPS configuration',
    (tester) async {
      const channel = MethodChannel(
        'plugins.it_nomads.com/flutter_secure_storage',
      );
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'read');
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final voice = ConversationVoice(),
          conversation = ConversationController(voice: ConversationVoice());
      addTearDown(voice.dispose);
      addTearDown(conversation.voice.dispose);
      addTearDown(conversation.dispose);
      await tester.pumpWidget(
        app(TranslationModeBar(conversation: conversation)),
      );
      expect(entry, findsOneWidget);
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(field, findsOneWidget);
      expect(conversation.messages, isEmpty);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await tester.pumpWidget(
        app(TranslationModeBar(conversation: conversation)),
      );
      await tester.pump();
      expect(entry, findsNothing);
      debugDefaultTargetPlatformOverride = null;
      await tester.pumpWidget(const SizedBox());
    },
    skip: !TranslationConfiguration.serverEnabled,
  );
}
