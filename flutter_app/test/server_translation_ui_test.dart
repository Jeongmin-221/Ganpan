import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/l10n/ui_messages.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/reference/reference_tools.dart';
import 'package:ganpan/screens/interpreter_page.dart';
import 'package:ganpan/translation/server_translation_service.dart';
import 'package:ganpan/translation/translation_configuration.dart';
import 'package:ganpan/translation/translation_service.dart';
import 'package:ganpan/travel/travel_store.dart';
import 'package:ganpan/widgets/translation_credit.dart';
import 'package:ganpan/widgets/translation_mode_bar.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'conversation_test.dart' show ConversationVoice;
import 'server_translation_test.dart'
    show HoldingTranslationClient, TestTokenProvider, response, payload;

void main() {
  setUp(
    () => SharedPreferences.setMockInitialValues({
      'ganpan.interpreter.autoTts.v1': false,
    }),
  );
  Widget app(Widget child, [Locale locale = const Locale('en')]) => MaterialApp(
    locale: locale,
    supportedLocales: uiLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: child,
  );

  Future<void> submit(WidgetTester tester, String text) async {
    await tester.enterText(
      find.byKey(const ValueKey('translator-input')),
      text,
    );
    await tester.tap(find.byKey(const ValueKey('translator-send')));
    await tester.pump();
  }

  testWidgets(
    'current translator shows send-wait, in-progress and raw unreviewed server output',
    (tester) async {
      final prefs = await SharedPreferences.getInstance(),
          voice = ConversationVoice();
      final store = LearningStore(prefs), client = HoldingTranslationClient();
      final token = TestTokenProvider(pending: Completer<String?>());
      final engine = TraversationServerTranslationService(
        baseUrl: 'https://example.invalid',
        client: client,
        tokenProvider: token,
      );
      addTearDown(store.dispose);
      addTearDown(voice.dispose);
      addTearDown(engine.dispose);
      await tester.pumpWidget(
        app(ReferenceTranslator(store: store, voice: voice, engine: engine)),
      );
      await tester.pumpAndSettle();
      await submit(tester, 'Could I get this to go please?');
      final dynamic translator = tester.state(find.byType(ReferenceTranslator));
      expect(translator.conversation.status, UiMessages.serverWaiting);
      // Server controls can move the status below the initial list viewport.
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pump();
      expect(find.text(UiMessages.serverWaiting), findsOneWidget);
      token.pending!.complete(null);
      await tester.pump();
      await tester.pump();
      expect(find.text(UiMessages.serverTranslating), findsOneWidget);
      client.complete(0, '포장해서 가져가도 될까요?');
      await tester.pumpAndSettle();
      expect(find.text('포장해서 가져가도 될까요?'), findsOneWidget);
      expect(find.text(UiMessages.serverUnverified), findsOneWidget);
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(find.text(UiMessages.serverComplete), findsOneWidget);
      expect(find.byType(TranslationCredit), findsNothing);
      expect(TravelStore(prefs).saved, isEmpty);
      expect(voice.readings, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'busy failure keeps original and restores draft without a native fallback',
    (tester) async {
      final prefs = await SharedPreferences.getInstance(),
          voice = ConversationVoice();
      final store = LearningStore(prefs);
      var requests = 0;
      final engine = TraversationServerTranslationService(
        baseUrl: 'https://example.invalid',
        client: MockClient((_) async {
          requests++;
          return http.Response('untrusted error body', 429);
        }),
      );
      addTearDown(store.dispose);
      addTearDown(voice.dispose);
      addTearDown(engine.dispose);
      await tester.pumpWidget(
        app(ReferenceTranslator(store: store, voice: voice, engine: engine)),
      );
      await tester.pumpAndSettle();
      await submit(tester, 'Keep my original sentence');
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      final dynamic state = tester.state(find.byType(ReferenceTranslator));
      expect(state.conversation.status, UiMessages.serverBusy);
      expect(
        find.text(UiMessages.serverBusy),
        findsWidgets,
        reason: tester
            .widgetList<Text>(find.byType(Text))
            .map((w) => w.data)
            .join('\n'),
      );
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('translator-input')))
            .controller!
            .text,
        'Keep my original sentence',
      );
      expect(find.text('Keep my original sentence'), findsWidgets);
      expect(find.text('untrusted error body'), findsNothing);
      expect(find.byType(ServerTranslationReviewLabel), findsNothing);
      expect(requests, 1);
      expect(voice.readings, isEmpty);
      expect(TravelStore(prefs).saved, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'existing interpreter uses server metadata without claiming Google attribution',
    (tester) async {
      final voice = ConversationVoice();
      final engine = TraversationServerTranslationService(
        baseUrl: 'https://example.invalid',
        client: MockClient(
          (_) async => response({...payload('Hello'), 'verified': true}),
        ),
      );
      addTearDown(voice.dispose);
      addTearDown(engine.dispose);
      await tester.pumpWidget(
        app(InterpreterPage(voice: voice, engine: engine)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Keyboard input'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('interpreter-draft')),
        '안녕',
      );
      await tester.ensureVisible(
        find.widgetWithText(FilledButton, UiMessages.serverOnline),
      );
      await tester.tap(
        find.widgetWithText(FilledButton, UiMessages.serverOnline),
      );
      await tester.pumpAndSettle();
      expect(find.text('Hello'), findsOneWidget);
      expect(find.text(UiMessages.serverVerified), findsOneWidget);
      expect(find.byType(TranslationCredit), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('server review copy exists in every preserved UI locale', (
    tester,
  ) async {
    const result = TranslationResult(
      'input',
      'output',
      false,
      origin: TranslationOrigin.server,
      verified: false,
    );
    for (final locale in uiLocales) {
      await tester.pumpWidget(
        app(
          const Scaffold(body: ServerTranslationReviewLabel(result: result)),
          locale,
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(ServerTranslationReviewLabel));
      expect(
        find.text(ui(context, UiMessages.serverUnverified)),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
    'missing server configuration keeps the typed draft and sends nothing',
    (tester) async {
      final prefs = await SharedPreferences.getInstance(),
          voice = ConversationVoice();
      final store = LearningStore(prefs);
      final engine = TraversationServerTranslationService(
        baseUrl: '',
        client: MockClient((_) async {
          fail('Unconfigured server must not receive a request');
        }),
      );
      addTearDown(store.dispose);
      addTearDown(voice.dispose);
      addTearDown(engine.dispose);
      await tester.pumpWidget(
        app(ReferenceTranslator(store: store, voice: voice, engine: engine)),
      );
      await tester.pumpAndSettle();
      await submit(tester, 'keep draft');
      await tester.pumpAndSettle();
      expect(find.text(UiMessages.serverNotConfigured), findsWidgets);
      expect(
        tester
            .widget<TextField>(find.byKey(const ValueKey('translator-input')))
            .controller!
            .text,
        'keep draft',
      );
      expect(TravelStore(prefs).saved, isEmpty);
      await tester.tap(find.byKey(const ValueKey('translator-mic-en')));
      await tester.pump();
      expect(find.text(UiMessages.cUnavailable), findsNothing);
      expect(find.text(UiMessages.serverNotConfigured), findsWidgets);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'development choice cancels pending work and preserves existing conversation',
    (tester) async {
      final prefs = await SharedPreferences.getInstance(),
          voice = ConversationVoice();
      final store = LearningStore(prefs), client = HoldingTranslationClient();
      final engine = TraversationServerTranslationService(
        baseUrl: 'https://example.invalid',
        client: client,
      );
      addTearDown(store.dispose);
      addTearDown(voice.dispose);
      addTearDown(engine.dispose);
      await tester.pumpWidget(
        app(ReferenceTranslator(store: store, voice: voice, engine: engine)),
      );
      await tester.pumpAndSettle();
      await submit(tester, 'original');
      await tester.ensureVisible(
        find.byKey(const ValueKey('translation-device-mode')),
      );
      await tester.tap(find.byKey(const ValueKey('translation-device-mode')));
      client.complete(0, 'must not appear');
      await tester.pumpAndSettle();
      expect(find.text('must not appear'), findsNothing);
      expect(find.text('original'), findsWidgets);
      expect(find.text(UiMessages.serverOfflineCaution), findsOneWidget);
      expect(
        tester
            .widget<ChoiceChip>(
              find.byKey(const ValueKey('translation-device-mode')),
            )
            .selected,
        true,
      );
      await tester.pumpWidget(const SizedBox());
    },
    skip: !TranslationConfiguration.serverEnabled,
  );
}
