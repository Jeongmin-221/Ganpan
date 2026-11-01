import 'dart:async';

import 'package:flutter/foundation.dart';

import '../l10n/ui_messages.dart';
import 'pairing_client.dart';
import 'tester_translation_token_provider.dart';
import 'translation_service.dart';

enum TesterPairingState {
  loading,
  disconnected,
  connecting,
  connected,
  expired,
  legacy,
  disconnecting,
  disconnectPending,
  storageError,
}

String pairingFailureMessage(Object error) {
  if (error is TranslationFailure) {
    return switch (error.code) {
      TranslationFailureCode.credentialStorage => UiMessages.pairStorageError,
      TranslationFailureCode.cancelled => UiMessages.pairCancelled,
      TranslationFailureCode.authenticationRequired ||
      TranslationFailureCode.authenticationExpired ||
      TranslationFailureCode.authenticationRevoked => UiMessages.pairExpired,
      _ => UiMessages.pairInvalidResponse,
    };
  }
  if (error is! PairingFailure) return UiMessages.pairInvalidResponse;
  return switch (error.code) {
    PairingFailureCode.invalidCode => UiMessages.pairInvalidCode,
    PairingFailureCode.limited ||
    PairingFailureCode.busy => UiMessages.pairLimited,
    PairingFailureCode.unavailable => UiMessages.pairUnavailable,
    PairingFailureCode.connection => UiMessages.pairConnectionFailed,
    PairingFailureCode.timeout => UiMessages.pairTimeout,
    PairingFailureCode.invalidResponse => UiMessages.pairInvalidResponse,
    PairingFailureCode.revocationUnconfirmed => UiMessages.pairRevokeFailed,
    PairingFailureCode.cancelled => UiMessages.pairCancelled,
  };
}

/// Owns a single dialog transaction; the application keeps the secure provider.
class TesterPairingController extends ChangeNotifier {
  final TesterTranslationTokenProvider provider;
  final TranslationPairingClient client;
  final DateTime Function() now;
  TesterPairingController({
    required this.provider,
    required this.client,
    DateTime Function()? now,
  }) : now = now ?? DateTime.now {
    provider.addListener(_providerChanged);
  }
  TesterPairingState state = TesterPairingState.loading;
  DateTime? expiresAt;
  String? error, notice;
  bool remoteRevocationConfirmed = false;
  bool _disposed = false;
  int _generation = 0;
  Timer? _expiryTimer;
  bool get busy =>
      state == TesterPairingState.loading ||
      state == TesterPairingState.connecting ||
      state == TesterPairingState.disconnecting;
  bool get canConnect =>
      !busy &&
      (state == TesterPairingState.disconnected ||
          state == TesterPairingState.expired);
  bool get canDisconnect =>
      !busy &&
      (state == TesterPairingState.connected ||
          state == TesterPairingState.legacy ||
          state == TesterPairingState.disconnectPending);
  bool get canForget =>
      !busy &&
      (state == TesterPairingState.storageError ||
          state == TesterPairingState.disconnectPending ||
          state == TesterPairingState.legacy);
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  bool _current(int id) => !_disposed && id == _generation;

  void _providerChanged() {
    if (_disposed || busy) return;
    if (provider.state == TesterTokenState.storageError) {
      state = TesterPairingState.storageError;
    } else if (provider.state == TesterTokenState.rejected ||
        provider.state == TesterTokenState.expired) {
      state = TesterPairingState.expired;
      error = UiMessages.pairExpired;
    } else {
      return;
    }
    _expiryTimer?.cancel();
    _notify();
  }

  void _apply(TesterPairingSnapshot snapshot) {
    _expiryTimer?.cancel();
    expiresAt = snapshot.expiresAt;
    state = !snapshot.hasCredential
        ? TesterPairingState.disconnected
        : snapshot.disconnectPending
        ? TesterPairingState.disconnectPending
        : snapshot.legacy
        ? TesterPairingState.legacy
        : !snapshot.expiresAt!.isAfter(now())
        ? TesterPairingState.expired
        : TesterPairingState.connected;
    if (state == TesterPairingState.connected) {
      _expiryTimer = Timer(expiresAt!.difference(now()), () {
        unawaited(restore());
      });
    }
  }

  Future<void> restore() async {
    if (_disposed || (busy && state != TesterPairingState.loading)) return;
    final id = ++_generation;
    state = TesterPairingState.loading;
    _notify();
    try {
      final snapshot = await provider.loadPairing();
      if (_current(id)) _apply(snapshot);
    } catch (failure) {
      if (_current(id)) {
        state = TesterPairingState.storageError;
        error = pairingFailureMessage(failure);
      }
    } finally {
      if (_current(id)) _notify();
    }
  }

  Future<void> connect(String code) async {
    if (_disposed || !canConnect) return;
    if (!validPairingCode(code)) {
      error = UiMessages.pairInvalidCode;
      _notify();
      return;
    }
    final id = ++_generation;
    state = TesterPairingState.connecting;
    error = notice = null;
    _notify();
    try {
      await provider.ensurePairingWritable();
      if (!_current(id)) return;
      final grant = await client.exchange(code);
      if (!_current(id)) return;
      await provider.registerPairing(
        grant.token,
        grant.expiresAt,
        commitAllowed: () => _current(id),
      );
      if (_current(id)) _apply(provider.pairing);
    } catch (failure) {
      if (_current(id)) {
        state = provider.state == TesterTokenState.storageError
            ? TesterPairingState.storageError
            : TesterPairingState.disconnected;
        error = pairingFailureMessage(failure);
      }
    } finally {
      if (_current(id)) _notify();
    }
  }

  Future<void> disconnect() async {
    if (_disposed || !canDisconnect) return;
    final id = ++_generation;
    _expiryTimer?.cancel();
    state = TesterPairingState.disconnecting;
    error = notice = null;
    remoteRevocationConfirmed = false;
    _notify();
    try {
      // Persist the local-use prohibition before sending a revocation request.
      final token = await provider.beginPairingDisconnect();
      if (!_current(id)) return;
      await client.revoke(token);
      if (!_current(id)) return;
      remoteRevocationConfirmed = true;
      final cleared = await provider.completePairingDisconnect(token);
      if (!_current(id)) return;
      _apply(provider.pairing);
      if (cleared) notice = UiMessages.pairDisconnected;
    } catch (failure) {
      if (_current(id)) {
        state = provider.state == TesterTokenState.storageError
            ? TesterPairingState.storageError
            : TesterPairingState.disconnectPending;
        error = remoteRevocationConfirmed
            ? UiMessages.pairRemoteRevokedLocalError
            : pairingFailureMessage(failure);
      }
    } finally {
      if (_current(id)) _notify();
    }
  }

  Future<void> forgetLocal() async {
    if (_disposed || !canForget) return;
    final id = ++_generation;
    state = TesterPairingState.loading;
    error = notice = null;
    _notify();
    try {
      await provider.delete();
      if (_current(id)) {
        _apply(provider.pairing);
        notice = remoteRevocationConfirmed
            ? UiMessages.pairDisconnected
            : UiMessages.pairLocalCleared;
      }
    } catch (failure) {
      if (_current(id)) {
        state = TesterPairingState.storageError;
        error = pairingFailureMessage(failure);
      }
    } finally {
      if (_current(id)) _notify();
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    ++_generation;
    _expiryTimer?.cancel();
    provider.removeListener(_providerChanged);
    client.dispose();
    super.dispose();
  }
}
