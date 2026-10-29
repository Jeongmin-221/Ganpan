import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/reference/reference_tools.dart';
import 'package:ganpan/translation/conversation_controller.dart';
import 'package:ganpan/travel/travel_store.dart';
import 'package:ganpan/voice_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Voice extends VoiceService {
  final readings = <(String, String)>[];
  @override
  Future<void> stop() async {}
  @override
  Future<void> say(String text) async {
    readings.add(('ko', text));
  }

  @override
  Future<void> sayEnglish(String text) async {
    readings.add(('en', text));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const native = MethodChannel('google_mlkit_on_device_translator');
  final corpus = (jsonDecode(
    File('test/fixtures/d13_travel_cases.json').readAsStringSync(),
  ) as List).map((row) => Map<String, dynamic>.from(row as Map)).toList();
  final nativeCalls = <MethodCall>[];
  String modelOutput = '';
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'ganpan.interpreter.autoTts.v1': false,
    });
    nativeCalls.clear();
    messenger.setMockMethodCallHandler(native, (call) async {
      nativeCalls.add(call);
      if (call.method == 'nlp#manageLanguageModelModels') return true;
      if (call.method == 'nlp#startLanguageTranslator') return modelOutput;
      return null;
    });
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (_) async => 1,
    );
  });
  tearDown(() {
    messenger.setMockMethodCallHandler(native, null);
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      null,
    );
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
  });

  test('D13 mock contract: corpus reaches ML Kit unchanged and results are not semantically rewritten', () async {
    final voice = _Voice();
    final controller = ConversationController(voice: voice)..autoTts = false;
    addTearDown(controller.dispose);
    addTearDown(voice.dispose);
    for (final row in corpus) {
      final source = row['source'] as String,
          direction = row['fromKorean'] as bool;
      // These are deliberately NOT expected good translations. The first two
      // preserve observed bad outputs to detect hidden sentence/name rewrites.
      modelOutput = switch (row['id']) {
        'D13-A' => '  제발 가려고 할 수 있을까요?  ',
        'D13-B' => '  나는 kim 밑에서 예약이있다.  ',
        _ => '  SYNTHETIC MODEL OUTPUT ${row['id']}  ',
      };
      await controller.send('  $source  ', fromKorean: direction);
      final invocation = nativeCalls.lastWhere(
        (call) => call.method == 'nlp#startLanguageTranslator',
      );
      expect(invocation.arguments['text'], source);
      expect(invocation.arguments['source'], direction ? 'ko' : 'en');
      expect(invocation.arguments['target'], direction ? 'en' : 'ko');
      expect(nativeCalls.last.method, 'nlp#closeLanguageTranslator');
      final message = controller.messages.last;
      expect(message.source, source);
      expect(message.fromKorean, direction);
      expect(message.result!.translated, modelOutput.trim());
      expect(message.result!.ko, direction ? source : modelOutput.trim());
      expect(message.result!.en, direction ? modelOutput.trim() : source);
      expect(message.failed, false);
    }
    expect(voice.readings, isEmpty);
    expect(
      nativeCalls
          .where((c) => c.method == 'nlp#closeLanguageTranslator')
          .length,
      corpus.length,
    );
    // Passing this test certifies the transport contract, NOT model quality.
  });

  testWidgets(
    'D13 UI contract: original, raw result, copy, explicit save and direction remain intact',
    (t) async {
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final prefs = await SharedPreferences.getInstance();
      final store = LearningStore(prefs), voice = _Voice();
      addTearDown(store.dispose);
      addTearDown(voice.dispose);
      String? copied;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = call.arguments['text'] as String;
        }
        return null;
      });
      await t.pumpWidget(
        MaterialApp(
          home: ReferenceTranslator(store: store, voice: voice),
        ),
      );
      await t.pumpAndSettle();
      Future<void> tap(Finder target) async {
        await Scrollable.ensureVisible(t.element(target), alignment: .5);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      const source = 'I have a reservation under Kim.';
      const rawResult = '나는 kim 밑에서 예약이있다.';
      modelOutput = rawResult;
      await t.enterText(find.byKey(const ValueKey('translator-input')), source);
      await tap(find.bySemanticsLabel('Translate'));
      expect(find.text(source), findsOneWidget);
      expect(find.text(rawResult), findsOneWidget);
      expect(TravelStore(prefs).saved, isEmpty);
      await tap(find.bySemanticsLabel('Copy'));
      expect(copied, rawResult);
      await tap(find.bySemanticsLabel('Save phrase'));
      final saved = TravelStore(prefs).saved.single;
      expect(saved.ko, rawResult);
      expect(saved.en, source);
      await tap(find.bySemanticsLabel('Swap languages'));
      modelOutput = 'Packed'; // Another bad model output, never a quality PASS.
      await t.enterText(
        find.byKey(const ValueKey('translator-input')),
        '포장해 주세요.',
      );
      await tap(find.bySemanticsLabel('Translate'));
      final invocation = nativeCalls.lastWhere(
        (c) => c.method == 'nlp#startLanguageTranslator',
      );
      expect(invocation.arguments['source'], 'ko');
      expect(invocation.arguments['target'], 'en');
      expect(find.text('포장해 주세요.'), findsOneWidget);
      expect(find.text('Packed'), findsOneWidget);
      await tap(find.bySemanticsLabel('Play translation').last);
      expect(voice.readings, [('en', 'Packed')]);
      expect(prefs.getBool('ganpan.interpreter.autoTts.v1'), false);
      expect(TravelStore(prefs).saved.length, 1);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpAndSettle();
    },
  );
}
