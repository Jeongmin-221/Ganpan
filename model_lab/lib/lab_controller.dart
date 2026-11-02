import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'lab_types.dart';
import 'model_store.dart';
import 'translation_adapters.dart';
import 'mozilla_adapter.dart';
import 'supertonic_adapter.dart';
import 'optimization_suite.dart';

class LabController extends ChangeNotifier {
  List<Candidate> candidates = [];
  List<Json> translationCorpus = [], speechCorpus = [];
  Json device = {};
  ModelStore? models;
  ResultJournal? journal;
  ResultJournal? optimizationJournal;
  OptimizationSuite? optimizationSuite;
  String optimizationPreview = '';
  List<Json> get optimizationResults =>
      optimizationJournal?.rows.reversed.toList() ?? [];
  final mlkit = MlKitLabEngine();
  final hy = GgufLabEngine(GgufFamily.hyMt2);
  final gemma = GgufLabEngine(GgufFamily.translateGemma);
  bool gemmaPresent = false;
  MozillaLabEngine? mozilla;
  bool mozillaPresent = false;
  SupertonicLabEngine? supertonic;
  bool supertonicPresent = false;
  String selectedTranslation = 'mlkit', selectedSpeech = 'google-tts';
  String status = '휴대폰 실행·품질 검증 전입니다.', preview = '';
  String? voice, latestAudio;
  List<Json> engines = [], voices = [];
  Json speechPreparation = {};
  bool initialized = false,
      busy = false,
      modelPresent = false,
      mlPrepared = false;
  bool _cancelled = false, _releaseWhenIdle = false, _disposed = false;
  double? downloadProgress;
  double? _modelLoadMs, _verifyMs;
  bool get hyLoaded => hy.loaded;
  Candidate get translator =>
      candidates.firstWhere((c) => c.id == selectedTranslation);
  Candidate get speechCandidate =>
      candidates.firstWhere((c) => c.id == selectedSpeech);
  List<Json> get history =>
      journal?.rows
          .where((r) => r['kind'] != 'assessment')
          .toList()
          .reversed
          .toList() ??
      [];
  void refresh() {
    if (!_disposed) notifyListeners();
  }

  Future<void> initialize() async {
    if (busy || initialized) return;
    busy = true;
    refresh();
    try {
      final catalog =
          jsonDecode(await rootBundle.loadString('assets/catalog.json')) as Map;
      candidates = (catalog['candidates'] as List)
          .map((c) => Candidate(Json.from(c as Map)))
          .toList();
      final corpus =
          jsonDecode(await rootBundle.loadString('assets/corpus.json')) as Map;
      translationCorpus = (corpus['translations'] as List)
          .map((r) => Json.from(r as Map))
          .toList();
      speechCorpus = (corpus['speech'] as List)
          .map((r) => Json.from(r as Map))
          .toList();
      final storage = await LabNative.call('storage');
      device = Json.from(storage['device'] as Map);
      final root = Directory(storage['directory'] as String);
      journal = ResultJournal(root);
      await journal!.open();
      optimizationSuite = await OptimizationSuite.load();
      optimizationJournal = ResultJournal(
        Directory('${root.path}/${optimizationSuite!.id}'),
      );
      await optimizationJournal!.open();
      models = ModelStore(
        Directory('${root.path}/models'),
        () async => (await LabNative.call('storage'))['freeBytes'] as int,
      );
      mozilla = MozillaLabEngine(
        Directory('${root.path}/bundles/mozilla'),
        Json.from(
          jsonDecode(await rootBundle.loadString('assets/mozilla-bundle.json'))
              as Map,
        ),
        () async => (await LabNative.call('storage'))['freeBytes'] as int,
      );
      mozillaPresent = await mozilla!.store.present();
      supertonic = SupertonicLabEngine(
        Directory('${root.path}/bundles/supertonic3'),
        Json.from(
          jsonDecode(
            await rootBundle.loadString('assets/supertonic-bundle.json'),
          ) as Map,
        ),
        () async => (await LabNative.call('storage'))['freeBytes'] as int,
      );
      supertonicPresent = await supertonic!.store.present();
      // A corrupt/truncated managed file must still be deletable in the UI.
      modelPresent = await models!.file(_hyArtifact).exists();
      gemmaPresent = await models!.file(_gemmaArtifact).exists();
      mlPrepared = await mlkit.prepared();
      engines = ((await LabNative.call('engines'))['engines'] as List)
          .map((r) => Json.from(r as Map))
          .toList();
      initialized = true;
      status = history.isEmpty
          ? '기기 준비 완료 · 모델과 문장을 선택하세요.'
          : '실제 실행 기록 ${history.length}개를 불러왔습니다. 품질 평가는 별도입니다.';
    } catch (error) {
      status = '초기화 실패: $error';
    }
    busy = false;
    refresh();
  }

