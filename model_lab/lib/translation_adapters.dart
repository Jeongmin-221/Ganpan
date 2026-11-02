import 'dart:convert';

import 'package:crypto/crypto.dart' as crypto;

import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:llamadart/llamadart.dart';

import 'lab_types.dart';

/// Uses Traversation's translate/fromKorean/progress call shape in an isolated
/// Lab port. It is not injected into the production service selector.
class MlKitLabEngine implements LabTranslationEngine {
  OnDeviceTranslator? _translator;
  bool? _direction;
  int _calls = 0;
  bool lastWarm = false;
  final manager = OnDeviceTranslatorModelManager();
  @override
  bool get supported => true; // The Lab entry point separately requires Android debug.
  Future<bool> prepared() async {
    for (final language in [
      TranslateLanguage.korean,
      TranslateLanguage.english,
    ]) {
      if (!await manager.isModelDownloaded(language.bcpCode)) return false;
    }
    return true;
  }

  Future<void> prepare(void Function(String) progress) async {
    for (final language in [
      TranslateLanguage.korean,
      TranslateLanguage.english,
    ]) {
      if (!await manager.isModelDownloaded(language.bcpCode)) {
        progress(
          'ML Kit ${language.bcpCode} 언어팩 준비 중 · SDK는 바이트 진행률을 제공하지 않습니다.',
        );
        if (!await manager.downloadModel(
          language.bcpCode,
          isWifiRequired: true,
        )) {
          throw StateError('ML Kit language-pack preparation failed.');
        }
      }
    }
  }

  @override
  Future<String> translate(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
  }) async {
    // A run button never starts an implicit network download.
    if (!await prepared()) throw StateError('먼저 ML Kit 언어팩 준비를 눌러 주세요.');
    if (_translator == null || _direction != fromKorean) {
      await unload();
      _translator = OnDeviceTranslator(
        sourceLanguage: fromKorean
            ? TranslateLanguage.korean
            : TranslateLanguage.english,
        targetLanguage: fromKorean
            ? TranslateLanguage.english
            : TranslateLanguage.korean,
      );
      _direction = fromKorean;
    }
    lastWarm = _calls > 0;
    progress('기기 ML Kit 번역 중');
    final output = (await _translator!.translateText(text)).trim();
    if (output.isEmpty || output == 'null') {
      throw StateError('Empty model output');
    }
    _calls++;
    return output;
  }

  Future<void> unload() async {
    final translator = _translator;
    _translator = null;
    _direction = null;
    _calls = 0;
    if (translator != null) await translator.close();
  }
}

enum GgufFamily { hyMt2, translateGemma }

