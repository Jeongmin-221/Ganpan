import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'hy_model_access.dart';

/// Where the verified HY-C model file comes from. The translation engine only
/// ever sees [HyModelAccess.verifiedPath]; how the file arrived stays here.
enum HyModelSource { local, play }

enum HyModelPhase {
  checking,
  notInstalled,
  preparing,
  downloading,
  waitingForWifi,
  requiresConfirmation,
  installing,
  ready,
  failed,
  canceled,
  unsupported,
}

@immutable
class HyModelState {
  final HyModelSource source;
  final HyModelPhase phase;
  final int bytesDownloaded, totalBytes;

  /// Platform error code (Play AiPackErrorCode name or a bridge code).
  final String? error;
  const HyModelState(
    this.source,
    this.phase, {
    this.bytesDownloaded = 0,
    this.totalBytes = 0,
    this.error,
  });

  bool get ready => phase == HyModelPhase.ready;
  bool get active => const {
    HyModelPhase.preparing,
    HyModelPhase.downloading,
    HyModelPhase.waitingForWifi,
    HyModelPhase.requiresConfirmation,
    HyModelPhase.installing,
  }.contains(phase);
  double? get progress => totalBytes > 0
      ? (bytesDownloaded / totalBytes).clamp(0.0, 1.0).toDouble()
      : null;

