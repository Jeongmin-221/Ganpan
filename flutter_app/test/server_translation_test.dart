import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/l10n/ui_messages.dart';
import 'package:ganpan/translation/conversation_controller.dart';
import 'package:ganpan/translation/server_translation_service.dart';
import 'package:ganpan/translation/translation_configuration.dart';
import 'package:ganpan/translation/translation_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'conversation_test.dart' show ConversationVoice;

Map<String, Object> payload([String translation = '포장해 주세요.']) => {
  'translation': translation,
  'engine': 'translategemma-4b-q4',
  'verified': false,
  'latency_ms': 2200,
};
http.Response response([Map<String, Object>? value]) => http.Response(
  jsonEncode(value ?? payload()),
  200,
  headers: {'content-type': 'application/json; charset=utf-8'},
);
Matcher failure(TranslationFailureCode code) =>
    isA<TranslationFailure>().having((e) => e.code, 'code', code);

class HoldingTranslationClient extends http.BaseClient {
  final requests = <http.BaseRequest>[];
  final replies = <Completer<http.StreamedResponse>>[];
  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    requests.add(request);
    final reply = Completer<http.StreamedResponse>();
    replies.add(reply);
    return reply.future;
  }

  void complete(int index, [String value = '번역 결과']) => replies[index].complete(
    http.StreamedResponse(
      Stream.value(utf8.encode(jsonEncode(payload(value)))),
      200,
    ),
  );
}

class TestTokenProvider implements TranslationTokenProvider {
  final Completer<String?>? pending;
  final TranslationFailureCode? error;
  int invalidated = 0;
  TestTokenProvider({this.pending, this.error});
  @override
  Future<String?> accessToken() async {
    if (error != null) throw TranslationFailure(error!);
    return pending?.future ?? 'synthetic-session-token';
  }

