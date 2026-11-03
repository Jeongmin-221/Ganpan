import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:llamadart/llamadart.dart';

class HyOutput {
  final String text;
  final bool truncated;
  const HyOutput(this.text, {this.truncated = false});
}

abstract interface class HyRuntime {
  Future<void> load(String verifiedLocalPath);
  Future<HyOutput> generate(String prompt);
  void cancel();
  Future<void> dispose();
}

/// Pinned Model Lab CPU runtime, template and sampler. No system role, history,
/// source rewriting, remote ModelSource, or second inference pass.
class LlamaHyRuntime implements HyRuntime {
  LlamaEngine? _engine;
  static const templateSha256 =
      'b7491ec0e9c869dfce20f2176758099bf248d979dd05530ede99deb21698acee';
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
  @override
  Future<void> load(String verifiedLocalPath) async {
    final engine = LlamaEngine(LlamaBackend());
    _engine = engine;
    try {
      await engine.setModel(
        LlamaModel(ModelSource.path(verifiedLocalPath)),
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
      final metadata = await engine.getMetadata();
      final template = metadata['tokenizer.chat_template'];
      if (metadata['general.architecture'] != 'hunyuan-dense' ||
          template == null ||
          sha256.convert(utf8.encode(template)).toString() != templateSha256) {
        throw StateError('The pinned HY architecture/template is required.');
      }
    } catch (_) {
      _engine = null;
      await engine.dispose();
      rethrow;
    }
  }

  @override
  Future<HyOutput> generate(String prompt) async {
    final engine = _engine;
    if (engine == null) throw StateError('Model is not loaded.');
    final output = StringBuffer();
    var truncated = false;
    await for (final chunk in engine.create(
      [LlamaChatMessage.fromText(role: LlamaChatRole.user, text: prompt)],
      params: generation,
      enableThinking: false,
    )) {
      output.write(chunk.text);
      truncated |= chunk.choices.any((c) => c.finishReason == 'length');
    }
    return HyOutput(output.toString().trim(), truncated: truncated);
  }

  @override
  void cancel() => _engine?.cancelGeneration();
  @override
  Future<void> dispose() async {
    final engine = _engine;
    _engine = null;
    await engine?.dispose();
  }
}
