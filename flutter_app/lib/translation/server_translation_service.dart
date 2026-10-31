import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../l10n/ui_messages.dart';
import 'translation_service.dart';
import 'translation_http_contract.dart';

/// A future session implementation can refresh here before returning a token.
/// It should throw authenticationExpired/authenticationRefreshFailed on failure.
/// No common secret or token persistence is supplied by this client.
abstract interface class TranslationTokenProvider {
  Future<String?> accessToken();
  Future<void> invalidate();
}

/// Optional rejection hook avoids a late rejection deleting a replacement token.
abstract interface class RejectedTranslationTokenHandler {
  Future<void> rejectAccessToken(String? rejectedToken);
}

abstract interface class AudienceBoundTranslationTokenProvider {
  Uri get audience;
}

class AnonymousTranslationTokenProvider implements TranslationTokenProvider {
  const AnonymousTranslationTokenProvider();
  @override
  Future<String?> accessToken() async => null;
  @override
  Future<void> invalidate() async {}
}

class _Operation {
  final abort = Completer<void>();
  bool get cancelled => abort.isCompleted;
  void cancel() {
    if (!cancelled) abort.complete();
  }
}

class TraversationServerTranslationService implements ManagedTranslationEngine {
  final Uri? _baseUrl;
  final http.Client _client;
  final bool _ownsClient;
  final TranslationTokenProvider tokenProvider;
  final TranslationHttpErrorPolicy errorPolicy;
  final TranslationAuthorizationPolicy authorizationPolicy;
  // Queue wait can already take 30 s. This is a total client deadline, not
  // a statement about the server's inference or queue state.
  final Duration timeout;
  _Operation? _active;
  bool _disposed = false;

  TraversationServerTranslationService({
    required String baseUrl,
    http.Client? client,
    this.tokenProvider = const AnonymousTranslationTokenProvider(),
    this.errorPolicy = const ProvisionalTranslationHttpErrorPolicy(),
    this.authorizationPolicy = const BearerTranslationAuthorization(),
    this.timeout = const Duration(seconds: 45),
  }) : _baseUrl = validBaseUrl(baseUrl),
       _client = client ?? http.Client(),
       _ownsClient = client == null;

