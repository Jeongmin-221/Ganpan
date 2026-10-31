import 'package:flutter/foundation.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import '../l10n/ui_messages.dart';
import 'translation_messages.dart';

abstract class TranslationEngine {
  bool get supported;
  Future<String> translate(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
  });
}

/// Optional richer contract. Legacy engines and their native plugin stay intact.
abstract interface class ManagedTranslationEngine implements TranslationEngine {
  TranslationOrigin get origin;
  Future<TranslationResult> translateResult(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
  });
  void cancel();
  void dispose();
}

extension TranslationEngineKind on TranslationEngine {
  bool get isServer =>
      this is ManagedTranslationEngine &&
      (this as ManagedTranslationEngine).origin == TranslationOrigin.server;
}

enum TranslationOrigin { device, server }

enum TranslationFailureCode {
  notConfigured,
  unsupportedLanguage,
  connection,
  timeout,
  busy,
  invalidResponse,
  rejected,
  authentication,
  authenticationExpired,
  authenticationRefreshFailed,
  authenticationRequired,
  authenticationRevoked,
  credentialStorage,
  invalidCredential,
  audioPreparation,
  cancelled,
}

class TranslationFailure implements Exception {
  final TranslationFailureCode code;
  const TranslationFailure(this.code);
  // Never include tokens, request text, URLs or server response bodies.
  @override
  String toString() => 'TranslationFailure(${code.name})';
}

Future<TranslationResult> translateWithMetadata(
  TranslationEngine engine,
  String text, {
  required bool fromKorean,
  required void Function(String) progress,
}) async {
  if (engine is ManagedTranslationEngine) {
    return engine.translateResult(
      text,
      fromKorean: fromKorean,
      progress: progress,
    );
  }
  final value = await engine.translate(
    text,
    fromKorean: fromKorean,
    progress: progress,
  );
  return TranslationResult(text, value.trim(), fromKorean);
}

class DeviceTranslationEngine implements TranslationEngine {
  @override
  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  @override
  Future<String> translate(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
  }) async {
    if (!supported) throw UnsupportedError('Android only');
    final models = OnDeviceTranslatorModelManager();
    for (final language in [
      TranslateLanguage.korean,
      TranslateLanguage.english,
    ]) {
      if (!await models.isModelDownloaded(language.bcpCode)) {
        progress(
          'Downloading ${language == TranslateLanguage.korean ? 'Korean' : 'English'} model over Wi-Fi…',
        );
        if (!await models.downloadModel(language.bcpCode)) {
          throw StateError('Model download failed');
        }
      }
    }
    final translator = OnDeviceTranslator(
      sourceLanguage: fromKorean
          ? TranslateLanguage.korean
          : TranslateLanguage.english,
      targetLanguage: fromKorean
          ? TranslateLanguage.english
          : TranslateLanguage.korean,
    );
    try {
      progress('Translating on this device…');
      final textResult = (await translator.translateText(text)).trim();
      if (textResult.isEmpty || textResult == 'null') {
        throw StateError('Empty translation');
      }
      return textResult;
    } finally {
      await translator.close();
    }
  }
}

class TranslationResult {
  final String source, translated;
  final bool fromKorean;
  final TranslationOrigin origin;
  final String engine;
  final bool verified;
  final num? latencyMs;
  final String? translationSource;
  const TranslationResult(
    this.source,
    this.translated,
    this.fromKorean, {
    this.origin = TranslationOrigin.device,
    this.engine = 'ml-kit',
    this.verified = false,
    this.latencyMs,
    this.translationSource,
  });
  String get ko => fromKorean ? source : translated;
  String get en => fromKorean ? translated : source;
}

class TranslationController extends ChangeNotifier {
  final TranslationEngine engine;
  TranslationController({TranslationEngine? engine})
    : engine = engine ?? DeviceTranslationEngine();
  bool fromKorean = true, busy = false, _disposed = false;
  String status = '';
  TranslationResult? result;
  int _generation = 0;
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  void invalidate() {
    _generation++;
    if (engine is ManagedTranslationEngine) {
      (engine as ManagedTranslationEngine).cancel();
      busy = false;
    }
    result = null;
    status = '';
    _notify();
  }

  void swap() {
    fromKorean = !fromKorean;
    invalidate();
  }

  Future<void> translate(String raw) async {
    if (busy || _disposed) return;
    final text = raw.trim();
    result = null;
    if (text.isEmpty || text.length > 1000) {
      status = 'Enter 1–1000 characters.';
      _notify();
      return;
    }
    if (!engine.supported) {
      status = engine.isServer ? UiMessages.serverNotConfigured : 'Translation unavailable — requires the Android app. Web and other platforms are not supported.';
      _notify();
      return;
    }
    final id = ++_generation, direction = fromKorean;
    bool current() => !_disposed && id == _generation;
    busy = true;
    status = engine.isServer
        ? UiMessages.serverWaiting
        : 'Checking language models…';
    _notify();
    try {
      final value = await translateWithMetadata(
        engine,
        text,
        fromKorean: direction,
        progress: (message) {
          if (current()) {
            status = message;
            _notify();
          }
        },
      ).timeout(const Duration(minutes: 3));
      if (current()) {
        result = value;
        status = engine.isServer
            ? UiMessages.serverComplete
            : 'Translated on device. Machine translation may contain mistakes.';
      }
    } on TranslationFailure catch (error) {
      if (current()) status = translationFailureMessage(error.code);
    } catch (_) {
      if (current()) status = 'Translation failed. Connect to Wi-Fi, check storage and retry. No result was saved.';
    } finally {
      if (current()) {
        busy = false;
        _notify();
      } else if (engine is! ManagedTranslationEngine) {
        busy = false;
        _notify();
      }
    }
  }

  @override
  void dispose() {
    if (engine is ManagedTranslationEngine) {
      (engine as ManagedTranslationEngine).cancel();
    }
    _disposed = true;
    _generation++;
    super.dispose();
  }
}
