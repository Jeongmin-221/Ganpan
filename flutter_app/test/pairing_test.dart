import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/l10n/ui_messages.dart';
import 'package:ganpan/translation/pairing_client.dart';
import 'package:ganpan/translation/server_translation_service.dart';
import 'package:ganpan/translation/tester_pairing_controller.dart';
import 'package:ganpan/translation/tester_translation_token_provider.dart';
import 'package:ganpan/translation/translation_service.dart';
import 'package:ganpan/translation/translation_messages.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'server_translation_test.dart'
    show HoldingTranslationClient, failure, payload;
import 'tester_translation_auth_test.dart' show FakeTesterTokenStore;

final pairingNow = DateTime.utc(2030, 1, 1);
final pairingExpiryTime = pairingNow.add(const Duration(hours: 7));
const fakePairingToken = 'synthetic.paired.credential';
const fakePairingCode = '01234567';

// Deliberately provisional fixtures, not a claim about live server field names/statuses.
Map<String, Object> exchangeFixture() => {
  'access_token': fakePairingToken,
  'expires_at': pairingExpiryTime.millisecondsSinceEpoch / 1000,
  'token_type': 'Bearer',
};
Matcher pairingFailure(PairingFailureCode code) =>
    isA<PairingFailure>().having((e) => e.code, 'code', code);

class FakePairingClient implements TranslationPairingClient {
  PairingGrant grant = PairingGrant(fakePairingToken, pairingExpiryTime);
  PairingFailure? exchangeError, revokeError;
  Completer<PairingGrant>? exchangeGate;
  int exchanges = 0, revocations = 0, cancellations = 0;
  @override
  Future<PairingGrant> exchange(String code) async {
    exchanges++;
    if (exchangeError != null) throw exchangeError!;
    return exchangeGate?.future ?? grant;
  }

  @override
  Future<void> revoke(String token) async {
    revocations++;
    if (revokeError != null) throw revokeError!;
  }

  @override
  void cancel() {
    cancellations++;
  }

