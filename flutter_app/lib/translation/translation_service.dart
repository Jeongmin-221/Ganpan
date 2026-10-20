import 'package:flutter/foundation.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

abstract class TranslationEngine {
  bool get supported;
  Future<String> translate(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
  });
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
  const TranslationResult(this.source, this.translated, this.fromKorean);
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
      status = 'Translation unavailable — requires the Android app. Web and other platforms are not supported.';
      _notify();
      return;
    }
    final id = ++_generation, direction = fromKorean;
    bool current() => !_disposed && id == _generation;
    busy = true;
    status = 'Checking language models…';
    _notify();
    try {
      final value = await engine
          .translate(
            text,
            fromKorean: direction,
            progress: (message) {
              if (current()) {
                status = message;
                _notify();
              }
            },
          )
          .timeout(const Duration(minutes: 3));
      if (current()) {
        result = TranslationResult(text, value, direction);
        status =
            'Translated on device. Machine translation may contain mistakes.';
      }
    } catch (_) {
      if (current()) status = 'Translation failed. Connect to Wi-Fi, check storage and retry. No result was saved.';
    } finally {
      busy = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    super.dispose();
  }
}