  Artifact get _hyArtifact =>
      candidates.firstWhere((c) => c.id == 'hy-mt2-q4').artifact!;

  Artifact get _gemmaArtifact =>
      candidates.firstWhere((c) => c.id == 'translategemma').artifact!;

  Future<void> selectTranslation(String id) async {
    if (busy) return;
    await perform('이전 번역 엔진 해제', () async {
      await hy.unload();
      await gemma.unload();
      await mozilla?.unload();
      await supertonic?.unload();
      await mlkit.unload();
      await LabNative.call('releaseSpeech');
      voices = [];
      voice = null;
      _modelLoadMs = null;
      _verifyMs = null;
      selectedTranslation = id;
      preview = '';
      status = candidates.firstWhere((c) => c.id == id).enabled
          ? '코드 연결 · 실제 모델 실행 검증 전'
          : '실행 미구현 · 후보 설명을 확인하세요.';
    });
  }

  Future<void> selectSpeech(String id) async {
    if (busy) return;
    await perform('음성 엔진 변경', () async {
      await _unloadAll();
      selectedSpeech = id;
      voices = [];
      voice = null;
      latestAudio = null;
      status = '설치된 엔진과 오프라인 한국어 음성을 먼저 확인해 주세요.';
    });
  }

  Future<void> perform(String label, Future<void> Function() action) async {
    if (busy || _disposed) return;
    busy = true;
    _cancelled = false;
    status = label;
    refresh();
    try {
      await action();
    } catch (error) {
      status = _cancelled ? '사용자가 중단했습니다.' : '$label 실패: $error';
    } finally {
      downloadProgress = null;
      if (_releaseWhenIdle) {
        _releaseWhenIdle = false;
        try {
          await _unloadAll();
        } catch (error) {
          status = '리소스 해제 실패: $error';
        }
      }
      busy = false;
      refresh();
    }
  }

  void updateStatus(String value) {
    status = value;
    refresh();
  }

