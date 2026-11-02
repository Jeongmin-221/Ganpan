import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'lab_types.dart';
import 'model_store.dart';
import 'translation_adapters.dart';

class LabController extends ChangeNotifier {
  List<Candidate> candidates = [];
  List<Json> translationCorpus = [], speechCorpus = [];
  Json device = {};
  ModelStore? models;
  ResultJournal? journal;
  final mlkit = MlKitLabEngine();
  final hy = HyMt2LabEngine();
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
      models = ModelStore(
        Directory('${root.path}/models'),
        () async => (await LabNative.call('storage'))['freeBytes'] as int,
      );
      // A corrupt/truncated managed file must still be deletable in the UI.
      modelPresent = await models!.file(_hyArtifact).exists();
      mlPrepared = await mlkit.prepared();
      engines = ((await LabNative.call('engines'))['engines'] as List)
          .map((r) => Json.from(r as Map))
          .toList();
      initialized = true;
    } catch (error) {
      status = '초기화 실패: $error';
    }
    busy = false;
    refresh();
  }

  Artifact get _hyArtifact =>
      candidates.firstWhere((c) => c.id == 'hy-mt2-q4').artifact!;

  Future<void> selectTranslation(String id) async {
    if (busy) return;
    await perform('이전 번역 엔진 해제', () async {
      await hy.unload();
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
      await LabNative.call('releaseSpeech');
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
    } else {
      if (hyLoaded) throw StateError('메모리 해제 후 파일을 준비해 주세요.');
      await models!.download(_hyArtifact, (value) {
        downloadProgress = value;
        status = '공식 모델 다운로드 ${(value * 100).toStringAsFixed(1)}%';
        refresh();
      });
      modelPresent = await models!.exists(_hyArtifact);
      status = '파일 크기·SHA-256 검사 완료. 모델 실행은 아직 하지 않았습니다.';
    }
  });
  Future<void> loadHy() => perform('Hy-MT2 모델 로딩', () async {
    if (selectedTranslation != 'hy-mt2-q4' || !translator.enabled) {
      throw StateError('Select the approved Hy-MT2 model.');
    }
    if (hyLoaded) {
      status = '모델이 이미 메모리에 있습니다.';
      return;
    }
    if (!device['abis'].toString().contains('arm64-v8a')) {
      throw StateError('ARM64 Android device required.');
    }
    final row = _record('model-load', 'hy-mt2-q4', '', 'load');
    await _measure(row, () async {
      final watch = Stopwatch()..start();
      await models!.verify(_hyArtifact);
      _verifyMs = watch.elapsedMicroseconds / 1000;
      if (_cancelled) throw StateError('Cancelled before loading');
      watch.reset();
      await hy.load(models!.file(_hyArtifact).path);
      _modelLoadMs = watch.elapsedMicroseconds / 1000;
      if (_cancelled) {
        await hy.unload();
        throw StateError('Cancelled during loading');
      }
      row.addAll({
        'loadMs': _modelLoadMs,
        'verificationMs': _verifyMs,
        'modelBytes': _hyArtifact.bytes,
        'modelRevision': _hyArtifact.revision,
        'modelSha256': _hyArtifact.sha256,
        'runtime': HyMt2LabEngine.runtime,
        'parameters': hy.metadata,
      });
      status = '실제 파일 로드 성공. 번역 품질은 별도 검증이 필요합니다.';
    });
  });
  Future<void> deleteHy() => perform('모델 삭제', () async {
    await hy.unload();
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
    hy.cancel();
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
          final output = candidate.id == 'mlkit'
              ? await mlkit.translate(
                  text,
                  fromKorean: fromKorean,
                  progress: updateStatus,
                )
              : await hy.translate(
                  text,
                  fromKorean: fromKorean,
                  progress: (value) {
                    preview = value;
                    refresh();
                  },
                );
          if (_cancelled) throw StateError('Cancelled');
          row.addAll({
            'output': output,
            'inferenceMs': watch.elapsedMicroseconds / 1000,
            'warm': candidate.id == 'mlkit' ? mlkit.lastWarm : hy.lastWarm,
            'warmScope': candidate.id == 'mlkit'
                ? 'same SDK translator; internal cache opaque'
                : 'same loaded model/context',
            'loadMs': candidate.id == 'mlkit' ? null : _modelLoadMs,
            'verificationMs': candidate.id == 'mlkit' ? null : _verifyMs,
            'modelRevision': candidate.artifact?.revision,
            'modelSha256': candidate.artifact?.sha256,
            'runtime': candidate.id == 'mlkit'
                ? 'google_mlkit_translation 0.15.1'
                : HyMt2LabEngine.runtime,
            'parameters': candidate.id == 'mlkit' ? null : hy.metadata,
            'generation': candidate.id == 'mlkit' ? null : hy.lastMetrics,
          });
          preview = output;
          status = '실제 번역 결과를 저장했습니다. 의미 정확도는 사람이 평가해 주세요.';
        });
      });

  Future<void> loadVoices() => perform('한국어 음성 조회', () async {
    if (!speechCandidate.enabled) throw StateError('모델/런타임을 내장하지 않은 후보입니다.');
    final engine = speechCandidate.data['enginePackage'] as String;
    if (!engines.any((e) => e['package'] == engine)) {
      throw StateError('선택한 시스템 엔진이 설치되어 있지 않습니다.');
    }
    // Never keep a large translation model resident during speech-only tests.
    await hy.unload();
    await mlkit.unload();
    _modelLoadMs = null;
    final result = await LabNative.call('voices', {'engine': engine});
    if (_cancelled) return;
    speechPreparation = {
      'initMs': result['initMs'],
      'systemDefaultEngine': result['systemDefaultEngine'],
      'engineIdentityScope': result['engineIdentityScope'],
    };
    voices = (result['voices'] as List)
        .map((v) => Json.from(v as Map))
        .where(
          (v) => v['networkRequired'] == false && v['notInstalled'] == false,
        )
        .toList();
    voice = voices.isEmpty ? null : voices.first['name'] as String;
    status = voices.isEmpty
        ? '설치된 오프라인 한국어 음성이 없습니다. 기기 TTS 설정에서 설치해 주세요.'
        : '오프라인 한국어 음성 ${voices.length}개 · 서비스 초기화 ${result['initMs']} ms';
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
        'engineVersion': engines.firstWhere(
          (e) => e['package'] == candidate.data['enginePackage'],
        )['version'],
        'rate': rate,
        'mode': saveWav ? 'synthesize' : 'speak',
      });
    await _measure(row, () async {
      final result = await LabNative.call(saveWav ? 'synthesize' : 'speak', {
        'text': text,
        'engine': candidate.data['enginePackage'],
        'voice': selectedVoice,
        'rate': rate,
      });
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
  Future<void> _measure(Json row, Future<void> Function() operation) async {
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
        'memoryScope': 'observed app PSS; may miss peaks; excludes remote system TTS engine',
      });
      await journal!.add(row);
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
    unawaited(hy.unload());
    unawaited(mlkit.unload());
    unawaited(
      LabNative.call('releaseSpeech')
          .catchError((Object _) => <String, dynamic>{}),
    );
    super.dispose();
  }
}