  @override
  Future<void> invalidate() async {
    invalidated++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TraversationServerTranslationService service(
    http.Client client, {
    String base = 'https://example.invalid/api',
    Duration? timeout,
    TranslationTokenProvider provider =
        const AnonymousTranslationTokenProvider(),
  }) {
    final result = TraversationServerTranslationService(
      baseUrl: base,
      client: client,
      tokenProvider: provider,
      timeout: timeout ?? const Duration(seconds: 45),
    );
    addTearDown(result.dispose);
    addTearDown(client.close);
    return result;
  }

  test('JSON contract, both language directions, metadata and no implicit authentication', () async {
    final seen = <Map<String, dynamic>>[];
    final engine = service(
      MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), 'https://example.invalid/api/translate');
        expect(request.headers['content-type'], contains('application/json'));
        expect(request.headers.containsKey('Authorization'), false);
        seen.add(jsonDecode(request.body) as Map<String, dynamic>);
        return response({...payload(), 'verified': seen.length == 2});
      }),
    );
    for (final fromKorean in [false, true]) {
      final source = fromKorean ? '포장해 주세요.' : 'Could I get this to go please?';
      final result = await engine.translateResult(
        source,
        fromKorean: fromKorean,
        progress: (_) {},
      );
      expect(result.source, source);
      expect(result.engine, 'translategemma-4b-q4');
      expect(result.origin, TranslationOrigin.server);
      expect(result.verified, fromKorean);
      expect(result.latencyMs, 2200);
      expect(seen.last, {
        'text': source,
        'source_lang': fromKorean ? 'ko' : 'en',
        'target_lang': fromKorean ? 'en' : 'ko',
      });
    }
  });

  test('malformed JSON, missing or invalid metadata and oversized responses are rejected', () async {
    final invalid = <String>[
      'not JSON',
      '[]',
      '{}',
      jsonEncode({...payload(), 'translation': ''}),
      jsonEncode({...payload(), 'verified': 'false'}),
      jsonEncode({...payload(), 'engine': ''}),
      jsonEncode({...payload(), 'latency_ms': -1}),
      jsonEncode({...payload(), 'latency_ms': '2200'}),
      'x' * (64 * 1024 + 1),
    ];
    for (final body in invalid) {
      final engine = service(
        MockClient(
          (_) async => http.Response(
            body,
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          ),
        ),
      );
      await expectLater(
        engine.translate('input', fromKorean: false, progress: (_) {}),
        throwsA(failure(TranslationFailureCode.invalidResponse)),
      );
    }
  });

  test(
    'transport failures expose no request text, URL or error body',
    () async {
      final engine = service(
        MockClient(
          (_) async => throw http.ClientException('private input and token'),
        ),
      );
      try {
        await engine.translate(
          'private input',
          fromKorean: false,
          progress: (_) {},
        );
        fail('Expected a typed failure');
      } on TranslationFailure catch (error) {
        expect(error.code, TranslationFailureCode.connection);
        expect(error.toString(), isNot(contains('private')));
        expect(error.toString(), isNot(contains('token')));
      }
    },
  );

  test(
    'deadline includes authentication and aborts a pending HTTP request',
    () async {
      final auth = TestTokenProvider(pending: Completer<String?>());
      var sent = false;
      final waiting = service(
        MockClient((_) async {
          sent = true;
          return response();
        }),
        timeout: const Duration(milliseconds: 10),
        provider: auth,
      );
      await expectLater(
        waiting.translate('input', fromKorean: false, progress: (_) {}),
        throwsA(failure(TranslationFailureCode.timeout)),
      );
      auth.pending!.complete('late-token');
      await Future<void>.delayed(Duration.zero);
      expect(sent, false);
      final client = HoldingTranslationClient();
      final engine = service(client, timeout: const Duration(milliseconds: 10));
      await expectLater(
        engine.translate('input', fromKorean: false, progress: (_) {}),
        throwsA(failure(TranslationFailureCode.timeout)),
      );
      final request = client.requests.single as http.Abortable;
      await request.abortTrigger;
      client.complete(0);
    },
  );

  test('provisional HTTP status mapping never automatically retries', () async {
    for (final (status, code) in [
      (429, TranslationFailureCode.busy),
      (503, TranslationFailureCode.busy),
      (408, TranslationFailureCode.timeout),
      (504, TranslationFailureCode.timeout),
      (403, TranslationFailureCode.authentication),
      (422, TranslationFailureCode.rejected),
      (500, TranslationFailureCode.rejected),
      (302, TranslationFailureCode.rejected),
    ]) {
      var count = 0;
      final engine = service(
        MockClient((request) async {
          expect(request.followRedirects, false);
          count++;
          return http.Response('private server body', status);
        }),
      );
      await expectLater(
        engine.translate('input', fromKorean: false, progress: (_) {}),
        throwsA(failure(code)),
      );
      expect(count, 1);
    }
  });

  test('optional session token, invalidation on 401 and refresh failures are separated', () async {
    final provider = TestTokenProvider();
    final engine = service(
      MockClient((request) async {
        expect(
          request.headers['Authorization'],
          'Bearer synthetic-session-token',
        );
        return http.Response('do not show this body', 401);
      }),
      provider: provider,
    );
    await expectLater(
      engine.translate('input', fromKorean: false, progress: (_) {}),
      throwsA(failure(TranslationFailureCode.authenticationExpired)),
    );
    expect(provider.invalidated, 1);
    for (final code in [
      TranslationFailureCode.authenticationExpired,
      TranslationFailureCode.authenticationRefreshFailed,
    ]) {
      final failed = service(
        MockClient((_) async {
          fail('Must not send after token failure');
        }),
        provider: TestTokenProvider(error: code),
      );
      await expectLater(
        failed.translate('input', fromKorean: false, progress: (_) {}),
        throwsA(failure(code)),
      );
    }
  });

  test(
    'missing or unsafe configuration and unsupported directions send nothing',
    () async {
      final client = MockClient((_) async {
        fail('No HTTP request expected');
      });
      for (final base in [
        '',
        'http://example.invalid',
        'https://name:password@example.invalid',
        'https://example.invalid?token=secret',
        'https://example.invalid/#fragment',
      ]) {
        final engine = service(client, base: base);
        expect(engine.supported, false);
        await expectLater(
          engine.translate('input', fromKorean: false, progress: (_) {}),
          throwsA(failure(TranslationFailureCode.notConfigured)),
        );
      }
      final engine = service(client);
      for (final pair in [('ja', 'ko'), ('ko', 'zh'), ('en', 'en')]) {
        await expectLater(
          engine.translateLanguages(
            'input',
            sourceLanguage: pair.$1,
            targetLanguage: pair.$2,
            progress: (_) {},
          ),
          throwsA(failure(TranslationFailureCode.unsupportedLanguage)),
        );
      }
    },
  );

  test('duplicates, cancellation and stale responses cannot replace or unlock a new request', () async {
    final client = HoldingTranslationClient(), voice = ConversationVoice();
    final engine = service(client);
    final controller = ConversationController(voice: voice, engine: engine)
      ..autoTts = false;
    addTearDown(controller.dispose);
    addTearDown(voice.dispose);
    final first = controller.send('old input', fromKorean: false);
    await Future<void>.delayed(Duration.zero);
    expect(await controller.send('duplicate'), false);
    await expectLater(
      engine.translate('duplicate', fromKorean: true, progress: (_) {}),
      throwsA(failure(TranslationFailureCode.busy)),
    );
    expect(client.requests.length, 1);
    controller.cancelTranslation();
    expect(controller.messages.first.source, 'old input');
    expect(controller.messages.first.failure, TranslationFailureCode.cancelled);
    final second = controller.send('new input', fromKorean: true);
    await Future<void>.delayed(Duration.zero);
    client.complete(0, 'stale result');
    await first;
    expect(controller.busy, true);
    expect(controller.messages.first.result, isNull);
    client.complete(1, 'fresh result');
    await second;
    expect(controller.busy, false);
    expect(controller.messages.last.result!.translated, 'fresh result');
    expect(controller.messages.last.result!.verified, false);
    expect(controller.status, UiMessages.serverComplete);
    expect(voice.readings, isEmpty);
  });

  test('clear and disposal cancel the server operation without late results or speech', () async {
    for (final dispose in [false, true]) {
      final client = HoldingTranslationClient(), voice = ConversationVoice();
      final controller = ConversationController(
        voice: voice,
        engine: service(client),
      );
      final operation = controller.send('source');
      await Future<void>.delayed(Duration.zero);
      if (dispose) {
        controller.dispose();
      } else {
        controller.clear();
      }
      client.complete(0);
      await operation;
      expect(controller.messages.any((m) => m.result != null), false);
      expect(voice.readings, isEmpty);
      if (!dispose) controller.dispose();
      voice.dispose();
    }
  });

  test(
    'default configuration keeps ML Kit unless the development flag opts in',
    () {
      final engine = TranslationConfiguration.create();
      expect(engine.isServer, TranslationConfiguration.serverEnabled);
      if (engine is ManagedTranslationEngine) engine.dispose();
    },
  );
}