  @override
  void dispose() {
    cancel();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  TesterTranslationTokenProvider provider(
    FakeTesterTokenStore store, {
    DateTime Function()? now,
    String url = 'https://example.invalid/',
  }) {
    final value = TesterTranslationTokenProvider(
      audience: Uri.parse(url),
      store: store,
      now: now ?? () => pairingNow,
    );
    addTearDown(value.dispose);
    return value;
  }

  TesterPairingController controller(
    TesterTranslationTokenProvider auth,
    FakePairingClient client, {
    DateTime Function()? now,
  }) {
    final value = TesterPairingController(
      provider: auth,
      client: client,
      now: now ?? () => pairingNow,
    );
    addTearDown(value.dispose);
    return value;
  }

  test('eight ASCII digits, HTTPS, JSON exchange, Unix expiry and authenticated revoke', () async {
    final calls = <http.Request>[];
    final client = MockClient((request) async {
      calls.add(request);
      expect(request.method, 'POST');
      expect(request.followRedirects, false);
      if (request.url.path == '/pair/exchange') {
        expect(jsonDecode(request.body), {'code': fakePairingCode});
        expect(request.headers.containsKey('Authorization'), false);
        return http.Response(jsonEncode(exchangeFixture()), 200);
      }
      expect(request.url.path, '/pair/revoke');
      expect(request.headers['Authorization'], 'Bearer $fakePairingToken');
      expect(request.body, isEmpty);
      return http.Response('{"revoked":true}', 200);
    });
    final api = HttpTranslationPairingClient(
      baseUrl: 'https://example.invalid',
      client: client,
      now: () => pairingNow,
    );
    addTearDown(api.dispose);
    for (final code in [
      '',
      '1234567',
      '123456789',
      '１２３４５６７８',
      ' 12345678',
      '1234567x',
      '01234567\n',
    ]) {
      await expectLater(
        api.exchange(code),
        throwsA(pairingFailure(PairingFailureCode.invalidCode)),
      );
    }
    expect(calls, isEmpty);
    final grant = await api.exchange(fakePairingCode);
    expect(grant.expiresAt, pairingExpiryTime);
    expect(
      pairingExpiry(pairingExpiryTime.millisecondsSinceEpoch / 1000 + .25),
      pairingExpiryTime.add(const Duration(milliseconds: 250)),
    );
    expect(grant.toString(), isNot(contains(fakePairingToken)));
    await api.revoke(grant.token);
    expect(calls.length, 2);
    final insecure = HttpTranslationPairingClient(
      baseUrl: 'http://example.invalid',
      client: client,
    );
    await expectLater(
      insecure.exchange(fakePairingCode),
      throwsA(pairingFailure(PairingFailureCode.unavailable)),
    );
    insecure.dispose();
    expect(calls.length, 2);
  });

  test('provisional invalid, expired, consumed and limited statuses never expose bodies', () async {
    expect(
      translationFailureMessage(TranslationFailureCode.credentialStorage),
      UiMessages.pairStorageError,
    );
    expect(
      translationFailureMessage(TranslationFailureCode.invalidCredential),
      UiMessages.pairRequired,
    );
    expect(
      translationFailureMessage(
        TranslationFailureCode.authenticationRefreshFailed,
      ),
      UiMessages.pairRequired,
    );
    for (final entry in {
      400: PairingFailureCode.invalidCode,
      401: PairingFailureCode.invalidCode,
      409: PairingFailureCode.invalidCode,
      410: PairingFailureCode.invalidCode,
      429: PairingFailureCode.limited,
      503: PairingFailureCode.unavailable,
      504: PairingFailureCode.timeout,
    }.entries) {
      final api = HttpTranslationPairingClient(
        baseUrl: 'https://example.invalid',
        client: MockClient(
          (_) async => http.Response('synthetic private body', entry.key),
        ),
      );
      await expectLater(
        api.exchange(fakePairingCode),
        throwsA(pairingFailure(entry.value)),
      );
      api.dispose();
    }
    expect(
      const PairingFailure(PairingFailureCode.invalidResponse).toString(),
      'PairingFailure(invalidResponse)',
    );
  });

  test('malformed payloads, nonnumeric/past expiry, wrong token types and unconfirmed revocation fail closed', () async {
    for (final body in [
      '{bad',
      '{}',
      jsonEncode({...exchangeFixture(), 'access_token': ''}),
      jsonEncode({...exchangeFixture(), 'expires_at': '2030-01-02T00:00:00Z'}),
      jsonEncode({
        ...exchangeFixture(),
        'expires_at': pairingNow.millisecondsSinceEpoch / 1000,
      }),
      jsonEncode({...exchangeFixture(), 'token_type': 'Other'}),
      jsonEncode({...exchangeFixture(), 'expires_at': true}),
    ]) {
      final api = HttpTranslationPairingClient(
        baseUrl: 'https://example.invalid',
        client: MockClient((_) async => http.Response(body, 200)),
        now: () => pairingNow,
      );
      await expectLater(
        api.exchange(fakePairingCode),
        throwsA(pairingFailure(PairingFailureCode.invalidResponse)),
      );
      api.dispose();
    }
    for (final reply in [(200, '{"revoked":false}'), (204, ''), (401, '')]) {
      final api = HttpTranslationPairingClient(
        baseUrl: 'https://example.invalid',
        client: MockClient((_) async => http.Response(reply.$2, reply.$1)),
      );
      await expectLater(
        api.revoke(fakePairingToken),
        throwsA(pairingFailure(PairingFailureCode.revocationUnconfirmed)),
      );
      api.dispose();
    }
  });

  testWidgets(
    'deadline includes response body; duplicates, cancellation and late responses are bounded',
    (tester) async {
      final transport = HoldingTranslationClient();
      final api = HttpTranslationPairingClient(
        baseUrl: 'https://example.invalid',
        client: transport,
        now: () => pairingNow,
      );
      final pending = expectLater(
        api.exchange(fakePairingCode),
        throwsA(pairingFailure(PairingFailureCode.timeout)),
      );
      await tester.pump();
      await expectLater(
        api.exchange(fakePairingCode),
        throwsA(pairingFailure(PairingFailureCode.busy)),
      );
      final body = StreamController<List<int>>();
      transport.replies[0].complete(http.StreamedResponse(body.stream, 200));
      await tester.pump();
      await tester.pump(const Duration(seconds: 16));
      await pending;
      await body.close();
      final cancelled = expectLater(
        api.exchange(fakePairingCode),
        throwsA(pairingFailure(PairingFailureCode.cancelled)),
      );
      await tester.pump();
      api.cancel();
      await tester.pump();
      await cancelled;
      transport.replies[1].complete(
        http.StreamedResponse(
          Stream.value(utf8.encode(jsonEncode(exchangeFixture()))),
          200,
        ),
      );
      await tester.pump();
      api.dispose();
      final offline = HttpTranslationPairingClient(
        baseUrl: 'https://example.invalid',
        client: MockClient(
          (_) async => throw http.ClientException('private synthetic URL'),
        ),
      );
      await expectLater(
        offline.exchange(fakePairingCode),
        throwsA(pairingFailure(PairingFailureCode.connection)),
      );
      offline.dispose();
    },
  );

  test('exchange saves one secure envelope; recreation restores expiry, audience isolation and Bearer translation', () async {
    final store = FakeTesterTokenStore();
    final paired = provider(store),
        model = controller(paired, FakePairingClient());
    await model.restore();
    await model.connect(fakePairingCode);
    expect(model.state, TesterPairingState.connected);
    expect(model.expiresAt, pairingExpiryTime);
    final envelope = jsonDecode(store.values.values.single) as Map;
    expect(envelope['token'], fakePairingToken);
    expect(envelope.containsKey('code'), false);
    expect(envelope['expires_at_ms'], pairingExpiryTime.millisecondsSinceEpoch);
    final reopened = provider(store);
    final restored = controller(reopened, FakePairingClient());
    await restored.restore();
    expect(restored.state, TesterPairingState.connected);
    expect(restored.expiresAt, pairingExpiryTime);
    final other = provider(store, url: 'https://other.example.invalid/');
    await expectLater(
      other.accessToken(),
      throwsA(failure(TranslationFailureCode.authenticationRequired)),
    );
    final service = TraversationServerTranslationService(
      baseUrl: 'https://example.invalid',
      tokenProvider: reopened,
      client: MockClient((request) async {
        expect(request.headers['Authorization'], 'Bearer $fakePairingToken');
        return http.Response(
          jsonEncode(payload()),
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      }),
    );
    await service.translate(
      'synthetic source',
      fromKorean: false,
      progress: (_) {},
    );
    service.dispose();
  });

  test(
    'expiry is enforced from the stored server time after restart',
    () async {
      var clock = pairingNow;
      final store = FakeTesterTokenStore();
      final paired = provider(store, now: () => clock);
      await paired.registerPairing(
        fakePairingToken,
        pairingExpiryTime,
        commitAllowed: () => true,
      );
      clock = pairingExpiryTime.add(const Duration(seconds: 1));
      final reopened = provider(store, now: () => clock),
          model = controller(
            provider(store, now: () => clock),
            FakePairingClient(),
            now: () => clock,
          );
      await model.restore();
      expect(model.state, TesterPairingState.expired);
      await expectLater(
        reopened.accessToken(),
        throwsA(failure(TranslationFailureCode.authenticationExpired)),
      );
    },
  );

  test('late 401 compares tokens inside the envelope and cannot delete a replacement', () async {
    final store = FakeTesterTokenStore();
    final paired = provider(store), transport = HoldingTranslationClient();
    await paired.registerPairing(
      fakePairingToken,
      pairingExpiryTime,
      commitAllowed: () => true,
    );
    final api = TraversationServerTranslationService(
      baseUrl: 'https://example.invalid',
      client: transport,
      tokenProvider: paired,
    );
    final operation = expectLater(
      api.translate('source', fromKorean: true, progress: (_) {}),
      throwsA(failure(TranslationFailureCode.authenticationExpired)),
    );
    await Future<void>.delayed(Duration.zero);
    await paired.registerPairing(
      'synthetic.replacement',
      pairingExpiryTime,
      commitAllowed: () => true,
    );
    transport.replies.single.complete(
      http.StreamedResponse(const Stream.empty(), 401),
    );
    await operation;
    expect(await paired.accessToken(), 'synthetic.replacement');
    api.dispose();
  });

  test('failed revoke persists local stop across recreation and permits a verified retry', () async {
    final store = FakeTesterTokenStore(), client = FakePairingClient();
    final auth = provider(store), model = controller(provider(store), client);
    await model.restore();
    await model.connect(fakePairingCode);
    client.revokeError = const PairingFailure(PairingFailureCode.connection);
    await model.disconnect();
    expect(model.state, TesterPairingState.disconnectPending);
    expect(store.values, isNotEmpty);
    await expectLater(
      model.provider.accessToken(),
      throwsA(failure(TranslationFailureCode.authenticationRequired)),
    );
    await auth.loadPairing();
    expect(auth.pairing.disconnectPending, true);
    await expectLater(
      auth.accessToken(),
      throwsA(failure(TranslationFailureCode.authenticationRequired)),
    );
    await expectLater(
      model.provider.register('synthetic.replacement'),
      throwsA(failure(TranslationFailureCode.authenticationRequired)),
    );
    client.revokeError = null;
    await model.disconnect();
    expect(model.state, TesterPairingState.disconnected);
    expect(store.values, isEmpty);
    expect(model.notice, UiMessages.pairDisconnected);
    expect(client.revocations, 2);
  });

  test('confirmed server revocation plus local deletion failure never claims full success', () async {
    final store = FakeTesterTokenStore();
    final model = controller(provider(store), FakePairingClient());
    await model.restore();
    await model.connect(fakePairingCode);
    store.failDelete = true;
    await model.disconnect();
    expect(model.remoteRevocationConfirmed, true);
    expect(model.state, TesterPairingState.storageError);
    expect(model.error, UiMessages.pairRemoteRevokedLocalError);
    await expectLater(
      model.provider.accessToken(),
      throwsA(failure(TranslationFailureCode.authenticationRequired)),
    );
    store.failDelete = false;
    await model.forgetLocal();
    expect(store.values, isEmpty);
    expect(model.notice, UiMessages.pairDisconnected);
  });

  test(
    'disposed exchange ignores a late grant and performs no secure write',
    () async {
      final store = FakeTesterTokenStore(),
          gate = Completer<PairingGrant>(),
          client = FakePairingClient();
      client.exchangeGate = gate;
      final model = TesterPairingController(
        provider: provider(store),
        client: client,
        now: () => pairingNow,
      );
      await model.restore();
      final pending = model.connect(fakePairingCode);
      await Future<void>.delayed(Duration.zero);
      model.dispose();
      gate.complete(PairingGrant(fakePairingToken, pairingExpiryTime));
      await pending;
      expect(store.writes, 0);
      expect(store.values, isEmpty);
    },
  );

  testWidgets(
    'cancelled or timed-out native save stays quarantined until completion and verified cleanup',
    (tester) async {
      for (final cancel in [true, false]) {
        final store = FakeTesterTokenStore(),
            gate = Completer<void>(),
            client = FakePairingClient();
        store.nextWriteGate = gate;
        final model = TesterPairingController(
          provider: provider(store),
          client: client,
          now: () => pairingNow,
        );
        await model.restore();
        final pending = model.connect(fakePairingCode);
        await tester.pump();
        if (cancel) {
          model.dispose();
        } else {
          await tester.pump(const Duration(seconds: 9));
          expect(model.state, TesterPairingState.storageError);
        }
        gate.complete();
        await tester.pump();
        await pending;
        final next = controller(model.provider, FakePairingClient());
        await next.restore();
        expect(next.state, TesterPairingState.storageError);
        await expectLater(
          model.provider.accessToken(),
          throwsA(failure(TranslationFailureCode.credentialStorage)),
        );
        await next.forgetLocal();
        expect(store.values, isEmpty);
        await next.connect(fakePairingCode);
        expect(next.state, TesterPairingState.connected);
        expect(await next.provider.accessToken(), fakePairingToken);
        next.dispose();
        if (!cancel) model.dispose();
      }
    },
  );

  testWidgets(
    'expiry timer requests reconnection without refreshing or issuing a second token',
    (tester) async {
      var clock = pairingNow;
      final auth = provider(FakeTesterTokenStore(), now: () => clock),
          client = FakePairingClient();
      client.grant = PairingGrant(
        fakePairingToken,
        clock.add(const Duration(seconds: 1)),
      );
      final model = TesterPairingController(
        provider: auth,
        client: client,
        now: () => clock,
      );
      await model.restore();
      await model.connect(fakePairingCode);
      expect(model.state, TesterPairingState.connected);
      clock = clock.add(const Duration(seconds: 2));
      await tester.pump(const Duration(seconds: 2));
      expect(model.state, TesterPairingState.expired);
      expect(model.canConnect, true);
      await expectLater(
        auth.accessToken(),
        throwsA(failure(TranslationFailureCode.authenticationExpired)),
      );
      expect(client.exchanges, 1);
      model.dispose();
    },
  );

  testWidgets(
    'late native deletion after confirmed revoke cannot overlap a replacement connection',
    (tester) async {
      final store = FakeTesterTokenStore(),
          client = FakePairingClient(),
          gate = Completer<void>();
      final auth = provider(store),
          model = TesterPairingController(
            provider: auth,
            client: client,
            now: () => pairingNow,
          );
      await model.restore();
      await model.connect(fakePairingCode);
      store.nextDeleteGate = gate;
      final pending = model.disconnect();
      await tester.pump();
      await tester.pump(const Duration(seconds: 9));
      expect(model.remoteRevocationConfirmed, true);
      expect(model.state, TesterPairingState.storageError);
      await pending;
      await model.connect(fakePairingCode);
      expect(client.exchanges, 1);
      gate.complete();
      await tester.pump();
      expect(model.state, TesterPairingState.storageError);
      await model.forgetLocal();
      expect(store.values, isEmpty);
      expect(model.notice, UiMessages.pairDisconnected);
      client.grant = PairingGrant('synthetic.replacement', pairingExpiryTime);
      await model.connect(fakePairingCode);
      expect(await model.provider.accessToken(), 'synthetic.replacement');
      model.dispose();
      expect(auth.state, TesterTokenState.registered);
    },
  );
}