  static HyModelState fromMap(HyModelSource source, Map<Object?, Object?> m) {
    final phase = HyModelPhase.values
        .where((p) => p.name == m['phase'])
        .firstOrNull;
    return HyModelState(
      source,
      phase ?? HyModelPhase.failed,
      bytesDownloaded: (m['bytesDownloaded'] as num?)?.toInt() ?? 0,
      totalBytes: (m['totalBytes'] as num?)?.toInt() ?? 0,
      error: phase == null ? 'unknownState' : m['error'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is HyModelState &&
      other.source == source &&
      other.phase == phase &&
      other.bytesDownloaded == bytesDownloaded &&
      other.totalBytes == totalBytes &&
      other.error == error;
  @override
  int get hashCode =>
      Object.hash(source, phase, bytesDownloaded, totalBytes, error);
}

/// One way of obtaining the model. Both providers verify size and SHA-256
/// natively before a path is handed to the engine.
abstract interface class HyModelProvider {
  HyModelSource get source;
  bool get supported;

  /// Whether this provider can be used on this install (for Play: the app
  /// was delivered by Play with the AI pack). Must be re-checked every launch.
  Future<bool> available();
  Future<HyModelState> state();
  Stream<HyModelState> get updates;
  Future<void> download();
  Future<void> cancel();
  Future<void> confirm();
  Future<String> verifiedPath();
}

/// The existing private-file model (development builds and current users).
class LocalHyModelProvider implements HyModelProvider {
  final HyModelAccess files;
  LocalHyModelProvider([HyModelAccess? files])
    : files = files ?? AndroidHyModelAccess();
  @override
  HyModelSource get source => HyModelSource.local;
  @override
  bool get supported => files.supported;
  @override
  Future<bool> available() async => supported && await files.exists();
  @override
  Future<HyModelState> state() async => HyModelState(
    source,
    !supported
        ? HyModelPhase.unsupported
        : await files.exists()
        ? HyModelPhase.ready
        : HyModelPhase.notInstalled,
  );
  @override
  Stream<HyModelState> get updates => const Stream.empty();
  @override
  Future<void> download() async {
    await files.importExisting();
  }

  @override
  Future<void> cancel() async {}
  @override
  Future<void> confirm() async {}
  @override
  Future<String> verifiedPath() => files.verifiedPath();
}

/// Google Play on-demand AI pack `hy_mt2_translation`. The pack location is
/// asked for again on every check; a cached path is never trusted.
class PlayHyModelProvider implements HyModelProvider {
  static const pack = 'hy_mt2_translation';
  static const channel = MethodChannel('traversation/hy_ai_pack');
  static const events = EventChannel('traversation/hy_ai_pack/events');
  @override
  HyModelSource get source => HyModelSource.play;
  @override
  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<Map<Object?, Object?>?> _call(String method) async {
    if (!supported) return null;
    try {
      return await channel.invokeMapMethod<Object?, Object?>(method);
    } on MissingPluginException {
      return null; // Not an Android build with the AI pack bridge.
    }
  }

  @override
  Future<bool> available() async {
    final map = await _call('state');
    return map != null && map['available'] == true;
  }

  @override
  Future<HyModelState> state() async {
    final map = await _call('state');
    if (map == null || map['available'] != true) {
      return HyModelState(
        source,
        HyModelPhase.unsupported,
        error: map?['error'] as String?,
      );
    }
    return HyModelState.fromMap(source, map);
  }

  @override
  Stream<HyModelState> get updates => supported
      ? events
            .receiveBroadcastStream()
            .map(
              (e) => HyModelState.fromMap(source, e as Map<Object?, Object?>),
            )
            .handleError(
              (Object _) {},
              test: (e) => e is MissingPluginException,
            )
      : const Stream.empty();
  @override
  Future<void> download() => _call('fetch');
  @override
  Future<void> cancel() => _call('cancel');
  @override
  Future<void> confirm() => _call('confirm');
  @override
  Future<String> verifiedPath() async {
    if (!supported) throw PlatformException(code: 'unsupported');
    final path = await channel.invokeMethod<String>('verifyModel');
    if (path == null || path.isEmpty) {
      throw PlatformException(code: 'modelMissing');
    }
    return path;
  }
}

/// Chooses a provider and tracks its download state for the UI.
///
/// Selection, re-checked at each [refresh]: an existing verified local model
/// always wins (no re-download for current users or development builds);
/// otherwise the Play AI pack when this install can use it; otherwise the
/// local import flow. The translation engine only calls [verifiedPath].
class HyModelManager extends ChangeNotifier implements HyModelAccess {
  final HyModelProvider local, play;
  HyModelManager({HyModelProvider? local, HyModelProvider? play})
    : local = local ?? LocalHyModelProvider(),
      play = play ?? PlayHyModelProvider();

  HyModelState _state = const HyModelState(
    HyModelSource.local,
    HyModelPhase.checking,
  );
  HyModelState get current => _state;
  HyModelProvider get provider =>
      _state.source == HyModelSource.play ? play : local;

  /// True when the model comes from Play and must be downloaded by the user.
  bool get downloadable => _state.source == HyModelSource.play;
  Future<HyModelState>? _refreshing;
  StreamSubscription<HyModelState>? _updates;
  bool _requesting = false, _disposed = false;

  void _set(HyModelState next) {
    if (_disposed || next == _state) return;
    _state = next;
    notifyListeners();
  }

  /// Re-reads the real state from the platform (every launch / screen visit).
  Future<HyModelState> refresh() => _refreshing ??= () async {
    try {
      final HyModelState next;
      if (await local.available()) {
        next = await local.state();
      } else if (await play.available()) {
        next = await play.state();
        _listen();
      } else {
        next = await local.state();
      }
      _set(next);
      return next;
    } catch (_) {
      final failed = HyModelState(
        _state.source,
        HyModelPhase.failed,
        error: 'stateUnavailable',
      );
      _set(failed);
      return failed;
    } finally {
      _refreshing = null;
    }
  }();

  void _listen() {
    _updates ??= play.updates.listen((update) async {
      if (_state.source != HyModelSource.play) return;
      _set(update);
    });
  }

  /// Starts (or joins) the download. Only on an explicit user action; a
  /// request already in progress is never started twice.
  Future<void> download() async {
    if (_requesting || _state.active || _state.ready) return;
    _requesting = true;
    try {
      if (downloadable) {
        _set(
          HyModelState(
            HyModelSource.play,
            HyModelPhase.preparing,
            totalBytes: _state.totalBytes,
          ),
        );
        _listen();
        await play.download();
      } else {
        await local.download();
      }
      await refresh();
    } on PlatformException catch (e) {
      _set(HyModelState(_state.source, HyModelPhase.failed, error: e.code));
    } finally {
      _requesting = false;
    }
  }

  Future<void> cancel() async {
    if (!downloadable || !_state.active) return;
    try {
      await play.cancel();
    } on PlatformException {
      // Best effort, as on Play; the next state update tells the truth.
    }
    await refresh();
  }

  /// Play's own consent dialog (mobile data / unrecognised install).
  Future<void> confirm() async {
    if (!downloadable) return;
    try {
      await play.confirm();
    } on PlatformException catch (e) {
      _set(HyModelState(_state.source, HyModelPhase.failed, error: e.code));
    }
  }

  // HyModelAccess, used by the translation engine and the model dialog.
  @override
  bool get supported => local.supported || play.supported;
  @override
  Future<bool> exists() async => (await refresh()).ready;
  @override
  Future<String> verifiedPath() async {
    final state = await refresh();
    if (!state.ready) throw PlatformException(code: 'modelMissing');
    try {
      return await provider.verifiedPath();
    } on PlatformException catch (e) {
      if (e.code == 'modelMissing' || e.code == 'modelInvalid') {
        // The file vanished or changed: treat it as not installed again.
        _set(HyModelState(_state.source, HyModelPhase.notInstalled));
      }
      rethrow;
    }
  }

  /// Development: select an existing GGUF file (the original import flow).
  @override
  Future<bool> importExisting() async {
    final local = this.local;
    final ok = local is LocalHyModelProvider
        ? await local.files.importExisting()
        : false;
    await refresh();
    return ok;
  }

  @override
  void dispose() {
    _disposed = true;
    _updates?.cancel();
    super.dispose();
  }
}