  Future<void> prepare() => perform('모델 준비', () async {
    if (!translator.enabled) throw StateError('이 후보는 실행 대상으로 승인되지 않았습니다.');
    if (translator.id == 'mlkit') {
      final watch = Stopwatch()..start();
      await mlkit.prepare(updateStatus);
      mlPrepared = await mlkit.prepared();
      status =
          '언어팩 준비 완료 (${watch.elapsedMilliseconds} ms). 내부 모델 로딩 시간과는 다릅니다.';
    } else if (translator.id == 'mozilla') {
      await mozilla!.store.download((value) {
        downloadProgress = value;
        status = 'Mozilla 번들 다운로드·검증 ${(value * 100).toStringAsFixed(1)}%';
        refresh();
      });
      mozillaPresent = await mozilla!.store.present();
      status = 'Mozilla 번들 무결성 확인 완료. 현재 방향의 모델을 별도로 로드하세요.';
    } else if (translator.id == 'translategemma') {
      if (gemma.loaded) {
        throw StateError('Release TranslateGemma before preparing files');
      }
      await models!.download(_gemmaArtifact, (value) {
        downloadProgress = value;
        status = 'TranslateGemma 다운로드 ${(value * 100).toStringAsFixed(1)}%';
        refresh();
      });
      gemmaPresent = await models!.exists(_gemmaArtifact);
      status = 'TranslateGemma 크기·SHA 검증 완료. 로드와 추론은 별도입니다.';
    } else if (translator.id == 'hy-mt2-q4') {
      if (hyLoaded) throw StateError('메모리 해제 후 파일을 준비해 주세요.');
      await models!.download(_hyArtifact, (value) {
        downloadProgress = value;
        status = '공식 모델 다운로드 ${(value * 100).toStringAsFixed(1)}%';
        refresh();
      });
      modelPresent = await models!.exists(_hyArtifact);
      status = '파일 크기·SHA-256 검사 완료. 모델 실행은 아직 하지 않았습니다.';
    } else {
      throw StateError('No approved installer for this candidate');
    }
  });
  Future<void> loadMozilla(bool fromKorean) =>
      perform('Mozilla 모델 로딩', () async {
        await hy.unload();
        await gemma.unload();
        await mozilla?.unload();
        await supertonic?.unload();
        await mlkit.unload();
        await LabNative.call('releaseSpeech');
        final engine = mozilla!;
        final row = _record('model-load', 'mozilla', '', 'load')
          ..['fromKorean'] = fromKorean;
        await _measure(row, () async {
          await engine.load(fromKorean);
          if (_cancelled) {
            await engine.unload();
            throw StateError('Cancelled during load');
          }
          row.addAll({
            'loadMs': engine.loadMs,
            'verificationMs': engine.verificationMs,
            'runtime': engine.runtime,
            'parameters': engine.metadata,
            'modelBytes': engine.modelFile['installedBytes'],
            'modelRevision': engine.modelFile['gcsGeneration'],
            'modelSha256': engine.modelFile['installedSha256'],
            'bundleInstalledBytes': engine.store.manifest['installedBytes'],
            'backendMetrics': engine.lastMetrics,
          });
          status = '실제 Bergamot WASM 모델 로드 성공 · WebView renderer RAM은 별도입니다.';
        });
      });
  Future<void> deleteMozilla() => perform('Mozilla 번들 삭제', () async {
    await mozilla!.unload();
    await mozilla!.store.delete();
    mozillaPresent = false;
    status = '이 Lab의 Mozilla 관리 파일만 삭제했습니다.';
  });
  Future<void> loadHy() => _loadGguf('hy-mt2-q4', _hyArtifact, hy);
  Future<void> loadGemma() =>
      _loadGguf('translategemma', _gemmaArtifact, gemma);
  Future<void> _loadGguf(
    String id,
    Artifact artifact,
    GgufLabEngine engine, {
    ResultJournal? destination,
  }) => perform('GGUF 모델 로딩', () async {
    if (selectedTranslation != id || !translator.enabled) {
      throw StateError('Select the approved candidate');
    }
    if (engine.loaded) {
      status = '해당 모델이 이미 로드돼 있습니다.';
      return;
    }
    if (!device['abis'].toString().contains('arm64-v8a')) {
      throw StateError('ARM64 Android required');
    }
    await _unloadAll();
    final row = _record('model-load', id, '', 'load');
    if (destination != null) {
      row['suiteId'] = optimizationSuite!.id;
      row['assetsSha256'] = optimizationSuite!.assetsSha256;
    }
    await _measure(row, () async {
      final watch = Stopwatch()..start();
      await models!.verify(artifact);
      _verifyMs = watch.elapsedMicroseconds / 1000;
      if (_cancelled) throw StateError('Cancelled before loading');
      watch.reset();
      await engine.load(models!.file(artifact).path);
      _modelLoadMs = watch.elapsedMicroseconds / 1000;
      if (_cancelled) {
        await engine.unload();
        throw StateError('Cancelled during loading');
      }
      row.addAll({
        'loadMs': _modelLoadMs,
        'verificationMs': _verifyMs,
        'modelBytes': artifact.bytes,
        'modelRevision': artifact.revision,
        'modelSha256': artifact.sha256,
        'runtime': GgufLabEngine.runtime,
        'parameters': engine.metadata,
      });
      status = '실제 GGUF 로드 성공 · 번역 결과와 품질은 별도 검증합니다.';
    }, destination: destination);
  });
  Future<void> loadOptimization(String model) async {
    if (!['TG', 'HY'].contains(model)) {
      throw ArgumentError('Unknown optimization model');
    }
    final id = model == 'TG' ? 'translategemma' : 'hy-mt2-q4';
    await selectTranslation(id);
    await _loadGguf(
      id,
      model == 'TG' ? _gemmaArtifact : _hyArtifact,
      model == 'TG' ? gemma : hy,
      destination: optimizationJournal,
    );
  }

