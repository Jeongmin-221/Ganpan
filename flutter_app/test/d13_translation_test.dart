import 'support/travel_navigation.dart';

import 'package:ganpan/translation/hy_c_translation_engine.dart';
import 'package:ganpan/translation/hy_runtime.dart';
import 'package:ganpan/translation/hy_terminology.dart';

import 'hy_c_integration_test.dart' show ExistingHyModel, RecordingHyRuntime;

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
  late RecordingHyRuntime runtime;
  late HyCTranslationEngine engine;
  final corpus = (jsonDecode(
    File('test/fixtures/d13_travel_cases.json').readAsStringSync(),
  ) as List).map((row) => Map<String, dynamic>.from(row as Map)).toList();

  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    SharedPreferences.setMockInitialValues({
      'ganpan.interpreter.autoTts.v1': false,
    });
    runtime = RecordingHyRuntime();
    engine = HyCTranslationEngine(
      models: ExistingHyModel(),
      runtimeFactory: () => runtime,
      terminologyLoader: () async {
        final glossary = jsonDecode(
          File('assets/translation/hy-c-glossary.json').readAsStringSync(),
        ) as Map;
        return HyTerminology(
          (glossary['terms'] as List)
              .map((t) => Map<String, dynamic>.from(t as Map))
              .toList(),
        );
      },
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (_) async => 1,
    );
  });
  tearDown(() async {
    await engine.releaseModel();
    engine.dispose();
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      null,
    );
    messenger.setMockMethodCallHandler(SystemChannels.platform, null);
  });

  test('D13 mock contract: corpus reaches the HY-C runtime prompt unchanged and results are not semantically rewritten', () async {
    final voice = _Voice();
    final controller = ConversationController(voice: voice, engine: engine)
      ..autoTts = false;
    addTearDown(controller.dispose);
    addTearDown(voice.dispose);
    for (final row in corpus) {
      final source = row['source'] as String,
          direction = row['fromKorean'] as bool;
      // These are deliberately NOT expected good translations. The first two
      // preserve observed bad outputs to detect hidden sentence/name rewrites.
      final modelOutput = switch (row['id']) {
        'D13-A' => '  제발 가려고 할 수 있을까요?  ',
        'D13-B' => '  나는 kim 밑에서 예약이있다.  ',
        _ => '  SYNTHETIC MODEL OUTPUT ${row['id']}  ',
      };
      runtime.output = HyOutput(modelOutput);
      await controller.send('  $source  ', fromKorean: direction);
      expect(runtime.prompts.last, contains(source));
      expect(runtime.prompts.last, contains(direction ? 'English' : 'Korean'));
      final message = controller.messages.last;
      expect(message.source, source);
      expect(message.fromKorean, direction);
      expect(message.result!.translated, modelOutput.trim());
      expect(message.result!.ko, direction ? source : modelOutput.trim());
      expect(message.result!.en, direction ? modelOutput.trim() : source);
      expect(message.failed, false);
    }
    expect(voice.readings, isEmpty);
    expect(runtime.prompts.length, corpus.length);
    expect(runtime.paths, hasLength(1));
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
          home: ReferenceTranslator(store: store, voice: voice, engine: engine),
        ),
      );
      await t.pumpAndSettle();
      Future<void> tap(Finder target) async {
        await revealCurrent(t, target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      const source = 'I have a reservation under Kim.';
      const rawResult = '나는 kim 밑에서 예약이있다.';
      runtime.output = const HyOutput(rawResult);
      await t.enterText(find.byKey(const ValueKey('translator-input')), source);
      await tap(find.byKey(const ValueKey('translator-send')));
      expect(find.text(source), findsOneWidget);
      expect(find.text(rawResult), findsOneWidget);
      expect(TravelStore(prefs).saved, isEmpty);
      await tap(find.bySemanticsLabel('Copy'));
      expect(copied, rawResult);
      await tap(find.bySemanticsLabel('Save phrase'));
      final saved = TravelStore(prefs).saved.single;
      expect(saved.ko, rawResult);
      expect(saved.en, source);
      expect(saved.engine, 'hy-c');
      expect(saved.origin, 'device');
      await tap(find.byKey(const ValueKey('translator-swap')));
      runtime.output = const HyOutput(
        'Packed',
      ); // Another bad model output, never a quality PASS.
      await t.enterText(
        find.byKey(const ValueKey('translator-input')),
        '포장해 주세요.',
      );
      await tap(find.byKey(const ValueKey('translator-send')));
      expect(runtime.prompts.last, contains('포장해 주세요.'));
      expect(runtime.prompts.last, contains('English'));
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
