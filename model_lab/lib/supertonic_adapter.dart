import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:sherpa_onnx/sherpa_onnx.dart' as sherpa;

import 'bundle_store.dart';
import 'lab_types.dart';

/// One persistent worker owns the model and all FFI pointers. No inference on UI isolate.
class SupertonicLabEngine {
  final BundleStore store;
  ReceivePort? _port;
  SendPort? _commands;
  Isolate? _worker;
  Completer<Json>? _pending;
  bool loaded = false;
  Json metadata = {};
  int speakers = 0;
  int _calls = 0;
  bool lastWarm = false;
  double? loadMs, verificationMs;
  Future<void>? _unloading;
  SupertonicLabEngine(
    Directory root,
    Json manifest,
    Future<int> Function() freeBytes,
  ) : store = BundleStore(root, manifest, freeBytes);
  Future<Json> load() async {
    if (loaded) return metadata;
    await unload();
    final watch = Stopwatch()..start();
    await store.verify();
    verificationMs = watch.elapsedMicroseconds / 1000;
    watch.reset();
    final ready = Completer<Json>();
    _pending = ready;
    _port = ReceivePort();
    _port!.listen((dynamic value) {
      if (value is SendPort) {
        _commands = value;
        return;
      }
      final data = value is List
          ? <String, dynamic>{'error': value.join('\n')}
          : Json.from(value as Map);
      final pending = _pending;
      _pending = null;
      if (data['error'] != null) {
        pending?.completeError(StateError(data['error'] as String));
      } else {
        pending?.complete(data);
      }
    });
    _worker = await Isolate.spawn(
      _supertonicWorker,
      [_port!.sendPort, store.root.path, store.manifest['sampleRate']],
      onError: _port!.sendPort,
      debugName: 'ModelLab-Supertonic',
    );
    try {
      final data = await ready.future.timeout(const Duration(seconds: 90));
      loadMs = watch.elapsedMicroseconds / 1000;
      speakers = data['speakers'] as int;
      if (speakers != store.manifest['speakers'] ||
          data['sampleRate'] != store.manifest['sampleRate']) {
        throw StateError('Unexpected Supertonic model metadata: $data');
      }
      loaded = true;
      _calls = 0;
      metadata = {
        ...data,
        'runtime': store.manifest['runtime'],
        'modelRevision': store.manifest['revision'],
        'numThreads': 2,
        'numSteps': 8,
        'provider': 'cpu',
        'language': 'ko',
      };
      return metadata;
    } catch (_) {
      await unload();
      rethrow;
    }
  }

  Future<Json> generate(
    String text,
    int speaker,
    double rate,
    String path,
  ) async {
    if (!loaded || _commands == null || _pending != null) {
      throw StateError('Supertonic is not ready');
    }
    final request = Completer<Json>();
    lastWarm = _calls > 0;
    _pending = request;
    _commands!.send({
      'action': 'generate',
      'text': text,
      'speaker': speaker,
      'rate': rate,
      'path': path,
    });
    final data = await request.future.timeout(const Duration(seconds: 90));
    _calls++;
    return data;
  }

  Future<void> unload() => _unloading ??= _unload().whenComplete(() {
    _unloading = null;
  });
  Future<void> _unload() async {
    loaded = false;
    metadata = {};
    speakers = 0;
    if (_pending != null) {
      // A synchronous native generation cannot be preempted by a Dart port message.
      // Wait for native cleanup; the controller retains its busy gate meanwhile.
      try {
        await _pending!.future.timeout(const Duration(seconds: 95));
      } catch (_) {}
    }
    if (_commands != null) {
      final done = Completer<Json>();
      _pending = done;
      _commands!.send({'action': 'free'});
      try {
        await done.future.timeout(const Duration(seconds: 10));
      } catch (_) {}
    }
    _worker?.kill(priority: Isolate.immediate);
    _worker = null;
    _commands = null;
    _port?.close();
    _port = null;
    _pending = null;
  }
}

void _supertonicWorker(List<dynamic> initial) {
  final parent = initial[0] as SendPort, root = initial[1] as String;
  final expectedSampleRate = initial[2] as int;
  sherpa.OfflineTts? model;
  try {
    sherpa.initBindings();
    final watch = Stopwatch()..start();
    model = sherpa.OfflineTts(
      sherpa.OfflineTtsConfig(
        model: sherpa.OfflineTtsModelConfig(
          supertonic: sherpa.OfflineTtsSupertonicModelConfig(
            durationPredictor: '$root/duration_predictor.int8.onnx',
            textEncoder: '$root/text_encoder.int8.onnx',
            vectorEstimator: '$root/vector_estimator.int8.onnx',
            vocoder: '$root/vocoder.int8.onnx',
            ttsJson: '$root/tts.json',
            unicodeIndexer: '$root/unicode_indexer.bin',
            voiceStyle: '$root/voice.bin',
          ),
          numThreads: 2,
          debug: false,
          provider: 'cpu',
        ),
        maxNumSentences: 1,
      ),
    );
    final commands = ReceivePort();
    parent.send(commands.sendPort);
    parent.send({
      'speakers': model.numSpeakers,
      'sampleRate': model.sampleRate,
      'nativeLoadMs': watch.elapsedMicroseconds / 1000,
      'nativeVersion': sherpa.getVersion(),
      'nativeGitSha1': sherpa.getGitSha1(),
    });
    commands.listen((dynamic value) {
      final args = Json.from(value as Map);
      if (args['action'] == 'free') {
        model?.free();
        model = null;
        parent.send({'released': true});
        commands.close();
        return;
      }
      try {
        final watch = Stopwatch()..start();
        double? firstAudio;
        final audio = model!.generateWithConfig(
          text: args['text'] as String,
          config: sherpa.OfflineTtsGenerationConfig(
            sid: args['speaker'] as int,
            speed: args['rate'] as double,
            numSteps: 8,
            extra: const {'lang': 'ko'},
          ),
          onProgress: (samples, progress) {
            if (samples.isNotEmpty) {
              firstAudio ??= watch.elapsedMicroseconds / 1000;
            }
            return 1;
          },
        );
        final synthesis = watch.elapsedMicroseconds / 1000;
        if (audio.samples.isEmpty || audio.sampleRate != expectedSampleRate) {
          throw StateError('No valid Supertonic audio');
        }
        final path = args['path'] as String;
        File(path).parent.createSync(recursive: true);
        if (!sherpa.writeWave(
          filename: path,
          samples: audio.samples,
          sampleRate: audio.sampleRate,
        )) {
          throw StateError('WAV write failed');
        }
        parent.send({
          'audioPath': path,
          'nativeOperationMs': watch.elapsedMicroseconds / 1000,
          'synthesisMs': synthesis,
          'firstAudioCallbackMs': firstAudio,
          'firstAudioScope':
              'sherpa generation callback; not audible first sound',
          'audibleFirstSoundMs': null,
          'machineGenerated': true,
          'sampleRate': audio.sampleRate,
          'audioSeconds': audio.samples.length / audio.sampleRate,
          'wavWriteMs': watch.elapsedMicroseconds / 1000 - synthesis,
        });
      } catch (error) {
        parent.send({'error': '$error'});
      }
    });
  } catch (error) {
    model?.free();
    parent.send({'error': '$error'});
  }
}