  Future<void> runOptimization(String experimentId, String inputId) => perform(
    '8종 비교 번역',
    () async {
      final total = Stopwatch()..start(), preprocessing = Stopwatch()..start();
      final plan = optimizationSuite!.plan(experimentId, inputId);
      preprocessing.stop();
      final id = plan.model == 'TG' ? 'translategemma' : 'hy-mt2-q4';
      final engine = plan.model == 'TG' ? gemma : hy;
      if (selectedTranslation != id || !engine.loaded) {
        throw StateError('해당 모델을 먼저 검사·로드하세요. 자동 다운로드하지 않습니다.');
      }
      final artifact = plan.model == 'TG' ? _gemmaArtifact : _hyArtifact;
      final row =
          _record('optimization', id, plan.input['source'] as String, inputId)
            ..addAll(plan.record)
            ..addAll({
              'suiteId': optimizationSuite!.id,
              'modelSha256': artifact.sha256,
              'modelRevision': artifact.revision,
              'modelBytes': artifact.bytes,
              'runtime': GgufLabEngine.runtime,
              'parameters': engine.metadata,
              'loadMs': _modelLoadMs,
              'verificationMs': _verifyMs,
              'preprocessingMs': preprocessing.elapsedMicroseconds / 1000,
              'postprocessingMs': 0.0,
              'qualityWeights': optimizationSuite!.definition['qualityWeights'],
              'totalTimeScope': 'Start of preparation through output validation, including initial instrumentation; excludes load and journal/export I/O',
            });
      optimizationPreview = '';
      await _measure(row, () async {
        final inference = Stopwatch()..start();
        try {
          final raw = await engine.translate(
            plan.preparedSource,
            fromKorean: plan.fromKorean,
            promptOverride: plan.modelInput,
            progress: (value) {
              optimizationPreview = value;
              refresh();
            },
          );
          inference.stop();
          row['rawModelOutput'] = raw;
          row['finalOutput'] =
              raw; // No silent semantic correction or answer extraction.
          if (_cancelled) throw StateError('Cancelled');
          final post = Stopwatch()..start();
          final validation = plan.validate(raw);
          row['validation'] = validation;
          row['postprocessingMs'] = post.elapsedMicroseconds / 1000;
          if (validation['contextLeakDetected'] == true) {
            throw StateError(
              'Context/instruction translated; task boundary failed',
            );
          }
          status = '${plan.experimentId} 실제 결과 저장 · 품질은 미평가입니다.';
        } finally {
          row['rawModelOutput'] ??= engine.lastRawOutput;
          row['finalOutput'] ??= engine.lastRawOutput;
          row['inferenceMs'] = inference.elapsedMicroseconds / 1000;
          row['totalTranslationMs'] = total.elapsedMicroseconds / 1000;
          row['warm'] = engine.lastWarm;
          row['generation'] = engine.lastMetrics;
        }
      }, destination: optimizationJournal);
    },
  );

