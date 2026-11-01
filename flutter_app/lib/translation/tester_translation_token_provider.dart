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

enum TesterTokenState {
  unknown,
  absent,
  registered,
  rejected,
  storageError,
  expired,
  disconnectPending,
}

/// UI-safe metadata. Tokens are never exposed through this snapshot.
class TesterPairingSnapshot {
  final bool hasCredential, legacy, disconnectPending;
  final DateTime? expiresAt;
  const TesterPairingSnapshot({
    this.hasCredential = false,
    this.legacy = false,
    this.disconnectPending = false,
    this.expiresAt,
  });
}

class _StoredTesterCredential {
  final String token;
  final DateTime? expiresAt;
  final bool pending, legacy;
  const _StoredTesterCredential(
    this.token,
    this.expiresAt, {
    this.pending = false,
    this.legacy = false,
  });
  String encode({bool? pending}) => jsonEncode({
    'v': 2,
    'token': token,
    'expires_at_ms': expiresAt?.millisecondsSinceEpoch,
    'disconnect_pending': pending ?? this.pending,
    'legacy': legacy,
  });
}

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
  final DateTime Function() _now;
  Future<void> _queue = Future.value();
  _PendingTokenStoreCall? _uncertain;
  bool _disposed = false, _blocked = false;
  int _revision = 0;
  TesterTokenState _state = TesterTokenState.unknown;
  TesterTokenState get state => _state;
  bool get available => !_disposed && _available();
  TesterPairingSnapshot _pairing = const TesterPairingSnapshot();
  TesterPairingSnapshot get pairing => _pairing;

  TesterTranslationTokenProvider({
    required this.audience,
    TesterTokenStore? store,
    bool Function()? available,
    this.storageTimeout = const Duration(seconds: 8),
    DateTime Function()? now,
  }) : _store = store ?? const PlatformTesterTokenStore(),
       _now = now ?? DateTime.now,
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
    if (state == TesterTokenState.absent ||
        state == TesterTokenState.rejected) {
      _pairing = const TesterPairingSnapshot();
    }
    if (!_disposed) notifyListeners();
  }

  _StoredTesterCredential? _decode(String? raw) {
    if (raw == null) return null;
    if (!raw.startsWith('{')) {
      if (!validTesterToken(raw)) throw const FormatException();
      return _StoredTesterCredential(raw, null, legacy: true);
    }
    final value = jsonDecode(raw);
    if (value is! Map<String, dynamic> ||
        value['v'] != 2 ||
        value['token'] is! String ||
        !validTesterToken(value['token']) ||
        value['disconnect_pending'] is! bool ||
        value['legacy'] is! bool) {
      throw const FormatException();
    }
    final ms = value['expires_at_ms'];
    if (ms != null && (ms is! int || ms <= 0 || ms > 253402300799999)) {
      throw const FormatException();
    }
    if (ms == null && value['legacy'] != true) throw const FormatException();
    return _StoredTesterCredential(
      value['token'],
      ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true),
      pending: value['disconnect_pending'],
      legacy: value['legacy'],
    );
  }

  void _publish(_StoredTesterCredential credential) {
    _pairing = TesterPairingSnapshot(
      hasCredential: true,
      legacy: credential.legacy,
      disconnectPending: credential.pending,
      expiresAt: credential.expiresAt,
    );
    final expired =
        credential.expiresAt != null && !credential.expiresAt!.isAfter(_now());
    _blocked = credential.pending || expired;
    _set(
      credential.pending
          ? TesterTokenState.disconnectPending
          : expired
          ? TesterTokenState.expired
          : TesterTokenState.registered,
    );
  }

  Future<TesterPairingSnapshot> loadPairing() => _serial(() async {
    if (_state == TesterTokenState.storageError) {
      throw const TranslationFailure(TranslationFailureCode.credentialStorage);
    }
    final record = _decode(await _storeCall(() => _store.read(_key)));
    if (record == null) {
      _set(TesterTokenState.absent);
    } else {
      _publish(record);
    }
    return _pairing;
  });

  Future<void> ensurePairingWritable() => _serial(() async {
    if (_state == TesterTokenState.storageError || _pairing.disconnectPending) {
      throw const TranslationFailure(TranslationFailureCode.credentialStorage);
    }
  });

  Future<void> registerPairing(
    String token,
    DateTime expiresAt, {
    required bool Function() commitAllowed,
  }) {
    if (!validTesterToken(token) || !expiresAt.isAfter(_now())) {
      return Future.error(
        const TranslationFailure(TranslationFailureCode.invalidCredential),
      );
    }
    final revision = ++_revision;
    final record = _StoredTesterCredential(token, expiresAt.toUtc());
    return _serial(() async {
      if (!commitAllowed() || _pairing.disconnectPending) {
        throw const TranslationFailure(TranslationFailureCode.cancelled);
      }
      await _storeCall(() => _store.write(_key, record.encode()));
      if (revision != _revision || !commitAllowed()) {
        // A dismissed exchange may have reached the native store. Do not let
        // its late completion activate a credential or overlap a new write.
        _blocked = true;
        _uncertain = _PendingTokenStoreCall()..settled = true;
        _set(TesterTokenState.storageError);
        throw const TranslationFailure(TranslationFailureCode.cancelled);
      }
      _publish(record);
    });
  }

  Future<String> beginPairingDisconnect() {
    _blocked = true;
    ++_revision;
    return _serial(() async {
      final record = _decode(await _storeCall(() => _store.read(_key)));
      if (record == null) {
        throw const TranslationFailure(
          TranslationFailureCode.authenticationRequired,
        );
      }
      if (!record.pending) {
        await _storeCall(
          () => _store.write(_key, record.encode(pending: true)),
        );
      }
      _publish(
        _StoredTesterCredential(
          record.token,
          record.expiresAt,
          pending: true,
          legacy: record.legacy,
        ),
      );
      return record.token;
    });
  }

  Future<bool> completePairingDisconnect(String revokedToken) =>
      _serial(() async {
        final record = _decode(await _storeCall(() => _store.read(_key)));
        if (record == null) {
          _set(TesterTokenState.absent);
          return true;
        }
        if (record.token != revokedToken) return false;
        await _storeCall(() => _store.delete(_key));
        if (await _storeCall(() => _store.contains(_key))) {
          throw const FormatException();
        }
        _blocked = true;
        _set(TesterTokenState.absent);
        return true;
      });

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

  /// Legacy import retained for compatibility; never exposed by the pairing UI.
  Future<void> register(String raw) {
    if (_pairing.disconnectPending) {
      return Future.error(
        const TranslationFailure(TranslationFailureCode.authenticationRequired),
      );
    }
    final token = raw.trim();
    if (!validTesterToken(token)) {
      return Future.error(
        const TranslationFailure(TranslationFailureCode.invalidCredential),
      );
    }
    ++_revision;
    return _serial(() async {
      await _storeCall(() => _store.write(_key, token));
      _publish(_StoredTesterCredential(token, null, legacy: true));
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
      // Verify deletion, including when a timed-out native call completed late.
      if (await _storeCall(() => _store.contains(_key))) {
        throw const FormatException();
      }
      _uncertain = null;
      _set(TesterTokenState.absent);
    }, allowRecovery: true);
  }

  @override
  Future<String?> accessToken() {
    final revision = _revision;
    return _serial(() async {
      if (_blocked) {
        throw TranslationFailure(
          _state == TesterTokenState.expired
              ? TranslationFailureCode.authenticationExpired
              : TranslationFailureCode.authenticationRequired,
        );
      }
      final record = _decode(await _storeCall(() => _store.read(_key)));
      if (_blocked || revision != _revision) {
        throw const TranslationFailure(
          TranslationFailureCode.authenticationRequired,
        );
      }
      if (record == null) {
        _set(TesterTokenState.absent);
        throw const TranslationFailure(
          TranslationFailureCode.authenticationRequired,
        );
      }
      _publish(record);
      if (record.pending) {
        throw const TranslationFailure(
          TranslationFailureCode.authenticationRequired,
        );
      }
      if (_state == TesterTokenState.expired) {
        throw const TranslationFailure(
          TranslationFailureCode.authenticationExpired,
        );
      }
      return record.token;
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
    if (_decode(await _storeCall(() => _store.read(_key)))?.token !=
        rejectedToken) {
      return;
    }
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
