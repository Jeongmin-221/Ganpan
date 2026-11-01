import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'server_translation_service.dart';
import 'translation_http_contract.dart';

bool validPairingCode(String value) =>
    value.length == 8 && RegExp(r'^[0-9]{8}$').hasMatch(value);

enum PairingFailureCode {
  invalidCode,
  limited,
  unavailable,
  connection,
  timeout,
  invalidResponse,
  revocationUnconfirmed,
  cancelled,
  busy,
}

class PairingFailure implements Exception {
  final PairingFailureCode code;
  const PairingFailure(this.code);
  @override
  String toString() => 'PairingFailure(${code.name})';
}

class PairingGrant {
  final String token;
  final DateTime expiresAt;
  const PairingGrant(this.token, this.expiresAt);
  @override
  String toString() => 'PairingGrant(redacted)';
}

DateTime? pairingExpiry(Object? raw) {
  // Confirmed payload type: Unix seconds, never a locally invented 24h TTL.
  if (raw is! num || !raw.isFinite || raw <= 0 || raw > 253402300799) {
    return null;
  }
  return DateTime.fromMillisecondsSinceEpoch((raw * 1000).floor(), isUtc: true);
}

/// Replace this single adapter after the home-server wire contract is confirmed.
abstract interface class PairingWireContract {
  PairingGrant exchange(int status, List<int> body, DateTime now);
  void revoke(int status, List<int> body);
}

/// Fixture contract only: NOT VERIFIED against the home-server implementation.
class ProvisionalPairingWireContract implements PairingWireContract {
  const ProvisionalPairingWireContract();
  PairingFailure _failure(int status, {bool revoke = false}) =>
      PairingFailure(switch (status) {
        429 => PairingFailureCode.limited,
        408 || 504 => PairingFailureCode.timeout,
        503 => PairingFailureCode.unavailable,
        400 || 401 || 409 || 410 when !revoke => PairingFailureCode.invalidCode,
        _ =>
          revoke
              ? PairingFailureCode.revocationUnconfirmed
              : PairingFailureCode.unavailable,
      });
  Map<String, dynamic> _json(List<int> bytes) {
    try {
      final value = jsonDecode(utf8.decode(bytes));
      if (value is Map<String, dynamic>) return value;
    } catch (_) {
      /* Never expose the payload. */
    }
    throw const PairingFailure(PairingFailureCode.invalidResponse);
  }

  @override
  PairingGrant exchange(int status, List<int> body, DateTime now) {
    if (status != 200) throw _failure(status);
    final json = _json(body);
    final token = json['access_token'];
    final expiry = pairingExpiry(json['expires_at']);
    if (token is! String ||
        !validTesterToken(token) ||
        expiry == null ||
        !expiry.isAfter(now) ||
        (json.containsKey('token_type') && json['token_type'] != 'Bearer')) {
      throw const PairingFailure(PairingFailureCode.invalidResponse);
    }
    return PairingGrant(token, expiry);
  }

  @override
  void revoke(int status, List<int> body) {
    if (status != 200) throw _failure(status, revoke: true);
    if (_json(body)['revoked'] != true) {
      throw const PairingFailure(PairingFailureCode.revocationUnconfirmed);
    }
  }
}

abstract interface class TranslationPairingClient {
  Future<PairingGrant> exchange(String code);
  Future<void> revoke(String token);
  void cancel();
  void dispose();
}

class _PairingOperation {
  final abort = Completer<void>();
  void cancel() {
    if (!abort.isCompleted) abort.complete();
  }
}

class HttpTranslationPairingClient implements TranslationPairingClient {
  final Uri? _base;
  final http.Client _client;
  final bool _ownsClient;
  final PairingWireContract contract;
  final Duration timeout;
  final DateTime Function() now;
  _PairingOperation? _active;
  bool _disposed = false;
  HttpTranslationPairingClient({
    required String baseUrl,
    http.Client? client,
    this.contract = const ProvisionalPairingWireContract(),
    this.timeout = const Duration(seconds: 15),
    DateTime Function()? now,
  }) : _base = TraversationServerTranslationService.validBaseUrl(baseUrl),
       _client = client ?? http.Client(),
       _ownsClient = client == null,
       now = now ?? DateTime.now;

  Future<T> _request<T>(
    String path,
    Map<String, Object>? json,
    String? token,
    T Function(int, List<int>) parse,
  ) async {
    if (_disposed || _base == null) {
      throw const PairingFailure(PairingFailureCode.unavailable);
    }
    if (_active != null) throw const PairingFailure(PairingFailureCode.busy);
    final operation = _PairingOperation();
    _active = operation;
    Future<T> perform() async {
      final request =
          http.AbortableRequest(
              'POST',
              _base.resolve(path),
              abortTrigger: operation.abort.future,
            )
            ..followRedirects = false
            ..headers['Accept'] = 'application/json'
            ..headers['Content-Type'] = 'application/json; charset=utf-8';
      if (json != null) request.body = jsonEncode(json);
      if (token != null) {
        request.headers.addAll(
          const BearerTranslationAuthorization().headers(token),
        );
      }
      final response = await _client.send(request);
      final bytes = <int>[];
      await for (final chunk in response.stream) {
        if (operation.abort.isCompleted) {
          throw const PairingFailure(PairingFailureCode.cancelled);
        }
        if (bytes.length + chunk.length > 16 * 1024) {
          throw const PairingFailure(PairingFailureCode.invalidResponse);
        }
        bytes.addAll(chunk);
      }
      if (operation.abort.isCompleted) {
        throw const PairingFailure(PairingFailureCode.cancelled);
      }
      return parse(response.statusCode, bytes);
    }

    try {
      return await Future.any<T>([
        perform(),
        operation.abort.future.then<T>(
          (_) => throw const PairingFailure(PairingFailureCode.cancelled),
        ),
      ]).timeout(
        timeout,
        onTimeout: () {
          operation.cancel();
          throw const PairingFailure(PairingFailureCode.timeout);
        },
      );
    } on PairingFailure {
      rethrow;
    } catch (_) {
      throw PairingFailure(
        operation.abort.isCompleted
            ? PairingFailureCode.cancelled
            : PairingFailureCode.connection,
      );
    } finally {
      operation.cancel();
      if (identical(_active, operation)) _active = null;
    }
  }

  @override
  Future<PairingGrant> exchange(String code) {
    if (!validPairingCode(code)) {
      return Future.error(const PairingFailure(PairingFailureCode.invalidCode));
    }
    return _request(
      'pair/exchange',
      {'code': code},
      null,
      (status, bytes) => contract.exchange(status, bytes, now()),
    );
  }

  @override
  Future<void> revoke(String token) =>
      _request<void>('pair/revoke', null, token, contract.revoke);
  @override
  void cancel() {
    _active?.cancel();
    _active = null;
  }

  @override
  void dispose() {
    _disposed = true;
    cancel();
    if (_ownsClient) _client.close();
  }
}
