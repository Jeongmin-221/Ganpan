import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/l10n/ui_messages.dart';
import 'package:ganpan/translation/conversation_controller.dart';
import 'package:ganpan/translation/server_translation_service.dart';
import 'package:ganpan/translation/translation_service.dart';
import 'package:ganpan/voice_service.dart';

import 'conversation_test.dart' show ConversationVoice;
import 'server_translation_test.dart' show HoldingTranslationClient;

class HeldStopVoice extends ConversationVoice {
  Completer<void>? nextStop;
  @override
  Future<void> stop() {
    final gate = nextStop;
    nextStop = null;
    return gate?.future ?? super.stop();
  }
}

void main() {
  testWidgets(
    'native TTS stop timeout ends preparation; late completion cannot unlock a retry',
    (tester) async {
      const channel = MethodChannel('flutter_tts');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final gate = Completer<int>();
      addTearDown(() {
        if (!gate.isCompleted) gate.complete(1);
      });
      var stops = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'stop' && stops++ == 0) return gate.future;
        return 1;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final voice = VoiceService(), client = HoldingTranslationClient();
      final service = TraversationServerTranslationService(
        baseUrl: 'https://example.invalid',
        client: client,
      );
      final controller = ConversationController(voice: voice, engine: service)
        ..autoTts = false;
      addTearDown(controller.dispose);
      addTearDown(voice.dispose);
      addTearDown(service.dispose);
      expect(service.timeout, const Duration(seconds: 45));
      final first = controller.send('kept source');
      await tester.pump();
      expect(await controller.send('duplicate'), false);
      await tester.pump(const Duration(seconds: 9));
      final message = controller.messages.single;
      expect(controller.busy, false);
      expect(message.pending, false);
      expect(message.failure, TranslationFailureCode.audioPreparation);
      expect(controller.status, UiMessages.m093);
      expect(message.source, 'kept source');
      expect(client.requests, isEmpty);
      await first;

      final retry = controller.retry(message);
      await tester.pump();
      expect(client.requests.length, 1);
      gate.complete(1);
      await tester.pump();
      expect(controller.busy, true);
      expect(message.pending, true);
      expect(message.failure, isNull);
      client.complete(0, 'fresh result');
      await tester.pump();
      await retry;
      expect(message.result!.translated, 'fresh result');
      expect(controller.busy, false);
      expect(voice.stopFailed, false);
    },
  );

  testWidgets(
    'controller also bounds an unresponsive voice adapter before HTTP',
    (tester) async {
      final voice = HeldStopVoice(), gate = Completer<void>();
      addTearDown(() {
        if (!gate.isCompleted) gate.complete();
      });
      voice.nextStop = gate;
      final client = HoldingTranslationClient();
      final service = TraversationServerTranslationService(
        baseUrl: 'https://example.invalid',
        client: client,
      );
      final controller = ConversationController(
        voice: voice,
        engine: service,
        audioPreparationTimeout: const Duration(seconds: 1),
      )..autoTts = false;
      addTearDown(controller.dispose);
      addTearDown(voice.dispose);
      addTearDown(service.dispose);
      final pending = controller.send('source');
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(controller.busy, false);
      expect(
        controller.messages.single.failure,
        TranslationFailureCode.audioPreparation,
      );
      await pending;
      final status = controller.status;
      gate.complete();
      await tester.pump();
      expect(controller.status, status);
      expect(client.requests, isEmpty);
    },
  );

  testWidgets(
    'cancellation, clear and disposal during preparation cannot start HTTP or change newer state',
    (tester) async {
      for (final action in ['cancel', 'clear', 'dispose']) {
        final voice = HeldStopVoice(), gate = Completer<void>();
        voice.nextStop = gate;
        final client = HoldingTranslationClient();
        final service = TraversationServerTranslationService(
          baseUrl: 'https://example.invalid',
          client: client,
        );
        final controller = ConversationController(voice: voice, engine: service)
          ..autoTts = false;
        final pending = controller.send('old source');
        await tester.pump();
        if (action == 'clear') {
          controller.clear();
        } else if (action == 'dispose') {
          controller.dispose();
        } else {
          controller.cancelTranslation();
        }
        final status = controller.status;
        gate.complete();
        await tester.pump();
        await pending;
        expect(client.requests, isEmpty);
        expect(controller.busy, false);
        expect(controller.status, status);
        expect(controller.messages.any((m) => m.result != null), false);
        if (action != 'dispose') controller.dispose();
        voice.dispose();
        service.dispose();
      }
    },
  );
}
