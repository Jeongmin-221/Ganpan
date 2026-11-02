import 'dart:convert';
import 'dart:io';

import 'bundle_store.dart';
import 'lab_types.dart';

class MozillaLabEngine implements LabTranslationEngine {
  final BundleStore store;
  bool? direction;
  Json metadata = {}, lastMetrics = {};
  double? loadMs, verificationMs;
  int _calls = 0;
  bool lastWarm = false;
  MozillaLabEngine(
    Directory root,
    Json manifest,
    Future<int> Function() freeBytes,
  ) : store = BundleStore(root, manifest, freeBytes);
  @override
  bool get supported => direction != null;
  String get runtime => store.manifest['runtime'] as String;
  Future<void> load(bool fromKorean) async {
    await unload();
    final watch = Stopwatch()..start();
    await store.verify();
    verificationMs = watch.elapsedMicroseconds / 1000;
    watch.reset();
    final result = await LabNative.call('mozillaLoad', {
      'direction': fromKorean ? 'ko-en' : 'en-ko',
      'manifest': jsonEncode(store.manifest),
    });
    loadMs = watch.elapsedMicroseconds / 1000;
    direction = fromKorean;
    _calls = 0;
    metadata = {
      'backend': 'Bergamot WASM / Android WebView / CPU',
      'sourceRevision': store.manifest['sourceRevision'],
      'wasmSha256': store.files.firstWhere(
        (e) => e['name'] == 'runtime/bergamot.wasm',
      )['sha256'],
      'webViewPackage': result['webViewPackage'],
      'webViewVersion': result['webViewVersion'],
      'config': result['config'],
      'direction': fromKorean ? 'ko-en' : 'en-ko',
      'memoryScope':
          'app PSS excludes WebView renderer; report renderer separately',
    };
    lastMetrics = result;
  }

  Json get modelFile {
    final pair = direction == true ? 'ko-en' : 'en-ko';
    final path = (store.manifest['directions'][pair] as Map)['model'];
    return store.files.firstWhere((e) => e['name'] == path);
  }

  @override
  Future<String> translate(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
  }) async {
    if (direction != fromKorean) {
      throw StateError('현재 방향의 Mozilla 모델을 먼저 로드해 주세요.');
    }
    lastWarm = _calls > 0;
    progress('기기 Bergamot WASM 번역 중');
    final result = await LabNative.call('mozillaTranslate', {'text': text});
    final output = (result['output'] as String).trim();
    if (output.isEmpty) throw StateError('Empty Mozilla model output');
    lastMetrics = result;
    _calls++;
    return output;
  }

  Future<void> unload() async {
    await LabNative.call('mozillaUnload');
    direction = null;
    _calls = 0;
    metadata = {};
  }
}