  Future<void> exportOptimization({
    bool csv = false,
  }) => perform('8종 결과 내보내기', () async {
    final results = optimizationJournal!;
    File file = results.file;
    if (csv) {
      file = File(
        '${results.root.path}/comparison-${DateTime.now().microsecondsSinceEpoch}.csv',
      );
      if (await file.exists()) throw StateError('Export path already exists');
      await file.writeAsString(
        '\ufeff${OptimizationSuite.csv(results.rows)}',
        flush: true,
      );
    }
    final answer = await LabNative.call('export', {'path': file.path});
    status = answer['exported'] == true ? '8종 실제 결과 내보내기 완료' : '내보내기를 취소했습니다.';
  });
  Future<void> assessOptimization(Json row, Json assessment) =>
      perform('8종 사람 평가 저장', () async {
        await optimizationJournal!.assess(row['id'] as String, assessment);
        status = '사람 평가를 별도 append 기록으로 저장했습니다.';
      });
  Future<void> deleteGemma() => perform('TranslateGemma 삭제', () async {
    await gemma.unload();
    await models!.delete(_gemmaArtifact);
    gemmaPresent = false;
    status = '이 Lab의 TranslateGemma 관리 파일만 삭제했습니다.';
  });
  Future<void> deleteHy() => perform('모델 삭제', () async {
    await hy.unload();
    await gemma.unload();
    await mozilla?.unload();
    await supertonic?.unload();
    _modelLoadMs = null;
    _verifyMs = null;
    await models!.delete(_hyArtifact);
    modelPresent = false;
    status = '이 Model Lab의 Hy-MT2 파일만 삭제했습니다.';
  });
  Future<void> release() => perform('메모리 해제', () async {
    await _unloadAll();
    status = '번역·음성 클라이언트 해제 요청 완료. PSS 감소는 계측으로 확인하세요.';
  });
  Future<void> _unloadAll() async {
    await hy.unload();
    await gemma.unload();
    await mozilla?.unload();
    await supertonic?.unload();
    await mlkit.unload();
    await LabNative.call('releaseSpeech');
    voices = [];
    speechPreparation = {};
    voice = null;
    _modelLoadMs = null;
    _verifyMs = null;
  }

  void cancel({bool releaseWhenIdle = false}) {
    _cancelled = true;
    _releaseWhenIdle |= releaseWhenIdle;
    models?.cancel();
    mozilla?.store.cancel();
    supertonic?.store.cancel();
    unawaited(mozilla?.unload());
    unawaited(supertonic?.unload());
    hy.cancel();
    gemma.cancel();
    unawaited(
      LabNative.call('stop').catchError((Object _) => <String, dynamic>{}),
    );
    if (releaseWhenIdle && !busy) {
      _releaseWhenIdle = false;
      unawaited(release());
    }
    status = '중단 요청 · 진행 중인 네이티브 작업 정리를 기다립니다.';
    refresh();
  }

