import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/translation/translation_service.dart';
import 'package:ganpan/screens/interpreter_page.dart';
import 'package:ganpan/voice_service.dart';

class FakeEngine implements TranslationEngine {
  @override
  bool supported = true;
  bool fail = false;
  Completer<String>? pending;
  final requests = <String>[];
  @override
  Future<String> translate(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
  }) async {
    requests.add('${fromKorean ? 'ko' : 'en'}:$text');
    progress('Translating on device…');
    if (fail) throw StateError('offline');
    return pending?.future ?? (fromKorean ? 'Hello' : '안녕하세요');
  }
}

class InterpreterVoiceFixture extends VoiceService {
  final readings = <String>[];
  @override
  Future<void> stop() async {
    listening = speaking = busy = false;
    recognitionPhase = RecognitionPhase.idle;
    notifyListeners();
  }

  @override
  Future<void> listen(String language) async {
    transcript = finalTranscript = language == 'ko' ? '안녕하세요' : 'Hello';
    recognitionPhase = RecognitionPhase.completed;
    recognitionSerial++;
    notifyListeners();
  }

  @override
  Future<void> say(String text) async {
    readings.add('ko:$text');
  }

  @override
  Future<void> sayEnglish(String text) async {
    readings.add('en:$text');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  test(
    'bidirectional results preserve original source and canonical ko/en',
    () async {
      final e = FakeEngine();
      final c = TranslationController(engine: e);
      await c.translate(' 안녕하세요 ');
      expect(c.result!.en, 'Hello');
      expect(c.result!.ko, '안녕하세요');
      c.swap();
      await c.translate('Hello');
      expect(c.result!.ko, '안녕하세요');
      expect(c.result!.en, 'Hello');
      expect(e.requests, ['ko:안녕하세요', 'en:Hello']);
      c.dispose();
    },
  );
  test(
    'unsupported and empty input never call engine or generate fake result',
    () async {
      final e = FakeEngine()..supported = false;
      final c = TranslationController(engine: e);
      await c.translate('hello');
      expect(c.result, isNull);
      expect(c.status, contains('unavailable'));
      expect(e.requests, isEmpty);
      await c.translate(' ');
      expect(c.status, contains('Enter'));
      c.dispose();
    },
  );
  test('failure clears previous result and provides retry', () async {
    final e = FakeEngine();
    final actual = TranslationController(engine: e);
    await actual.translate('안녕');
    e.fail = true;
    await actual.translate('실패');
    expect(actual.result, isNull);
    expect(actual.status, contains('retry'));
    actual.dispose();
  });
  test('editing swapping and disposal discard late translation', () async {
    final e = FakeEngine()..pending = Completer<String>();
    final c = TranslationController(engine: e);
    final operation = c.translate('old');
    c.swap();
    e.pending!.complete('late');
    await operation;
    expect(c.result, isNull);
    expect(c.busy, false);
    c.dispose();
  });
  test('English TTS followed by learning uses en-US then ko-KR', () async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
          c,
        ) async {
          calls.add(c);
          return c.method == 'isLanguageAvailable' ? true : 1;
        });
    final v = VoiceService();
    await v.sayEnglish('Hello');
    await v.say('안녕');
    expect(
      calls.where((c) => c.method == 'setLanguage').map((c) => c.arguments),
      ['en-US', 'ko-KR'],
    );
    await v.stop();
    v.dispose();
  });
  testWidgets(
    'typed translation joins conversation and survives direction switching',
    (t) async {
      final v = InterpreterVoiceFixture(), e = FakeEngine();
      await t.pumpWidget(
        MaterialApp(
          home: InterpreterPage(voice: v, engine: e),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.byTooltip('Keyboard input'));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), '안녕하세요');
      await t.tap(find.text('Translate with HY-C'));
      await t.pumpAndSettle();
      expect(find.text('Hello', findRichText: true), findsOneWidget);
      expect(e.requests, ['ko:안녕하세요']);
      await t.tap(find.byTooltip('Switch languages'));
      await t.pumpAndSettle();
      expect(find.text('Hello', findRichText: true), findsOneWidget);
      expect(find.text('English → Korean'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      v.dispose();
    },
  );
  testWidgets(
    'unsupported translator fits small phone and exposes no fake translation',
    (t) async {
      t.view.physicalSize = const Size(320, 568);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final v = VoiceService();
      await t.pumpWidget(
        MaterialApp(
          home: InterpreterPage(
            voice: v,
            engine: FakeEngine()..supported = false,
          ),
        ),
      );
      expect(find.textContaining('Translation unavailable'), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      v.dispose();
    },
  );
  testWidgets(
    'both microphone buttons translate directly and copy the actual output',
    (t) async {
      final v = InterpreterVoiceFixture();
      String? copied;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              copied = call.arguments['text'] as String;
            }
            return null;
          });
      await t.pumpWidget(
        MaterialApp(
          home: InterpreterPage(voice: v, engine: FakeEngine()),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('mic-ko')));
      await t.pumpAndSettle();
      expect(v.readings, ['en:Hello']);
      await t.ensureVisible(find.text('Copy'));
      await t.tap(find.text('Copy'));
      await t.pumpAndSettle();
      expect(copied, 'Hello');
      await t.tap(find.byKey(const ValueKey('mic-en')));
      await t.pumpAndSettle();
      expect(v.readings, ['en:Hello', 'ko:안녕하세요']);
      expect(find.byKey(const ValueKey('message-2')), findsOneWidget);
      await t.pumpWidget(const SizedBox());
      v.dispose();
    },
  );
}
