import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/translation/server_translation_service.dart';
import 'package:ganpan/translation/tester_translation_token_provider.dart';
import 'package:ganpan/translation/translation_http_contract.dart';
import 'package:ganpan/translation/translation_service.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'server_translation_test.dart'
    show failure, payload, HoldingTranslationClient;

// Deliberately synthetic values. No real server token is used by any test.
const syntheticTesterToken = 'synthetic.test.token';

class FakeTesterTokenStore implements TesterTokenStore {
  final values = <String, String>{};
  bool failWrite = false, failDelete = false;
  Completer<void>? nextReadGate;
  Completer<void>? nextWriteGate, nextDeleteGate, nextContainsGate;
  bool ignoreDelete = false;
  int reads = 0, writes = 0, deletes = 0;
  @override
  Future<bool> contains(String key) async {
    final gate = nextContainsGate;
    nextContainsGate = null;
    if (gate != null) await gate.future;
    return values.containsKey(key);
  }

  @override
  Future<String?> read(String key) async {
    reads++;
    final value = values[key], gate = nextReadGate;
    nextReadGate = null;
    if (gate != null) await gate.future;
    return value;
  }

  @override
  Future<void> write(String key, String value) async {
    writes++;
    final gate = nextWriteGate;
    nextWriteGate = null;
    if (gate != null) await gate.future;
    if (failWrite) throw StateError('synthetic private storage error');
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    deletes++;
    final gate = nextDeleteGate;
    nextDeleteGate = null;
    if (gate != null) await gate.future;
    if (failDelete) throw StateError('synthetic private storage error');
    if (!ignoreDelete) values.remove(key);
  }
}

class SyntheticRevocationPolicy implements TranslationHttpErrorPolicy {
  @override
  TranslationHttpFailure classify(int status) => status == 498
      ? const TranslationHttpFailure(
          TranslationFailureCode.authenticationRevoked,
          rejectToken: true,
        )
      : const ProvisionalTranslationHttpErrorPolicy().classify(status);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Completer<void> heldNativeCall() {
    final gate = Completer<void>();
    addTearDown(() {
      if (!gate.isCompleted) gate.complete();
    });
    return gate;
  }

  TesterTranslationTokenProvider provider(
    FakeTesterTokenStore store, {
    String url = 'https://example.invalid/',
  }) {
    final value = TesterTranslationTokenProvider(
      audience: Uri.parse(url),
      store: store,
    );
    addTearDown(value.dispose);
    return value;
  }