  Future<void> translate(String input, bool fromKorean, String inputId) =>
      perform('번역 실행', () async {
        final text = input.trim();
        if (!translator.enabled) throw StateError('이 후보의 실행 어댑터는 구현하지 않았습니다.');
        if (text.isEmpty || text.length > 1000) {
          throw StateError('1~1000자를 입력해 주세요.');
        }
        final candidate = translator;
        final row = _record('translation', candidate.id, text, inputId)
          ..['fromKorean'] = fromKorean;
        await _measure(row, () async {
          final watch = Stopwatch()..start();
          preview = '';
          refresh();
          final isMo = candidate.id == 'mozilla';
          final gguf = candidate.id == 'translategemma' ? gemma : hy;
          final LabTranslationEngine engine = candidate.id == 'mlkit'
              ? mlkit
              : isMo
              ? mozilla!
              : gguf;
          final output = await engine.translate(
            text,
            fromKorean: fromKorean,
            progress: (value) {
              if (candidate.id == 'mlkit') {
                updateStatus(value);
              } else {
                preview = value;
              }
              refresh();
            },
          );
          if (_cancelled) throw StateError('Cancelled');
          row.addAll({
            'output': output,
            'inferenceMs': watch.elapsedMicroseconds / 1000,
            'warm': candidate.id == 'mlkit'
                ? mlkit.lastWarm
                : isMo
                ? mozilla!.lastWarm
                : gguf.lastWarm,
            'warmScope': candidate.id == 'mlkit'
                ? 'same SDK translator; internal cache opaque'
                : 'same loaded model/context',
            'loadMs': candidate.id == 'mlkit'
                ? null
                : isMo
                ? mozilla!.loadMs
                : _modelLoadMs,
            'verificationMs': candidate.id == 'mlkit'
                ? null
                : isMo
                ? mozilla!.verificationMs
                : _verifyMs,
            'modelRevision': isMo
                ? mozilla!.modelFile['gcsGeneration']
                : candidate.artifact?.revision,
            'modelSha256': isMo
                ? mozilla!.modelFile['installedSha256']
                : candidate.artifact?.sha256,
            'runtime': candidate.id == 'mlkit'
                ? 'google_mlkit_translation 0.15.1'
                : isMo
                ? mozilla!.runtime
                : GgufLabEngine.runtime,
            'parameters': candidate.id == 'mlkit'
                ? null
                : isMo
                ? mozilla!.metadata
                : gguf.metadata,
            'generation': candidate.id == 'mlkit'
                ? null
                : isMo
                ? mozilla!.lastMetrics
                : gguf.lastMetrics,
          });
          preview = output;
          status = '실제 번역 결과를 저장했습니다. 의미 정확도는 사람이 평가해 주세요.';
        });
      });

