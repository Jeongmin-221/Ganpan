import 'dart:async';

import 'package:flutter/services.dart';

import 'hy_model_access.dart';
import 'hy_model_manager.dart';
import 'hy_runtime.dart';
import 'hy_terminology.dart';
import 'translation_service.dart';

class HyCTranslationEngine implements TerminologyTranslationEngine {
  final HyModelAccess models;
  final bool _ownsModels;
  final HyRuntime Function() runtimeFactory;
  final Future<HyTerminology> Function() terminologyLoader;
  HyCTranslationEngine({
    HyModelAccess? models,
    HyRuntime Function()? runtimeFactory,
    Future<HyTerminology> Function()? terminologyLoader,
  }) : _ownsModels = models == null,
       models = models ?? HyModelManager(),
       runtimeFactory = runtimeFactory ?? LlamaHyRuntime.new,
       terminologyLoader = terminologyLoader ?? HyTerminology.load;

  HyRuntime? _runtime;
  HyTerminology? _terminology;
  Future<void>? _idle;
  bool _busy = false, _disposed = false;
  int _releaseRequests = 0;
  int _generation = 0;
  @override
  bool get supported => models.supported && !_disposed;
  @override
  TranslationOrigin get origin => TranslationOrigin.device;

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
  }) => translateWithTerminology(
    text,
    fromKorean: fromKorean,
    progress: progress,
    confirmedSenses: const {},
  );

  @override
  Future<TranslationResult> translateWithTerminology(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
    required Set<String> confirmedSenses,
  }) async {
    if (!supported) {
      throw const TranslationFailure(
        TranslationFailureCode.unsupportedPlatform,
      );
    }
    if (_busy || _releaseRequests > 0) {
      throw const TranslationFailure(TranslationFailureCode.busy);
    }
    _busy = true;
    final done = Completer<void>();
    _idle = done.future;
    final ticket = ++_generation;
    final watch = Stopwatch()..start();
    void checkCurrent() {
      if (_disposed || ticket != _generation) {
        throw const TranslationFailure(TranslationFailureCode.cancelled);
      }
    }

    try {
      if (_runtime == null) {
        progress('Checking the existing HY-C model…');
        final path = await models.verifiedPath();
        checkCurrent();
        progress('Loading HY-C on this device…');
        final runtime = runtimeFactory();
        _runtime = runtime;
        try {
          await runtime.load(path);
        } catch (_) {
          _runtime = null;
          await runtime.dispose();
          checkCurrent();
          throw const TranslationFailure(TranslationFailureCode.modelLoad);
        }
      }
      checkCurrent();
      _terminology ??= await terminologyLoader();
      checkCurrent();
      final prompt = _terminology!.prompt(
        text,
        fromKorean: fromKorean,
        confirmedSenses: Set.unmodifiable(confirmedSenses),
      );
      progress('Translating on this device with HY-C…');
      final output = await _runtime!.generate(prompt);
      checkCurrent();
      if (output.truncated ||
          output.text.trim().isEmpty ||
          output.text == 'null') {
        throw const TranslationFailure(TranslationFailureCode.invalidResponse);
      }
      return TranslationResult(
        text,
        output.text.trim(),
        fromKorean,
        engine: 'hy-c',
        latencyMs: watch.elapsedMicroseconds / 1000,
      );
    } on PlatformException catch (error) {
      checkCurrent();
      throw TranslationFailure(switch (error.code) {
        'modelMissing' => TranslationFailureCode.modelMissing,
        'modelInvalid' => TranslationFailureCode.modelInvalid,
        'unsupported' => TranslationFailureCode.unsupportedPlatform,
        'busy' => TranslationFailureCode.busy,
        _ => TranslationFailureCode.modelLoad,
      });
    } on TranslationFailure {
      rethrow;
    } catch (_) {
      checkCurrent();
      throw const TranslationFailure(TranslationFailureCode.invalidResponse);
    } finally {
      _busy = false;
      _idle = null;
      done.complete();
    }
  }

  @override
  void cancel() {
    ++_generation;
    _runtime?.cancel();
  }

  /// Wait for in-flight native work before freeing an mmap or importing a file.
  Future<void> releaseModel() async {
    _releaseRequests++;
    cancel();
    try {
      final idle = _idle;
      if (idle != null) await idle;
      final runtime = _runtime;
      _runtime = null;
      await runtime?.dispose();
    } finally {
      _releaseRequests--;
    }
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    unawaited(releaseModel().catchError((Object _) {}));
    // The engine's own model manager (and its Play listener) ends with it.
    if (_ownsModels && models is HyModelManager) {
      (models as HyModelManager).dispose();
    }
  }
}
