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
  Future<void> _queue = Future.value();
  bool _disposed = false, _blocked = false;
  int _revision = 0;
  TesterTokenState _state = TesterTokenState.unknown;
  TesterTokenState get state => _state;
  bool get available => !_disposed && _available();

  TesterTranslationTokenProvider({
    required this.audience,
    TesterTokenStore? store,
    bool Function()? available,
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

  Future<T> _serial<T>(Future<T> Function() task) {
    final run = _queue.then((_) async {
      if (!available) {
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
        await _store.contains(_key)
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
      await _store.write(_key, token);
      _blocked = false;
      _set(TesterTokenState.registered);
    });
  }

  Future<void> delete() {
    // Stop credential reuse immediately, even if native deletion fails.
    _blocked = true;
    ++_revision;
    return _serial(() async {
      await _store.delete(_key);
      _set(TesterTokenState.absent);
    });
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
      final token = await _store.read(_key);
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
      await _store.delete(_key);
      _set(TesterTokenState.rejected);
    });
  }

  @override
  Future<void> rejectAccessToken(String? rejectedToken) => _serial(() async {
    if (await _store.read(_key) != rejectedToken) return;
    _blocked = true;
    _set(TesterTokenState.rejected);
    await _store.delete(_key);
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
