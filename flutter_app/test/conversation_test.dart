import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:ganpan/voice_service.dart';
import 'package:ganpan/translation/conversation_controller.dart';

import 'translation_test.dart' show FakeEngine;

class ConversationVoice extends VoiceService {
  final readings = <String>[], microphones = <String>[];
  int generation = 0;
  bool closed = false;
  @override
  void dispose() {
    closed = true;
    super.dispose();
  }

  @override
  int get activityGeneration => generation;
  @override
  Future<void> stop() async {
    generation++;
    listening = speaking = busy = false;
    recognitionPhase = RecognitionPhase.idle;
    activeText = '';
    if (!closed) notifyListeners();
  }

  @override
  Future<void> listen(String language) async {
    generation++;
    microphones.add(language);
    recognitionPhase = RecognitionPhase.listening;
    listening = true;
    transcript = '';
    notifyListeners();
  }

  @override
  Future<void> finishListening() async {
    listening = false;
    recognitionPhase = RecognitionPhase.recognizing;
    notifyListeners();
  }

  void complete(String text) {
    transcript = finalTranscript = text;
    recognitionSerial++;
    recognitionPhase = RecognitionPhase.completed;
    listening = false;
    notifyListeners();
  }

  @override
  Future<void> say(String text) => play('ko', text);
  @override
  Future<void> sayEnglish(String text) => play('en', text);
  Future<void> play(String language, String text) async {
    if (listening) throw StateError('TTS overlapped microphone');
    generation++;
    readings.add('$language:$text');
    speaking = true;
    activeText = text;
    notifyListeners();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ConversationVoice v;
  late FakeEngine e;
  late ConversationController c;
  setUp(() {
    v = ConversationVoice();
    e = FakeEngine();
    c = ConversationController(voice: v, engine: e);
  });
  tearDown(() {
    c.dispose();
    v.dispose();
  });
  Future<void> tick() => Future<void>.delayed(Duration.zero);

  test('two microphones finalize once and speak the opposite language without swapping', () async {
    await c.startMic(true);
    expect(v.microphones, ['ko']);
    await c.finishMic();
    expect(v.recognitionPhase, RecognitionPhase.recognizing);
    expect(c.messages, isEmpty);
    v.complete('안녕하세요');
    await tick();
    expect(c.messages.single.source, '안녕하세요');
    expect(v.readings, ['en:Hello']);
    v.notifyListeners();
    expect(c.messages.length, 1);
    await c.startMic(false);
    expect(v.speaking, false);
    v.complete('Hello');
    await tick();
    expect(e.requests, ['ko:안녕하세요', 'en:Hello']);
    expect(v.readings, ['en:Hello', 'ko:안녕하세요']);
    expect(c.messages.last.result!.ko, '안녕하세요');
    expect(c.messages.last.result!.en, 'Hello');
  });
  test(
    'typed direction is snapshotted and switching preserves history',
    () async {
      e.pending = Completer<String>();
      final pending = c.send('  원문  ');
      await tick();
      c.swap();
      e.pending!.complete('Original');
      await pending;
      expect(c.messages.single.fromKorean, true);
      expect(c.messages.single.result!.source, '원문');
      expect(v.readings, ['en:Original']);
      e.pending = null;
      await c.send('Hello');
      expect(c.messages.length, 2);
      expect(c.messages.last.fromKorean, false);
    },
  );
  test(
    'failed message retains original and retry updates same message',
    () async {
      e.fail = true;
      await c.send('안녕');
      final m = c.messages.single;
      expect(m.source, '안녕');
      expect(m.failed, true);
      expect(m.result, isNull);
      expect(v.readings, isEmpty);
      e.fail = false;
      await c.retry(m);
      expect(c.messages.single, same(m));
      expect(m.failed, false);
      expect(m.result!.translated, 'Hello');
    },
  );
  test(
    'unsupported and invalid input never fabricate a conversation',
    () async {
      e.supported = false;
      await c.send('Hello');
      await c.startMic(false);
      expect(c.messages, isEmpty);
      expect(v.microphones, isEmpty);
      expect(e.requests, isEmpty);
      e.supported = true;
      await c.send(' ');
      await c.send('x' * 1001);
      expect(c.messages, isEmpty);
    },
  );
  test(
    'clear discards pending translation without resurrection or auto speech',
    () async {
      e.pending = Completer<String>();
      final pending = c.send('안녕');
      await tick();
      c.clear();
      e.pending!.complete('Late');
      await pending;
      expect(c.messages, isEmpty);
      expect(c.busy, false);
      expect(v.readings, isEmpty);
    },
  );
  test(
    'stop during translation and leaving tab both suppress late auto speech',
    () async {
      for (final leave in [false, true]) {
        c.setEnabled(true);
        e.pending = Completer<String>();
        final pending = c.send('안녕');
        await tick();
        if (leave) {
          c.setEnabled(false);
        } else {
          await c.stopAudio();
        }
        e.pending!.complete('Late');
        await pending;
        expect(c.messages.last.result!.translated, 'Late');
        expect(v.readings, isEmpty);
      }
    },
  );
  test(
    'external route audio stop and covered route suppress auto speech',
    () async {
      e.pending = Completer<String>();
      final pending = c.send('안녕');
      await tick();
      await v.stop();
      e.pending!.complete('Late');
      await pending;
      expect(v.readings, isEmpty);
      final covered = ConversationController(
        voice: v,
        engine: FakeEngine(),
        canSpeak: () => false,
      );
      await covered.send('안녕');
      expect(v.readings, isEmpty);
      covered.dispose();
    },
  );
  test('auto-play off retains manual replay and explicit stop', () async {
    c.setAutoTts(false);
    await c.send('안녕');
    expect(v.readings, isEmpty);
    await c.speak(c.messages.single);
    expect(v.readings, ['en:Hello']);
    await c.speak(c.messages.single);
    expect(v.speaking, false);
  });
  test('turning auto-play off while listening keeps the microphone and never speaks the result', () async {
    await c.startMic(true);
    c.setAutoTts(false);
    expect(v.listening, true);
    expect(c.recording, true);
    v.complete('안녕');
    await tick();
    expect(c.messages.single.result!.translated, 'Hello');
    expect(v.readings, isEmpty);
    c.setAutoTts(true);
    expect(v.readings, isEmpty);
  });
  test(
    'rapid mic changes use final selected direction and discard canceled input',
    () async {
      await Future.wait([c.startMic(true), c.startMic(false)]);
      expect(v.microphones, ['en']);
      await c.stopAudio();
      v.complete('canceled');
      await tick();
      expect(c.messages, isEmpty);
      await c.startMic(true);
      v.complete('새 입력');
      await tick();
      expect(c.messages.single.fromKorean, true);
    },
  );
  test('dispose drops pending engine results', () async {
    e.pending = Completer<String>();
    final pending = c.send('안녕');
    await tick();
    c.dispose();
    e.pending!.complete('Late');
    await pending;
    expect(v.readings, isEmpty);
    c = ConversationController(voice: v, engine: e);
  });

  group('native speech protocol', () {
    const channel = MethodChannel('plugin.csdcorp.com/speech_to_text');
    const codec = StandardMethodCodec();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    late VoiceService actual;
    final calls = <String>[];
    Future<void> event(String name, dynamic value) async {
      await messenger.handlePlatformMessage(
        channel.name,
        codec.encodeMethodCall(MethodCall(name, value)),
        (_) {},
      );
    }

    Future<void> words(String value, bool finalResult) => event(
      'textRecognition',
      jsonEncode({
        'alternates': [
          {'recognizedWords': value, 'confidence': .8},
        ],
        'resultType': finalResult ? 2 : 0,
      }),
    );
    setUp(() {
      calls.clear();
      messenger.setMockMethodCallHandler(
        const MethodChannel('flutter_tts'),
        (_) async => 1,
      );
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        if (call.method == 'locales') return ['ko_KR:Korean', 'en_US:English'];
        return true;
      });
      actual = VoiceService(recognition: SpeechToText.withMethodChannel());
    });
    tearDown(() async {
      await actual.stop();
      actual.dispose();
    });
    test(
      'F04 permission inactive preserves first request without duplicates',
      () async {
        final permission = Completer<bool>();
        messenger.setMockMethodCallHandler(channel, (call) async {
          calls.add(call.method);
          if (call.method == 'initialize') return permission.future;
          if (call.method == 'locales') return ['ko_KR:Korean'];
          return true;
        });
        final pending = actual.listen('ko');
        await tick();
        expect(calls, contains('initialize'));
        final generation = actual.activityGeneration;
        await actual.handleAppLifecycleState(AppLifecycleState.inactive);
        expect(actual.activityGeneration, generation);
        await actual.listen(
          'ko',
        ); // Double tap during permission sheet is ignored.
        await actual.handleAppLifecycleState(AppLifecycleState.resumed);
        permission.complete(true);
        await pending;
        expect(calls.where((c) => c == 'listen').length, 1);
        expect(actual.recognitionPhase, RecognitionPhase.listening);
      },
    );
    test(
      'F04 cancellation/background during permission never starts a microphone',
      () async {
        final permission = Completer<bool>();
        messenger.setMockMethodCallHandler(channel, (call) async {
          calls.add(call.method);
          if (call.method == 'initialize') return permission.future;
          return true;
        });
        final pending = actual.listen('ko');
        await tick();
        await actual.handleAppLifecycleState(AppLifecycleState.paused);
        permission.complete(true);
        await pending;
        expect(calls, isNot(contains('listen')));
        expect(actual.recognitionPhase, RecognitionPhase.idle);
      },
    );
    test('F04 denied permission does not listen or fabricate speech', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        if (call.method == 'initialize' || call.method == 'has_permission') {
          return false;
        }
        return true;
      });
      await actual.listen('ko');
      expect(calls, isNot(contains('listen')));
      expect(actual.recognitionPhase, RecognitionPhase.error);
      expect(actual.finalTranscript, isEmpty);
    });
    test(
      'F05 native no-speech error is not a network error or raw code',
      () async {
        await actual.listen('ko');
        await event(
          'notifyError',
          jsonEncode({'errorMsg': 'error_speech_timeout', 'permanent': true}),
        );
        expect(actual.status, 'No speech recognized. Please try again.');
        expect(actual.hasError, isTrue);
        expect(actual.busy, isFalse);
        expect(actual.recognitionSerial, 0);
      },
    );
    test(
      'notListening waits for final words; stop finishes rather than cancels',
      () async {
        await actual.listen('ko');
        await words('안녕', false);
        await event('notifyStatus', 'notListening');
        expect(actual.recognitionSerial, 0);
        expect(actual.recognitionPhase, RecognitionPhase.recognizing);
        await words('안녕하세요', true);
        expect(actual.recognitionSerial, 1);
        expect(actual.finalTranscript, '안녕하세요');
        await actual.listen('en');
        await actual.finishListening();
        expect(calls, contains('stop'));
        await words('Hello', true);
        expect(actual.recognitionSerial, 2);
        expect(actual.finalTranscript, 'Hello');
      },
    );
    test('second initialized session rebinds status/error callbacks; permission failure preserves no fake text', () async {
      await actual.listen('ko');
      await actual.stop();
      await actual.listen('en');
      await event('notifyStatus', 'notListening');
      expect(actual.recognitionPhase, RecognitionPhase.recognizing);
      await event(
        'notifyError',
        jsonEncode({'errorMsg': 'error_permission', 'permanent': true}),
      );
      expect(actual.recognitionPhase, RecognitionPhase.error);
      expect(actual.status, contains('permission denied'));
      expect(actual.recognitionSerial, 0);
    });
    test('final words arriving before native microphone shutdown still cancel STT before TTS', () async {
      await actual.listen('ko');
      await event('notifyStatus', 'listening');
      await words('안녕', true);
      expect(actual.recognitionPhase, RecognitionPhase.completed);
      expect(actual.stt.isListening, true);
      calls.clear();
      await actual.sayEnglish('Hello');
      expect(calls, contains('cancel'));
      expect(actual.stt.isListening, false);
      expect(actual.activeLocale, 'en-US');
    });
    test('cancel discards late recognition callback', () async {
      await actual.listen('ko');
      await actual.stop();
      await words('늦은 결과', true);
      expect(actual.recognitionSerial, 0);
      expect(actual.finalTranscript, isEmpty);
    });
  });
}
