import 'dart:async';

import 'package:flutter/foundation.dart';

import 'hy_c_translation_engine.dart';
import 'translation_messages.dart';

abstract class TranslationEngine {
  bool get supported;
  Future<String> translate(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
  });
}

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

abstract interface class TerminologyTranslationEngine
    implements ManagedTranslationEngine {
  Future<TranslationResult> translateWithTerminology(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
    required Set<String> confirmedSenses,
  });
}

enum TranslationOrigin { device }

enum TranslationFailureCode {
  unsupportedPlatform,
  unsupportedLanguage,
  modelMissing,
  modelInvalid,
  modelLoad,
  timeout,
  busy,
  invalidResponse,
  audioPreparation,
  cancelled,
}

class TranslationFailure implements Exception {
  final TranslationFailureCode code;
  const TranslationFailure(this.code);
  @override
  String toString() => 'TranslationFailure(${code.name})';
}

Future<TranslationResult> translateWithMetadata(
  TranslationEngine engine,
  String text, {
  required bool fromKorean,
  required void Function(String) progress,
  Set<String> confirmedSenses = const {},
}) async {
  if (engine is TerminologyTranslationEngine) {
    return engine.translateWithTerminology(
      text,
      fromKorean: fromKorean,
      progress: progress,
      confirmedSenses: Set.unmodifiable(confirmedSenses),
    );
  }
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

class TranslationResult {
  final String source, translated;
  final bool fromKorean;
  final TranslationOrigin origin;
  final String engine;
  final bool verified;
  final num? latencyMs;
  const TranslationResult(
    this.source,
    this.translated,
    this.fromKorean, {
    this.origin = TranslationOrigin.device,
    this.engine = 'hy-c',
    this.verified = false,
    this.latencyMs,
  });
  String get ko => fromKorean ? source : translated;
  String get en => fromKorean ? translated : source;
}

class TranslationController extends ChangeNotifier {
  final TranslationEngine engine;
  final bool _ownsEngine;
  TranslationController({TranslationEngine? engine})
    : engine = engine ?? HyCTranslationEngine(),
      _ownsEngine = engine == null;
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
      status = translationFailureMessage(
        TranslationFailureCode.unsupportedPlatform,
      );
      _notify();
      return;
    }
    final id = ++_generation, direction = fromKorean;
    bool current() => !_disposed && id == _generation;
    busy = true;
    status = 'Checking the existing HY-C model…';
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
        status =
            'Translated on device. Machine translation may contain mistakes.';
      }
    } on TimeoutException {
      if (engine is ManagedTranslationEngine) {
        (engine as ManagedTranslationEngine).cancel();
      }
      if (current()) {
        status = translationFailureMessage(TranslationFailureCode.timeout);
      }
    } on TranslationFailure catch (error) {
      if (current()) status = translationFailureMessage(error.code);
    } catch (_) {
      if (current()) {
        status = translationFailureMessage(
          TranslationFailureCode.invalidResponse,
        );
      }
    } finally {
      if (current() || engine is! ManagedTranslationEngine) {
        busy = false;
        _notify();
      }
    }
  }

  @override
  void dispose() {
    if (engine is ManagedTranslationEngine) {
      final managed = engine as ManagedTranslationEngine;
      managed.cancel();
      if (_ownsEngine) managed.dispose();
    }
    _disposed = true;
    _generation++;
    super.dispose();
  }
}
