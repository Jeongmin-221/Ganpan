import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'server_translation_service.dart';
import 'translation_http_contract.dart';
import 'translation_service.dart';

abstract interface class TesterTokenStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
  Future<bool> contains(String key);
}

/// No SharedPreferences/plaintext fallback. Android Keystore-backed storage.
class PlatformTesterTokenStore implements TesterTokenStore {
  static const androidOptions = AndroidOptions(
    storageNamespace: 'traversation_tester_auth',
    resetOnError: false,
  );
  final FlutterSecureStorage storage;
  const PlatformTesterTokenStore({
    this.storage = const FlutterSecureStorage(aOptions: androidOptions),
  });
  @override
  Future<String?> read(String key) => storage.read(key: key);
  @override
  Future<void> write(String key, String value) =>
      storage.write(key: key, value: value);
  @override
  Future<void> delete(String key) => storage.delete(key: key);
  @override
  Future<bool> contains(String key) => storage.containsKey(key: key);
}

enum TesterTokenState { unknown, absent, registered, rejected, storageError }

class _PendingTokenStoreCall {
  bool settled = false;
}

bool get testerTokenPlatformAvailable =>
    kDebugMode && !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

class TesterTranslationTokenProvider extends ChangeNotifier
    implements
        TranslationTokenProvider,
        RejectedTranslationTokenHandler,
        AudienceBoundTranslationTokenProvider {
  @override
  final Uri audience;
  final TesterTokenStore _store;
  final bool Function() _available;
  final String _key;
  final Duration storageTimeout;
  Future<void> _queue = Future.value();
  _PendingTokenStoreCall? _uncertain;
  bool _disposed = false, _blocked = false;
  int _revision = 0;
  TesterTokenState _state = TesterTokenState.unknown;
  TesterTokenState get state => _state;
  bool get available => !_disposed && _available();

  TesterTranslationTokenProvider({
    required this.audience,
    TesterTokenStore? store,
    bool Function()? available,
    this.storageTimeout = const Duration(seconds: 8),
  }) : _store = store ?? const PlatformTesterTokenStore(),
       _available = available ?? (() => testerTokenPlatformAvailable),
       _key =
           'traversation.tester.v1.${base64Url.encode(utf8.encode(audience.toString()))}' {
    if (TraversationServerTranslationService.validBaseUrl(
          audience.toString(),
        ) !=
        audience) {
      throw ArgumentError('A canonical HTTPS translation audience is required');
    }
  }

  void _set(TesterTokenState state) {
    _state = state;
    if (!_disposed) notifyListeners();
  }

  /// Timing out the Dart caller cannot cancel a native write/delete. Keep the
  /// actual operation tracked and quarantine this audience until it settles.
  /// Only an explicit, verified deletion can then permit registration again.
  Future<T> _storeCall<T>(Future<T> Function() call) async {
    final pending = _PendingTokenStoreCall();
    final native = Future<T>.sync(call);
    unawaited(
      native.then<void>(
        (_) => pending.settled = true,
        onError: (Object _, StackTrace _) {
          pending.settled = true;
        },
      ),
    );
    try {
      return await native.timeout(storageTimeout);
    } on TimeoutException {
      _uncertain = pending;
      _blocked = true;
      ++_revision;
      _set(TesterTokenState.storageError);
      throw const TranslationFailure(TranslationFailureCode.credentialStorage);
    }
  }

  Future<T> _serial<T>(
    Future<T> Function() task, {
    bool allowRecovery = false,
  }) {
    final run = _queue.then((_) async {
      if (!available || (_uncertain != null && !allowRecovery)) {
        throw const TranslationFailure(
          TranslationFailureCode.credentialStorage,
        );
      }
      try {
        return await task();
      } on TranslationFailure {
        rethrow;
      } catch (_) {
        _blocked = true;
        _set(TesterTokenState.storageError);
        throw const TranslationFailure(
          TranslationFailureCode.credentialStorage,
        );
      }
    });
    _queue = run.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return run;
  }

  Future<void> refresh() => _serial(() async {
    if (!_blocked) {
      _set(
        await _storeCall(() => _store.contains(_key))
            ? TesterTokenState.registered
            : TesterTokenState.absent,
      );
    }
  });

  Future<void> register(String raw) {
    final token = raw.trim();
    if (!validTesterToken(token)) {
      return Future.error(
        const TranslationFailure(TranslationFailureCode.invalidCredential),
      );
    }
    ++_revision;
    return _serial(() async {
      await _storeCall(() => _store.write(_key, token));
      _blocked = false;
      _set(TesterTokenState.registered);
    });
  }

  Future<void> delete() {
    // Stop credential reuse immediately, even if native deletion fails.
    _blocked = true;
    ++_revision;
    return _serial(() async {
      final uncertain = _uncertain;
      if (uncertain != null && !uncertain.settled) {
        throw const TranslationFailure(
          TranslationFailureCode.credentialStorage,
        );
      }
      await _storeCall(() => _store.delete(_key));
      if (uncertain != null) {
        // Do not trust late completion as success or reuse the unknown token.
        // No native call can still be running when this recovery starts.
        if (await _storeCall(() => _store.contains(_key))) {
          throw const TranslationFailure(
            TranslationFailureCode.credentialStorage,
          );
        }
        _uncertain = null;
      }
      _set(TesterTokenState.absent);
    }, allowRecovery: true);
  }

  @override
  Future<String?> accessToken() {
    final revision = _revision;
    return _serial(() async {
      if (_blocked) {
        throw const TranslationFailure(
          TranslationFailureCode.authenticationRequired,
        );
      }
      final token = await _storeCall(() => _store.read(_key));
      if (_blocked || revision != _revision) {
        throw const TranslationFailure(
          TranslationFailureCode.authenticationRequired,
        );
      }
      if (token == null) {
        _set(TesterTokenState.absent);
        throw const TranslationFailure(
          TranslationFailureCode.authenticationRequired,
        );
      }
      if (!validTesterToken(token)) {
        _blocked = true;
        _set(TesterTokenState.storageError);
        throw const TranslationFailure(
          TranslationFailureCode.credentialStorage,
        );
      }
      return token;
    });
  }

  @override
  Future<void> invalidate() {
    _blocked = true;
    ++_revision;
    return _serial(() async {
      await _storeCall(() => _store.delete(_key));
      _set(TesterTokenState.rejected);
    });
  }

  @override
  Future<void> rejectAccessToken(String? rejectedToken) => _serial(() async {
    if (await _storeCall(() => _store.read(_key)) != rejectedToken) return;
    _blocked = true;
    _set(TesterTokenState.rejected);
    await _storeCall(() => _store.delete(_key));
  });

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class RequiredTesterTranslationTokenProvider
    implements TranslationTokenProvider {
  const RequiredTesterTranslationTokenProvider();
  @override
  Future<String?> accessToken() async => throw const TranslationFailure(
    TranslationFailureCode.authenticationRequired,
  );
  @override
  Future<void> invalidate() async {}
}