  Future<void> prepareSpeech() => perform('Supertonic 번들 준비', () async {
    if (selectedSpeech != 'supertonic3' || !speechCandidate.enabled) {
      throw StateError('Select the research-approved Supertonic candidate');
    }
    await _unloadAll();
    await supertonic!.store.download((value) {
      downloadProgress = value;
      status = 'Supertonic 다운로드·검사 ${(value * 100).toStringAsFixed(1)}%';
      refresh();
    });
    supertonicPresent = await supertonic!.store.present();
    status = 'Supertonic 파일 검증 완료 · 화자 조회로 별도 로드하세요.';
  });
  Future<void> deleteSupertonic() => perform('Supertonic 번들 삭제', () async {
    await supertonic!.unload();
    await supertonic!.store.delete();
    supertonicPresent = false;
    voices = [];
    voice = null;
    status = '이 Lab의 Supertonic 관리 파일만 삭제했습니다.';
  });
  Future<void> loadVoices() => perform('한국어 음성 조회', () async {
    if (!speechCandidate.enabled) {
      throw StateError('This candidate has no approved research adapter');
    }
    await _unloadAll();
    final row = _record('model-load', selectedSpeech, '', 'voice-load');
    await _measure(row, () async {
      if (selectedSpeech == 'supertonic3') {
        final data = await supertonic!.load();
        voices = List.generate(
          supertonic!.speakers,
          (i) => <String, dynamic>{
            'name': 'speaker-$i',
            'locale': 'ko-KR',
            'speakerId': i,
            'quality': null,
            'latency': null,
            'networkRequired': false,
            'notInstalled': false,
            'kind': 'embedded model speaker',
          },
        );
        speechPreparation = {
          'runtime': supertonic!.store.manifest['runtime'],
          'modelRevision': supertonic!.store.manifest['revision'],
        };
        row.addAll({
          'runtime': supertonic!.store.manifest['runtime'],
          'parameters': data,
          'loadMs': supertonic!.loadMs,
          'verificationMs': supertonic!.verificationMs,
          'modelRevision': supertonic!.store.manifest['revision'],
          'bundleInstalledBytes': supertonic!.store.manifest['installedBytes'],
        });
      } else {
        final engine = speechCandidate.data['enginePackage'] as String;
        if (!engines.any((e) => e['package'] == engine)) {
          throw StateError('Requested system engine is not installed');
        }
        final result = await LabNative.call('voices', {'engine': engine});
        speechPreparation = {
          'boundEngine': result['boundEngine'],
          'initMs': result['initMs'],
          'systemDefaultEngine': result['systemDefaultEngine'],
          'engineIdentityScope': result['engineIdentityScope'],
        };
        voices = (result['voices'] as List)
            .map((v) => Json.from(v as Map))
            .where(
              (v) =>
                  v['networkRequired'] == false && v['notInstalled'] == false,
            )
            .toList();
        row.addAll({
          'loadMs': result['initMs'],
          'requestedEngine': engine,
          'boundEngine': result['boundEngine'],
          'runtime': 'Android TextToSpeech',
          'preparation': speechPreparation,
        });
      }
      if (_cancelled) throw StateError('Cancelled during voice preparation');
      voice = voices.isEmpty ? null : voices.first['name'] as String;
      row['voiceCount'] = voices.length;
      status = voices.isEmpty
          ? '설치된 오프라인 한국어 음성이 없습니다.'
          : '오프라인 한국어 화자 ${voices.length}개 · 실제 준비 완료';
    });
  });
  Future<void> speak(
    String input,
    String inputId,
    double rate, {
    bool saveWav = false,
  }) => perform(saveWav ? 'WAV 음성 합성' : '음성 재생', () async {
    final text = input.trim();
    if (!speechCandidate.enabled || voice == null) {
      throw StateError('설치된 오프라인 한국어 화자를 먼저 선택해 주세요.');
    }
    final candidate = speechCandidate, selectedVoice = voice!;
    final row = _record('tts', candidate.id, text, inputId)
      ..addAll({
        'voice': selectedVoice,
        'preparation': speechPreparation,
        'voiceInfo': voices.firstWhere((v) => v['name'] == selectedVoice),
        'engineVersion': candidate.id == 'supertonic3'
            ? 'sherpa_onnx 2.0.1'
            : engines.firstWhere(
                (e) => e['package'] == candidate.data['enginePackage'],
              )['version'],
        'rate': rate,
        'mode': saveWav ? 'synthesize' : 'speak',
      });
    await _measure(row, () async {
      late Json result;
      if (candidate.id == 'supertonic3') {
        if (!supertonic!.loaded) throw StateError('Load Supertonic first');
        final sid = int.parse(selectedVoice.replaceFirst('speaker-', ''));
        final path =
            '${models!.root.parent.path}/audio/AI-supertonic3-${row['id']}.wav';
        result = await supertonic!.generate(text, sid, rate, path);
        row['warm'] = supertonic!.lastWarm;
        row['warmScope'] = 'same loaded Supertonic ONNX model';
        result.addAll(await LabNative.call('inspectWav', {'path': path}));
        if (_cancelled) throw StateError('Cancelled after native generation');
        if (!saveWav) {
          result.addAll(await LabNative.call('playWav', {'path': path}));
        }
        row.addAll({
          'runtime': supertonic!.store.manifest['runtime'],
          'modelRevision': supertonic!.store.manifest['revision'],
          'parameters': supertonic!.metadata,
          'bundleFileHashes': {
            for (final f in supertonic!.store.files)
              f['name']: f['installedSha256'],
          },
        });
      } else {
        result = await LabNative.call(saveWav ? 'synthesize' : 'speak', {
          'text': text,
          'engine': candidate.data['enginePackage'],
          'voice': selectedVoice,
          'rate': rate,
        });
      }
      if (_cancelled) throw StateError('Cancelled');
      final duration = result['audioSeconds'] as num?;
      row.addAll(result);
      row['rtf'] = duration != null && duration > 0
          ? (result['nativeOperationMs'] as num) / 1000 / duration
          : null;
      if (result['audioPath'] is String) {
        latestAudio = result['audioPath'] as String;
      }
      status = saveWav
          ? '실제 WAV를 저장했습니다. 첫 PCM 콜백과 실제 들리는 첫 소리는 다른 지표입니다.'
          : '재생 완료. 재생 총시간을 음성 생성 시간으로 간주하지 않습니다.';
    });
  });
  Json _record(String kind, String engine, String text, String inputId) => {
    'schemaVersion': 1,
    'id': DateTime.now().microsecondsSinceEpoch.toString(),
    'atUtc': DateTime.now().toUtc().toIso8601String(),
    'kind': kind,
    'engine': engine,
    'inputId': inputId,
    'input': text,
    'device': device,
    'buildMode': 'debug',
    'status': 'pending',
    'assessment': null,
    'weightedScore': null,
    'offlineVerified': null,
    'socTemperatureC': null,
    'batteryEnergyMwh': null,
  };
  Future<void> _measure(
    Json row,
    Future<void> Function() operation, {
    ResultJournal? destination,
  }) async {
    final samples = <Json>[];
    Future<void>? pendingSample;
    Future<void> readSnapshot() async {
      try {
        samples.add(await LabNative.call('snapshot'));
      } catch (_) {
        /* Missing measurements stay null. */
      }
    }

    Future<void> sample() {
      return pendingSample ??= readSnapshot().whenComplete(() {
        pendingSample = null;
      });
    }

    await sample();
    final timer = Timer.periodic(
      const Duration(milliseconds: 250),
      (_) => unawaited(sample()),
    );
    Object? failure;
    try {
      await operation();
      row['status'] = 'ok';
    } catch (error) {
      failure = error;
      row['status'] = _cancelled ? 'cancelled' : 'failed';
      row['error'] = '$error';
    } finally {
      timer.cancel();
      await pendingSample;
      await sample();
      final pss = samples.map((s) => s['appPssKiB']).whereType<num>().toList();
      row.addAll({
        'startSnapshot': samples.isEmpty ? null : samples.first,
        'endSnapshot': samples.isEmpty ? null : samples.last,
        'peakObservedAppPssKiB': pss.isEmpty
            ? null
            : pss.reduce((a, b) => a > b ? a : b),
        'memorySampleCount': samples.length,
        'memorySampleIntervalMs': 250,
        'memoryScope': row['engine'] == 'mozilla'
            ? 'observed app PSS; excludes WebView renderer; report renderer separately'
            : 'observed app PSS; may miss peaks; excludes remote system TTS engine',
      });
      await (destination ?? journal!).add(row);
      refresh();
    }
    if (failure != null) throw failure;
  }