  static Uri? validBaseUrl(String value) {
    final uri = Uri.tryParse(value.trim());
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.pathSegments.any((part) => part == '.' || part == '..')) {
      return null;
    }
    return uri.replace(
      path: uri.path.endsWith('/') ? uri.path : '${uri.path}/',
    );
  }

  @override
  bool get supported => !_disposed && _baseUrl != null;
  @override
  TranslationOrigin get origin => TranslationOrigin.server;

  @override
  Future<String> translate(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
  }) async => (await translateResult(
    text,
    fromKorean: fromKorean,
    progress: progress,
  )).translated;

  @override
  Future<TranslationResult> translateResult(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
  }) => translateLanguages(
    text,
    sourceLanguage: fromKorean ? 'ko' : 'en',
    targetLanguage: fromKorean ? 'en' : 'ko',
    progress: progress,
  );

  /// Validate directions independently of the six presentation locales.
  Future<TranslationResult> translateLanguages(
    String text, {
    required String sourceLanguage,
    required String targetLanguage,
    required void Function(String) progress,
  }) async {
    if (!((sourceLanguage == 'ko' && targetLanguage == 'en') ||
        (sourceLanguage == 'en' && targetLanguage == 'ko'))) {
      throw const TranslationFailure(
        TranslationFailureCode.unsupportedLanguage,
      );
    }
    if (!supported) {
      throw const TranslationFailure(TranslationFailureCode.notConfigured);
    }
    if (text.trim().isEmpty || text.length > 1000) {
      throw const TranslationFailure(TranslationFailureCode.rejected);
    }
    if (_active != null) {
      throw const TranslationFailure(TranslationFailureCode.busy);
    }
    final operation = _Operation();
    _active = operation;
    try {
      progress(UiMessages.serverWaiting);
      return await Future.any<TranslationResult>([
        _perform(text, sourceLanguage, targetLanguage, operation, progress),
        operation.abort.future.then<TranslationResult>(
          (_) =>
              throw const TranslationFailure(TranslationFailureCode.cancelled),
        ),
      ]).timeout(
        timeout,
        onTimeout: () {
          operation.cancel();
          throw const TranslationFailure(TranslationFailureCode.timeout);
        },
      );
    } on TranslationFailure {
      rethrow;
    } on TimeoutException {
      throw const TranslationFailure(TranslationFailureCode.timeout);
    } catch (_) {
      throw TranslationFailure(
        operation.cancelled
            ? TranslationFailureCode.cancelled
            : TranslationFailureCode.connection,
      );
    } finally {
      operation.cancel();
      if (identical(_active, operation)) _active = null;
    }
  }

  Future<TranslationResult> _perform(
    String text,
    String source,
    String target,
    _Operation operation,
    void Function(String) progress,
  ) async {
    String? token;
    try {
      final provider = tokenProvider;
      if (provider is AudienceBoundTranslationTokenProvider &&
          (provider as AudienceBoundTranslationTokenProvider).audience !=
              _baseUrl) {
        throw const TranslationFailure(
          TranslationFailureCode.authenticationRequired,
        );
      }
      token = await tokenProvider.accessToken();
    } on TranslationFailure {
      rethrow;
    } catch (_) {
      throw const TranslationFailure(
        TranslationFailureCode.authenticationRefreshFailed,
      );
    }
    if (operation.cancelled) {
      throw const TranslationFailure(TranslationFailureCode.cancelled);
    }
    final request =
        http.AbortableRequest(
            'POST',
            _baseUrl!.resolve('translate'),
            abortTrigger: operation.abort.future,
          )
          ..followRedirects = false
          ..headers['Content-Type'] = 'application/json; charset=utf-8'
          ..headers['Accept'] = 'application/json'
          ..body = jsonEncode({
            'text': text,
            'source_lang': source,
            'target_lang': target,
          });
    if (token != null) {
      request.headers.addAll(authorizationPolicy.headers(token));
    }
    progress(UiMessages.serverTranslating);
    final response = await _client.send(request);
    if (operation.cancelled) {
      _discard(response);
      throw const TranslationFailure(TranslationFailureCode.cancelled);
    }
    if (response.statusCode != 200) {
      // Close the response stream without reading/echoing an error payload.
      _discard(response);
      final failure = errorPolicy.classify(response.statusCode);
      if (failure.rejectToken) {
        try {
          final provider = tokenProvider;
          if (provider is RejectedTranslationTokenHandler) {
            await (provider as RejectedTranslationTokenHandler)
                .rejectAccessToken(token);
          } else {
            await provider.invalidate();
          }
        } on TranslationFailure {
          rethrow;
        } catch (_) {
          throw const TranslationFailure(
            TranslationFailureCode.authenticationRefreshFailed,
          );
        }
      }
      throw TranslationFailure(failure.code);
    }
    final bytes = <int>[];
    await for (final chunk in response.stream) {
      if (operation.cancelled) {
        throw const TranslationFailure(TranslationFailureCode.cancelled);
      }
      if (bytes.length + chunk.length > 64 * 1024) {
        throw const TranslationFailure(TranslationFailureCode.invalidResponse);
      }
      bytes.addAll(chunk);
    }
    try {
      final json = jsonDecode(utf8.decode(bytes));
      if (json is! Map<String, dynamic> ||
          json['translation'] is! String ||
          (json['translation'] as String).trim().isEmpty ||
          (json['translation'] as String).trim() == 'null' ||
          (json['translation'] as String).length > 10000 ||
          json['engine'] is! String ||
          (json['engine'] as String).trim().isEmpty ||
          (json['engine'] as String).length > 120 ||
          json['verified'] is! bool ||
          json['latency_ms'] is! num ||
          !(json['latency_ms'] as num).isFinite ||
          (json['latency_ms'] as num) < 0) {
        throw const FormatException();
      }
      return TranslationResult(
        text,
        (json['translation'] as String).trim(),
        source == 'ko',
        origin: TranslationOrigin.server,
        engine: json['engine'] as String,
        verified: json['verified'] as bool,
        latencyMs: json['latency_ms'] as num,
        translationSource: json['translation_source'] is String
            ? json['translation_source'] as String
            : null,
      );
    } catch (_) {
      throw const TranslationFailure(TranslationFailureCode.invalidResponse);
    }
  }

  void _discard(http.StreamedResponse response) {
    // A slow socket cleanup must not hide a known busy/auth status behind the
    // request deadline. Cleanup errors never contain a user-visible message.
    unawaited(
      response.stream
          .listen((_) {}, onError: (Object _) {})
          .cancel()
          .catchError((Object _) {}),
    );
  }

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
