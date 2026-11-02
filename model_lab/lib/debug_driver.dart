import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';

import 'lab_controller.dart';

/// Bounded commands through the authenticated DEBUG VM service only.
/// No HTTP server, exported Android receiver, arbitrary code or model URL.
void registerLabDriver(LabController c) {
  if (!kDebugMode) return;
  registerExtension('ext.traversation.modelLab', (method, params) async {
    final action = params['action'] ?? 'status';
    Future<void>? work;
    try {
      if (action == 'stop') {
        c.cancel();
      } else if (action != 'status') {
        if (!c.initialized || c.busy) throw StateError('Lab not ready or busy');
        switch (action) {
          case 'opt-load':
            work = c.loadOptimization(params['model']!);
          case 'opt-run':
            work = c.runOptimization(
              params['experimentId']!,
              params['inputId']!,
            );
          case 'select-translation':
            final id = params['id']!;
            if (!c.candidates.any(
              (v) => v.id == id && v.domain == 'translation' && v.enabled,
            )) {
              throw StateError(
                'Unapproved or unimplemented translation candidate',
              );
            }
            work = c.selectTranslation(id);
          case 'select-speech':
            final id = params['id']!;
            if (!c.candidates.any(
              (v) => v.id == id && v.domain == 'tts' && v.enabled,
            )) {
              throw StateError('Unapproved or unimplemented speech candidate');
            }
            work = c.selectSpeech(id);
          case 'prepare':
            if (c.selectedTranslation != 'mlkit' &&
                params['acceptLicense'] != 'true') {
              throw StateError(
                'Explicit acceptance of the pinned model license required',
              );
            }
            work = c.prepare();
          case 'prepare-speech':
            if (params['acceptLicense'] != 'true') {
              throw StateError('Research license acceptance required');
            }
            work = c.prepareSpeech();
          case 'load':
            work = c.selectedTranslation == 'mozilla'
                ? c.loadMozilla(params['direction'] == 'ko-en')
                : c.selectedTranslation == 'translategemma'
                ? c.loadGemma()
                : c.loadHy();
          case 'release':
            work = c.release();
          case 'voices':
            work = c.loadVoices();
          case 'translate':
            if (!['ko-en', 'en-ko'].contains(params['direction'])) {
              throw ArgumentError('Direction must be ko-en or en-ko');
            }
            work = c.translate(
              params['text']!,
              params['direction'] == 'ko-en',
              params['inputId']!,
            );
          case 'voice':
            final value = params['id'];
            if (!c.voices.any((v) => v['name'] == value)) {
              throw ArgumentError('Unknown loaded voice');
            }
            c.voice = value;
            c.refresh();
          case 'synthesize':
          case 'speak':
            final rate = double.tryParse(params['rate'] ?? '1') ?? 0;
            if (!rate.isFinite || rate < .5 || rate > 1.25) {
              throw ArgumentError('Rate outside UI bounds');
            }
            work = c.speak(
              params['text']!,
              params['inputId']!,
              rate,
              saveWav: action == 'synthesize',
            );
          default:
            throw ArgumentError('Unsupported smoke-test action');
        }
      }
      if (work != null) {
        unawaited(
          work.catchError((Object error) {
            c.status = '실측 명령 실패: $error';
            c.refresh();
          }),
        );
      }
      final last = c.history.isEmpty ? null : c.history.first;
      return ServiceExtensionResponse.result(
        jsonEncode({
          'ok': !c.status.contains('실패:'),
          'busy': c.busy,
          'status': c.status,
          'initialized': c.initialized,
          'translation': c.selectedTranslation,
          'speech': c.selectedSpeech,
          'mlPrepared': c.mlPrepared,
          'hyLoaded': c.hyLoaded,
          'modelPresent': c.modelPresent,
          'mozillaPresent': c.mozillaPresent,
          'mozillaDirection': c.mozilla?.direction,
          'supertonicPresent': c.supertonicPresent,
          'supertonicLoaded': c.supertonic?.loaded,
          'gemmaPresent': c.gemmaPresent,
          'gemmaLoaded': c.gemma.loaded,
          'downloadProgress': c.downloadProgress,
          'voices': c.voices,
          'voice': c.voice,
          'device': c.device,
          'historyCount': c.history.length,
          'lastResult': last,
          'optimizationSuiteId': c.optimizationSuite?.id,
          'optimizationAssetsSha256': c.optimizationSuite?.assetsSha256,
          'optimizationCount': c.optimizationResults.length,
          'lastOptimizationResult': c.optimizationResults.isEmpty
              ? null
              : c.optimizationResults.first,
        }),
      );
    } catch (error) {
      return ServiceExtensionResponse.result(
        jsonEncode({'ok': false, 'error': '$error'}),
      );
    }
  });
}