class GgufLabEngine implements LabTranslationEngine {
  final GgufFamily family;
  GgufLabEngine(this.family);
  bool get isGemma => family == GgufFamily.translateGemma;
  LlamaEngine? _engine;
  bool get loaded => _engine?.isReady == true;
  Json metadata = {};
  Json lastMetrics = {};
  String lastRawOutput = '';
  int _calls = 0;
  bool lastWarm = false;
  static const runtime =
      'llamadart 0.17.4 / native v0.8.0-1 / llama.cpp 8642541b255bfb5dc39cd351a178be09013a55d6';
  static const generation = GenerationParams(
    maxTokens: 256,
    temp: .7,
    topK: 20,
    topP: .6,
    penalty: 1.05,
    seed: 42,
    streamBatchTokenThreshold: 1,
    streamBatchByteThreshold: 1,
  );
  static const gemmaGeneration = GenerationParams(
    maxTokens: 256,
    temp: 0,
    topK: 1,
    topP: 1,
    penalty: 1,
    seed: 42,
    streamBatchTokenThreshold: 1,
    streamBatchByteThreshold: 1,
  );
  @override
  bool get supported => loaded;
  Future<void> load(String path) async {
    if (loaded) return;
    final engine = LlamaEngine(LlamaBackend());
    _engine = engine;
    try {
      await engine.setModel(
        LlamaModel(ModelSource.path(path)),
        params: const ModelParams(
          contextSize: 2048,
          device: ComputeDevice.cpu,
          gpuLayers: 0,
          numberOfThreads: 4,
          numberOfThreadsBatch: 4,
          batchSize: 128,
          microBatchSize: 64,
          useMmap: true,
        ),
      );
      final remote = await engine.getMetadata();
      final template = remote['tokenizer.chat_template'];
      if (remote['general.architecture'] !=
              (isGemma ? 'gemma3' : 'hunyuan-dense') ||
          template == null ||
          template.isEmpty) {
        throw StateError(
          'Expected ${isGemma ? 'Gemma 3' : 'Hunyuan Dense'} architecture and embedded chat template are missing.',
        );
      }
      metadata = {
        'family': family.name,
        'architecture': remote['general.architecture'],
        'templateSha256': crypto.sha256
            .convert(utf8.encode(template))
            .toString(),
        'backend': await engine.getBackendName(),
        'runtime': runtime,
        'context': 2048,
        'threads': 4,
        'gpuLayers': 0,
        'seed': 42,
        'temperature': isGemma ? 0 : .7,
        'topP': isGemma ? 1 : .6,
        'topK': isGemma ? 1 : 20,
        'repetitionPenalty': isGemma ? 1 : 1.05,
        'maxTokens': 256,
        'thinking': false,
        'condition': isGemma
            ? 'TranslateGemma embedded template plus source_lang_code/target_lang_code kwargs; raw source text; greedy; text only'
            : 'official translation instruction; embedded template; bounded output; no conversation history',
      };
      _calls = 0;
    } catch (_) {
      await engine.dispose();
      _engine = null;
      rethrow;
    }
  }

  @override
  Future<String> translate(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
    String? promptOverride,
  }) async {
    final engine = _engine;
    if (engine == null || !loaded) throw StateError('먼저 검증된 모델을 로드해 주세요.');
    final watch = Stopwatch()..start();
    double? firstTextMs;
    final buffer = StringBuffer();
    String? reason;
    Json? usage;
    var lastUiMs = -100;
    lastWarm = _calls > 0;
    lastMetrics = {};
    lastRawOutput = '';
    await for (final chunk in engine.create(
      [
        LlamaChatMessage.fromText(
          role: LlamaChatRole.user,
          text:
              promptOverride ??
              (isGemma ? text : hyMt2Prompt(text, fromKorean)),
        ),
      ],
      params: isGemma ? gemmaGeneration : generation,
      chatTemplateKwargs: isGemma
          ? {
              'source_lang_code': fromKorean ? 'ko' : 'en',
              'target_lang_code': fromKorean ? 'en' : 'ko',
            }
          : null,
      enableThinking: false,
    )) {
      if (chunk.text.isNotEmpty) {
        firstTextMs ??= watch.elapsedMicroseconds / 1000;
        buffer.write(chunk.text);
        lastRawOutput = buffer.toString();
        if (watch.elapsedMilliseconds - lastUiMs > 80) {
          progress(buffer.toString());
          lastUiMs = watch.elapsedMilliseconds;
        }
      }
      for (final choice in chunk.choices) {
        reason = choice.finishReason ?? reason;
      }
      if (chunk.usage != null) usage = chunk.usage!.toJson();
    }
    lastMetrics = {
      'firstTextChunkMs': firstTextMs,
      'finishReason': reason,
      'usage': usage,
    };
    lastRawOutput = buffer.toString().trim();
    if (reason == 'length') {
      throw StateError('출력 한도에 도달했습니다. 잘린 번역은 성공으로 기록하지 않습니다.');
    }
    final output = buffer.toString().trim();
    if (output.isEmpty) throw StateError('Empty model output');
    _calls++;
    return output;
  }

  void cancel() => _engine?.cancelGeneration();
  Future<void> unload() async {
    final engine = _engine;
    _engine = null;
    _calls = 0;
    metadata = {};
    if (engine != null) await engine.dispose();
  }
}