  test('platform secure storage channel receives isolated encryption options and targeted deletion', () async {
    const channel = MethodChannel(
      'plugins.it_nomads.com/flutter_secure_storage',
    );
    final calls = <MethodCall>[], nativeValues = <String, String>{};
    SharedPreferences.setMockInitialValues({
      'ganpan.learning.v2': 'existing learning data',
    });
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      final key = call.arguments['key'] as String;
      switch (call.method) {
        case 'write':
          nativeValues[key] = call.arguments['value'] as String;
          return null;
        case 'read':
          return nativeValues[key];
        case 'containsKey':
          return nativeValues.containsKey(key);
        case 'delete':
          nativeValues.remove(key);
          return null;
        default:
          fail('No deleteAll or unrelated secure operation expected');
      }
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    final auth = TesterTranslationTokenProvider(
      audience: Uri.parse('https://example.invalid/'),
    );
    addTearDown(auth.dispose);
    await auth.register(syntheticTesterToken);
    expect(await auth.accessToken(), syntheticTesterToken);
    await auth.delete();
    expect(nativeValues, isEmpty);
    for (final call in calls) {
      expect(
        call.arguments['options']['storageNamespace'],
        'traversation_tester_auth',
      );
      expect(call.arguments['options']['resetOnError'], 'false');
      expect(
        call.arguments['options']['storageCipherAlgorithm'],
        'AES_GCM_NoPadding',
      );
    }
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), {'ganpan.learning.v2'});
    expect(prefs.getString('ganpan.learning.v2'), 'existing learning data');
  });

  test('registration survives provider recreation, status reads no token, and audience keys are isolated', () async {
    final store = FakeTesterTokenStore();
    final first = provider(store);
    await first.register(syntheticTesterToken);
    final reopened = provider(store);
    await reopened.refresh();
    expect(reopened.state, TesterTokenState.registered);
    expect(store.reads, 0);
    expect(await reopened.accessToken(), syntheticTesterToken);
    final other = provider(store, url: 'https://other.example.invalid/');
    await expectLater(
      other.accessToken(),
      throwsA(failure(TranslationFailureCode.authenticationRequired)),
    );
    await other.register('synthetic.other.token');
    await reopened.delete();
    expect(await other.accessToken(), 'synthetic.other.token');
  });

  test('personal token adds Bearer header; decimal latency and translation_source remain valid', () async {
    final auth = provider(FakeTesterTokenStore());
    var count = 0;
    final client = MockClient((request) async {
      count++;
      expect(request.headers['Authorization'], 'Bearer $syntheticTesterToken');
      expect(jsonDecode(request.body), {
        'text': 'test input',
        'source_lang': 'en',
        'target_lang': 'ko',
      });
      return http.Response(
        jsonEncode({
          ...payload(),
          'latency_ms': 2200.125,
          'translation_source': 'synthetic-model',
          'extra_field': true,
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final service = TraversationServerTranslationService(
      baseUrl: 'https://example.invalid',
      client: client,
      tokenProvider: auth,
    );
    addTearDown(service.dispose);
    addTearDown(client.close);
    await expectLater(
      service.translate('test input', fromKorean: false, progress: (_) {}),
      throwsA(failure(TranslationFailureCode.authenticationRequired)),
    );
    expect(count, 0);
    await auth.register(syntheticTesterToken);
    final result = await service.translateResult(
      'test input',
      fromKorean: false,
      progress: (_) {},
    );
    expect(result.latencyMs, 2200.125);
    expect(result.translationSource, 'synthetic-model');
    expect(result.verified, false);
    expect(count, 1);
  });

  test('provisional expiry and replaceable revocation policy delete rejected tokens without retry', () async {
    for (final status in [401, 498]) {
      final store = FakeTesterTokenStore();
      final actualAuth = provider(store);
      await actualAuth.register(syntheticTesterToken);
      var count = 0;
      final client = MockClient((_) async {
        count++;
        return http.Response('untrusted error payload', status);
      });
      final service = TraversationServerTranslationService(
        baseUrl: 'https://example.invalid',
        client: client,
        tokenProvider: actualAuth,
        errorPolicy: SyntheticRevocationPolicy(),
      );
      addTearDown(service.dispose);
      addTearDown(client.close);
      await expectLater(
        service.translate('test', fromKorean: false, progress: (_) {}),
        throwsA(
          failure(
            status == 401
                ? TranslationFailureCode.authenticationExpired
                : TranslationFailureCode.authenticationRevoked,
          ),
        ),
      );
      expect(store.values, isEmpty);
      expect(actualAuth.state, TesterTokenState.rejected);
      await expectLater(
        actualAuth.accessToken(),
        throwsA(failure(TranslationFailureCode.authenticationRequired)),
      );
      expect(count, 1);
    }
    // 498 above is a deliberately invented fixture, not a home-server assertion.
  });

  test('late 401 cannot delete a replacement token', () async {
    final auth = provider(FakeTesterTokenStore()),
        client = HoldingTranslationClient();
    await auth.register(syntheticTesterToken);
    final service = TraversationServerTranslationService(
      baseUrl: 'https://example.invalid',
      client: client,
      tokenProvider: auth,
    );
    addTearDown(service.dispose);
    addTearDown(client.close);
    final operation = service.translate(
      'test',
      fromKorean: true,
      progress: (_) {},
    );
    final check = expectLater(
      operation,
      throwsA(failure(TranslationFailureCode.authenticationExpired)),
    );
    await Future<void>.delayed(Duration.zero);
    await auth.register('synthetic.replacement.token');
    client.replies.single.complete(
      http.StreamedResponse(const Stream.empty(), 401),
    );
    await check;
    expect(await auth.accessToken(), 'synthetic.replacement.token');
    expect(auth.state, TesterTokenState.registered);
  });

  test('deletion during a secure read prevents that credential from being returned', () async {
    final store = FakeTesterTokenStore();
    final actualAuth = provider(store);
    await actualAuth.register(syntheticTesterToken);
    final gate = Completer<void>();
    store.nextReadGate = gate;
    final read = actualAuth.accessToken();
    final check = expectLater(
      read,
      throwsA(failure(TranslationFailureCode.authenticationRequired)),
    );
    await Future<void>.delayed(Duration.zero);
    final deletion = actualAuth.delete();
    gate.complete();
    await check;
    await deletion;
    expect(store.values, isEmpty);
  });

  test(
    'invalid input and native storage failures are sanitized and fail closed',
    () async {
      final store = FakeTesterTokenStore();
      final actualAuth = provider(store);
      for (final value in [
        '',
        'Bearer synthetic',
        'synthetic\r\nheader',
        'x' * 8193,
      ]) {
        await expectLater(
          actualAuth.register(value),
          throwsA(failure(TranslationFailureCode.invalidCredential)),
        );
      }
      store.failWrite = true;
      await expectLater(
        actualAuth.register(syntheticTesterToken),
        throwsA(failure(TranslationFailureCode.credentialStorage)),
      );
      expect(actualAuth.state, TesterTokenState.storageError);
      store.failWrite = false;
      await actualAuth.register(syntheticTesterToken);
      store.failDelete = true;
      await expectLater(
        actualAuth.delete(),
        throwsA(failure(TranslationFailureCode.credentialStorage)),
      );
      await expectLater(
        actualAuth.accessToken(),
        throwsA(failure(TranslationFailureCode.authenticationRequired)),
      );
      expect(
        const TranslationFailure(TranslationFailureCode.credentialStorage)
            .toString(),
        isNot(contains('private')),
      );
    },
  );

  test('unavailable platform and mismatched service audience never access credentials or send HTTP', () async {
    final store = FakeTesterTokenStore();
    final disabled = TesterTranslationTokenProvider(
      audience: Uri.parse('https://example.invalid/'),
      store: store,
      available: () => false,
    );
    addTearDown(disabled.dispose);
    await expectLater(
      disabled.register(syntheticTesterToken),
      throwsA(failure(TranslationFailureCode.credentialStorage)),
    );
    expect(store.values, isEmpty);
    final auth = provider(store);
    await auth.register(syntheticTesterToken);
    final client = MockClient((_) async {
      fail('Audience mismatch must not send HTTP');
    });
    final service = TraversationServerTranslationService(
      baseUrl: 'https://other.example.invalid',
      client: client,
      tokenProvider: auth,
    );
    addTearDown(service.dispose);
    addTearDown(client.close);
    await expectLater(
      service.translate('test', fromKorean: false, progress: (_) {}),
      throwsA(failure(TranslationFailureCode.authenticationRequired)),
    );
    expect(store.reads, 0);
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    expect(testerTokenPlatformAvailable, false);
    debugDefaultTargetPlatformOverride = null;
  });

  for (final operation in ['read', 'contains']) {
    testWidgets(
      '$operation timeout fails closed; a late result requires verified deletion',
      (tester) async {
        final store = FakeTesterTokenStore(), gate = heldNativeCall();
        final auth = provider(store);
        await auth.register(syntheticTesterToken);
        if (operation == 'read') {
          store.nextReadGate = gate;
        } else {
          store.nextContainsGate = gate;
        }
        final pending = operation == 'read'
            ? auth.accessToken()
            : auth.refresh();
        final check = expectLater(
          pending,
          throwsA(failure(TranslationFailureCode.credentialStorage)),
        );
        await tester.pump();
        await tester.pump(const Duration(seconds: 9));
        expect(auth.state, TesterTokenState.storageError);
        await check;
        await expectLater(
          auth.delete(),
          throwsA(failure(TranslationFailureCode.credentialStorage)),
        );
        expect(store.deletes, 0);
        if (operation == 'read') {
          gate.completeError(StateError('synthetic late native error'));
        } else {
          gate.complete();
        }
        await tester.pump();
        expect(auth.state, TesterTokenState.storageError);
        await expectLater(
          auth.accessToken(),
          throwsA(failure(TranslationFailureCode.credentialStorage)),
        );
        await auth.delete();
        expect(auth.state, TesterTokenState.absent);
        expect(store.values, isEmpty);
      },
    );
  }

  testWidgets(
    'late write cannot overwrite a new token; queued deletion fails promptly and other audience is intact',
    (tester) async {
      final store = FakeTesterTokenStore(), gate = heldNativeCall();
      final auth = provider(store),
          other = provider(store, url: 'https://other.example.invalid/');
      await other.register('synthetic.other.token');
      store.nextWriteGate = gate;
      final saveCheck = expectLater(
        auth.register(syntheticTesterToken),
        throwsA(failure(TranslationFailureCode.credentialStorage)),
      );
      await tester.pump();
      final deleteCheck = expectLater(
        auth.delete(),
        throwsA(failure(TranslationFailureCode.credentialStorage)),
      );
      await tester.pump(const Duration(seconds: 9));
      expect(auth.state, TesterTokenState.storageError);
      await saveCheck;
      await deleteCheck;
      expect(store.deletes, 0);
      await expectLater(
        auth.register('synthetic.replacement.token'),
        throwsA(failure(TranslationFailureCode.credentialStorage)),
      );
      expect(store.writes, 2);
      expect(await other.accessToken(), 'synthetic.other.token');
      gate.complete();
      await tester.pump();
      expect(auth.state, TesterTokenState.storageError);
      await expectLater(
        auth.register('synthetic.replacement.token'),
        throwsA(failure(TranslationFailureCode.credentialStorage)),
      );
      await auth.delete();
      expect(auth.state, TesterTokenState.absent);
      await auth.register('synthetic.replacement.token');
      expect(await auth.accessToken(), 'synthetic.replacement.token');
      expect(await other.accessToken(), 'synthetic.other.token');
    },
  );

  testWidgets(
    'late deletion cannot delete a replacement; recovery must finish before registration',
    (tester) async {
      final store = FakeTesterTokenStore(), gate = heldNativeCall();
      final auth = provider(store);
      await auth.register(syntheticTesterToken);
      store.nextDeleteGate = gate;
      final deletion = expectLater(
        auth.delete(),
        throwsA(failure(TranslationFailureCode.credentialStorage)),
      );
      await tester.pump();
      final replacement = expectLater(
        auth.register('synthetic.replacement.token'),
        throwsA(failure(TranslationFailureCode.credentialStorage)),
      );
      await tester.pump(const Duration(seconds: 9));
      expect(auth.state, TesterTokenState.storageError);
      await deletion;
      await replacement;
      expect(store.writes, 1);
      gate.complete();
      await tester.pump();
      expect(auth.state, TesterTokenState.storageError);
      await expectLater(
        auth.register('synthetic.replacement.token'),
        throwsA(failure(TranslationFailureCode.credentialStorage)),
      );
      await auth.delete();
      await auth.register('synthetic.replacement.token');
      await tester.pump(const Duration(seconds: 9));
      expect(await auth.accessToken(), 'synthetic.replacement.token');
      expect(auth.state, TesterTokenState.registered);
    },
  );

  testWidgets(
    'recovery never reports deletion success when storage still contains the token',
    (tester) async {
      final store = FakeTesterTokenStore(), gate = heldNativeCall();
      final auth = provider(store);
      store.nextWriteGate = gate;
      final check = expectLater(
        auth.register(syntheticTesterToken),
        throwsA(failure(TranslationFailureCode.credentialStorage)),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 9));
      expect(auth.state, TesterTokenState.storageError);
      await check;
      gate.complete();
      await tester.pump();
      store.ignoreDelete = true;
      await expectLater(
        auth.delete(),
        throwsA(failure(TranslationFailureCode.credentialStorage)),
      );
      expect(auth.state, TesterTokenState.storageError);
      await expectLater(
        auth.register('synthetic.replacement.token'),
        throwsA(failure(TranslationFailureCode.credentialStorage)),
      );
      store.ignoreDelete = false;
      await auth.delete();
      expect(auth.state, TesterTokenState.absent);
      expect(store.values, isEmpty);
    },
  );
}