  Future<void> exportResults() => perform('기록 내보내기', () async {
    if (journal == null || !await journal!.file.exists()) {
      throw StateError('실행 기록이 없습니다.');
    }
    final result = await LabNative.call('export', {'path': journal!.file.path});
    status = result['exported'] == true
        ? '선택한 위치로 실제 JSONL 기록을 내보냈습니다.'
        : '내보내기를 취소했습니다.';
  });
  Future<void> exportAudio() => perform('WAV 내보내기', () async {
    if (latestAudio == null) throw StateError('먼저 WAV 생성을 실행해 주세요.');
    final result = await LabNative.call('export', {'path': latestAudio});
    status = result['exported'] == true ? 'WAV 내보내기 완료' : '내보내기 취소';
  });
  Future<void> assess(Json row, Json assessment) => perform('평가 저장', () async {
    await journal!.assess(row['id'] as String, assessment);
    status = '사람 평가를 별도 기록으로 저장했습니다.';
  });
  @override
  void dispose() {
    _disposed = true;
    models?.cancel();
    hy.cancel();
    gemma.cancel();
    unawaited(hy.unload());
    unawaited(gemma.unload());
    mozilla?.store.cancel();
    supertonic?.store.cancel();
    unawaited(mozilla?.unload());
    unawaited(supertonic?.unload());
    unawaited(mlkit.unload());
    unawaited(
      LabNative.call('releaseSpeech')
          .catchError((Object _) => <String, dynamic>{}),
    );
    super.dispose();
  }
}
