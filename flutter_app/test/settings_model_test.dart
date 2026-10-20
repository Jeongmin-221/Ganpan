import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/path/curriculum.dart';
import 'package:ganpan/path/path_store.dart';
import 'package:ganpan/voice_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late SharedPreferences prefs;
  late LearningStore learning;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    learning = LearningStore(prefs);
  });
  Future<void> finish(PathStore p, StageAttempt a, int correct) async {
    for (var i = 0; i < a.stage.questions.length; i++) {
      final q = a.stage.questions[i];
      await p.submit(
        a,
        i < correct
            ? q.answerId
            : q.optionId(q.options.firstWhere((v) => v != q.answer)),
      );
      await p.advance(a);
    }
  }

  test(
    'volume and threshold defaults and restoration preserve speed and records',
    () async {
      expect(learning.settings['volume'], 1.0);
      expect(learning.settings['examPassPercent'], 80);
      await learning.mark('coffee', 'known');
      await learning.setSetting('speed', .3);
      await learning.setSetting('volume', .25);
      await learning.setSetting('examPassPercent', 90);
      final restored = LearningStore(prefs);
      expect(restored.settings['volume'], .25);
      expect(restored.settings['speed'], .3);
      expect(restored.settings['examPassPercent'], 90);
      expect(restored.isLearned('coffee'), true);
      await learning.setSetting('examPassPercent', 65);
      await learning.setSetting('volume', double.nan);
      expect(learning.settings['examPassPercent'], 90);
      expect(learning.settings['volume'], .25);
    },
  );
  test('threshold snapshots apply only to new mixed attempts and never relock completed stages', () async {
    final p = PathStore(learning);
    final stages = stagesFor('food');
    for (final s in stages.where((s) => s.type != ExerciseType.mixed)) {
      await finish(p, (await p.start(s))!, s.questions.length);
    }
    final exam = stages.last;
    expect(exam.type, ExerciseType.mixed);
    await learning.setSetting('examPassPercent', 60);
    final a = (await p.start(exam))!;
    expect(a.passPercent, 60);
    await learning.setSetting('examPassPercent', 100);
    expect((await p.start(exam))!.passPercent, 60);
    await finish(p, a, (a.stage.questions.length * .6).ceil());
    expect(a.passed, true);
    expect(p.completed, contains(exam.id));
    final next = (await p.start(exam, retry: true))!;
    expect(next.passPercent, 100);
    await finish(p, next, 0);
    expect(next.passed, false);
    expect(p.status(exam), StageStatus.completed);
    final restored = PathStore(LearningStore(prefs));
    expect(restored.attempts[a.id]!.passPercent, 60);
    expect(restored.attempts[a.id]!.passed, true);
    expect(restored.completed, contains(exam.id));
    final ordinary = (await p.start(stages.first, retry: true))!;
    expect(ordinary.passPercent, 80);
  });
  test('legacy attempts retain 80 even after preference changes', () async {
    final p = PathStore(learning);
    final a = (await p.start(curriculum.first))!;
    final j = a.toJson()..remove('passPercent');
    await learning.setSetting('examPassPercent', 60);
    expect(StageAttempt.fromJson(j).passPercent, 80);
  });
  for (final threshold in [60, 70, 80, 90, 100]) {
    test(
      '$threshold percent boundary uses exact integer cross multiplication',
      () {
        for (final stage in curriculum) {
          final a = StageAttempt(
            'boundary',
            stage.id,
            index: stage.questions.length,
            finished: true,
            passPercent: threshold,
          );
          for (var n = 0; n <= stage.questions.length; n++) {
            a.answers.clear();
            for (var i = 0; i < stage.questions.length; i++) {
              final q = stage.questions[i];
              a.answers[q.id] = i < n
                  ? q.answer
                  : q.options.firstWhere((v) => v != q.answer);
            }
            expect(
              a.passed,
              n * 100 >= stage.questions.length * threshold,
              reason: '${stage.id} $n/${stage.questions.length}',
            );
          }
        }
      },
    );
  }
  test(
    'corrupt setting values fall back without discarding learning data',
    () async {
      await learning.mark('coffee', 'known');
      final j = jsonDecode(
        prefs.getString(LearningStore.currentKey)!,
      ) as Map<String, dynamic>;
      (j['settings'] as Map)['examPassPercent'] = 42;
      (j['settings'] as Map)['volume'] = 'invalid';
      await prefs.setString(LearningStore.currentKey, jsonEncode(j));
      final s = LearningStore(prefs);
      expect(s.recoveryRequired, false);
      expect(s.isLearned('coffee'), true);
      expect(s.settings['volume'], 1.0);
      expect(s.settings['examPassPercent'], 80);
    },
  );
  test(
    'volume applied to Korean and English voices, microphone unchanged',
    () async {
      final calls = <MethodCall>[];
      final mic = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
            c,
          ) async {
            calls.add(c);
            if (c.method == 'getVoices') {
              return [
                {'name': 'K', 'locale': 'ko-KR'},
                {'name': 'E', 'locale': 'en-US'},
              ];
            }
            return c.method == 'isLanguageAvailable' ? true : 1;
          });
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugin.csdcorp.com/speech_to_text'),
            (c) async {
              mic.add(c);
              return false;
            },
          );
      final v = VoiceService();
      v.listening = true;
      await v.setOutputVolume(.4);
      expect(v.listening, true);
      expect(mic, isEmpty);
      v.listening = false;
      await v.say('커피');
      expect(calls.where((c) => c.method == 'setVolume').last.arguments, .4);
      expect(calls.where((c) => c.method == 'setVoice').last.arguments, {
        'name': 'K',
        'locale': 'ko-KR',
      });
      await v.setOutputVolume(.2);
      expect(calls.where((c) => c.method == 'speak').last.arguments, '커피');
      expect(calls.where((c) => c.method == 'setVolume').last.arguments, .2);
      await v.stop();
      await v.sayEnglish('Coffee');
      expect(calls.where((c) => c.method == 'setVolume').last.arguments, .2);
      expect(calls.where((c) => c.method == 'setVoice').last.arguments, {
        'name': 'E',
        'locale': 'en-US',
      });
      v.dispose();
    },
  );
  test(
    'unsupported volume pauses speech instead of claiming success',
    () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
            c,
          ) async {
            calls.add(c);
            if (c.method == 'getVoices') return [];
            if (c.method == 'setVolume') {
              throw PlatformException(code: 'unsupported');
            }
            return c.method == 'isLanguageAvailable' ? true : 1;
          });
      final v = VoiceService();
      await v.setOutputVolume(0);
      await v.say('커피');
      expect(v.volumeControlSupported, false);
      expect(v.status, VoiceService.volumeUnavailable);
      expect(calls.where((c) => c.method == 'speak'), isEmpty);
      v.dispose();
    },
  );
  test(
    'rapid active volume changes keep only the latest utterance and allow mute',
    () async {
      final calls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
            c,
          ) async {
            calls.add(c);
            if (c.method == 'getVoices') return [];
            return c.method == 'isLanguageAvailable' ? true : 1;
          });
      final voice = VoiceService();
      await voice.say('커피');
      calls.clear();
      await Future.wait([
        voice.setOutputVolume(.4),
        voice.setOutputVolume(.2),
        voice.setOutputVolume(0),
      ]);
      expect(voice.volume, 0);
      expect(calls.where((c) => c.method == 'setVolume').last.arguments, 0);
      expect(calls.where((c) => c.method == 'speak').length, 1);
      expect(voice.volumeControlSupported, true);
      voice.dispose();
    },
  );
}
