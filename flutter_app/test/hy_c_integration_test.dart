import 'package:ganpan/reference/reference_widgets.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/reference/reference_tools.dart';
import 'package:ganpan/translation/conversation_controller.dart';
import 'package:ganpan/translation/hy_c_translation_engine.dart';
import 'package:ganpan/translation/hy_model_access.dart';
import 'package:ganpan/translation/hy_runtime.dart';
import 'package:ganpan/translation/hy_terminology.dart';
import 'package:ganpan/translation/translation_configuration.dart';
import 'package:ganpan/translation/translation_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'conversation_test.dart' show ConversationVoice;

class ExistingHyModel implements HyModelAccess {
  @override
  bool supported = true;
  String? failure;
  int verifications = 0;
  @override
  Future<bool> exists() async => failure == null;
  @override
  Future<String> verifiedPath() async {
    verifications++;
    if (failure != null) throw PlatformException(code: failure!);
    return '/existing/private/Hy-MT2-1.8B-Q4_K_M.gguf';
  }

  @override
  Future<bool> importExisting() async => true;
}

class RecordingHyRuntime implements HyRuntime {
  final paths = <String>[], prompts = <String>[];
  Completer<HyOutput>? pending;
  HyOutput output = const HyOutput('계산서를 주시겠어요?');
  int cancelled = 0, disposed = 0;
  @override
  Future<void> load(String path) async => paths.add(path);
  @override
  Future<HyOutput> generate(String prompt) async {
    prompts.add(prompt);
    return pending?.future ?? output;
  }

  @override
  void cancel() {
    cancelled++;
  }

  @override
  Future<void> dispose() async {
    disposed++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late HyTerminology terms;
  late ExistingHyModel models;
  late RecordingHyRuntime runtime;
  late HyCTranslationEngine engine;
  setUp(() {
    final glossary = jsonDecode(
      File('assets/translation/hy-c-glossary.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    terms = HyTerminology(
      (glossary['terms'] as List)
          .map((t) => Map<String, dynamic>.from(t as Map))
          .toList(),
    );
    models = ExistingHyModel();
    runtime = RecordingHyRuntime();
    engine = HyCTranslationEngine(
      models: models,
      runtimeFactory: () => runtime,
      terminologyLoader: () async => terms,
    );
    SharedPreferences.setMockInitialValues({
      'ganpan.interpreter.autoTts.v1': true,
      'unrelated.setting': 'preserve-me',
      'saved.learning.sentinel': 'keep-me',
    });
  });
  tearDown(() async {
    await engine.releaseModel();
    engine.dispose();
  });

  test('production factory always chooses local HY-C', () {
    final actual = TranslationConfiguration.create();
    expect(actual, isA<HyCTranslationEngine>());
    (actual as HyCTranslationEngine).dispose();
  });

  test(
    'ambiguous words never activate terminology without confirmed senses',
    () {
      for (final source in [
        'Could I have the bill?',
        'Which platform?',
        'I want to go upstairs.',
        'Check out this jacket.',
        'The bill was debated in parliament.',
      ]) {
        final prompt = terms.prompt(source, fromKorean: false);
        expect(prompt, isNot(contains('Reference the following')));
        expect(prompt, endsWith('\n\n$source'));
      }
      expect(
        terms.prompt(
          'The platform supports offline maps.',
          fromKorean: false,
          confirmedSenses: {'untrusted-location'},
        ),
        isNot(contains('Reference')),
      );
    },
  );

  test(
    'verified meanings use unchanged lab HY-C prompt in both directions',
    () {
      const source = 'Could I have the bill, please?';
      expect(
        terms.prompt(
          source,
          fromKorean: false,
          confirmedSenses: {'restaurant-bill'},
        ),
        'Reference the following translations:\nbill translates to 계산서\n'
        'Translate the following text into Korean. Note that you must ONLY output '
        'the translated result without any additional explanation:\n$source',
      );
      const korean = '계산서는 두 장으로 나눠 주시겠어요?';
      expect(
        terms.prompt(
          korean,
          fromKorean: true,
          confirmedSenses: {'restaurant-bill'},
        ),
        contains('계산서 translates to bill'),
      );
      expect(
        terms.prompt(
          korean,
          fromKorean: true,
          confirmedSenses: {'restaurant-bill'},
        ),
        endsWith('\n$korean'),
      );
      expect(
        terms.prompt(
          'billowing smoke',
          fromKorean: false,
          confirmedSenses: {'restaurant-bill'},
        ),
        isNot(contains('Reference')),
      );
    },
  );

  test(
    'one local inference preserves source and model output without HTTP',
    () async {
      await HttpOverrides.runZoned(() async {
        final result = await translateWithMetadata(
          engine,
          'I took half a tablet at 8:20, not two tablets.',
          fromKorean: false,
          progress: (_) {},
          confirmedSenses: {'restaurant-bill'},
        );
        expect(result.engine, 'hy-c');
        expect(result.origin, TranslationOrigin.device);
        expect(result.source, 'I took half a tablet at 8:20, not two tablets.');
        expect(result.translated, runtime.output.text);
        expect(runtime.paths.single, startsWith('/existing/private/'));
        expect(runtime.prompts, hasLength(1));
        expect(runtime.prompts.single, endsWith(result.source));
        expect(models.verifications, 1);
      }, createHttpClient: (_) => throw StateError('Network must not be used'));
    },
  );

  test(
    'missing or mismatched model never calls inference or downloads',
    () async {
      for (final failure in ['modelMissing', 'modelInvalid']) {
        models.failure = failure;
        await expectLater(
          engine.translate('Hello', fromKorean: false, progress: (_) {}),
          throwsA(
            isA<TranslationFailure>().having(
              (e) => e.code.name,
              'code',
              failure,
            ),
          ),
        );
      }
      expect(runtime.paths, isEmpty);
      expect(runtime.prompts, isEmpty);
    },
  );

  test(
    'truncated output is rejected and cancellation drains before disposal',
    () async {
      runtime.output = const HyOutput('partial', truncated: true);
      await expectLater(
        engine.translate('Hello', fromKorean: false, progress: (_) {}),
        throwsA(
          isA<TranslationFailure>().having(
            (e) => e.code,
            'code',
            TranslationFailureCode.invalidResponse,
          ),
        ),
      );
      runtime.pending = Completer<HyOutput>();
      final future = engine.translate(
        'Late',
        fromKorean: false,
        progress: (_) {},
      );
      final assertion = expectLater(
        future,
        throwsA(
          isA<TranslationFailure>().having(
            (e) => e.code,
            'code',
            TranslationFailureCode.cancelled,
          ),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      final releasing = engine.releaseModel();
      expect(runtime.disposed, 0);
      await expectLater(
        engine.translate('Another', fromKorean: false, progress: (_) {}),
        throwsA(
          isA<TranslationFailure>().having(
            (e) => e.code,
            'code',
            TranslationFailureCode.busy,
          ),
        ),
      );
      runtime.pending!.complete(const HyOutput('late output'));
      await assertion;
      await releasing;
      expect(runtime.disposed, 1);
    },
  );

  test(
    'cancelling the production conversation suppresses late result and TTS',
    () async {
      final voice = ConversationVoice();
      final conversation = ConversationController(voice: voice, engine: engine);
      runtime.pending = Completer<HyOutput>();
      final operation = conversation.send('Hello', fromKorean: false);
      await Future<void>.delayed(Duration.zero);
      conversation.cancelTranslation();
      runtime.pending!.complete(const HyOutput('Late translation'));
      await operation;
      expect(
        conversation.messages.single.failure,
        TranslationFailureCode.cancelled,
      );
      expect(conversation.messages.single.result, isNull);
      expect(voice.readings, isEmpty);
      conversation.dispose();
      voice.dispose();
    },
  );

  testWidgets(
    'actual translator UI uses HY-C and preserves STT/TTS/direction/settings',
    (t) async {
      final voice = ConversationVoice();
      final prefs = await SharedPreferences.getInstance();
      final store = LearningStore(prefs);
      await t.pumpWidget(
        MaterialApp(
          home: ReferenceTranslator(store: store, voice: voice, engine: engine),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('hy-c-settings')));
      await t.pumpAndSettle();
      final sense = find.byKey(const ValueKey('hy-sense-restaurant-bill'));
      await t.ensureVisible(sense);
      await t.tap(sense);
      await t.tap(find.text('Close'));
      await t.pumpAndSettle();
      await t.enterText(
        find.byKey(const ValueKey('translator-input')),
        'Could I have the bill?',
      );
      await t.tap(find.byKey(const ValueKey('translator-send')));
      await t.pumpAndSettle();
      expect(runtime.prompts.single, endsWith('Could I have the bill?'));
      expect(runtime.prompts.single, contains('bill translates to 계산서'));
      expect(find.text(runtime.output.text), findsWidgets);
      expect(voice.readings, ['ko:${runtime.output.text}']);
      expect(
        find.byKey(const ValueKey('translation-server-mode')),
        findsNothing,
      );
      expect(find.byKey(const ValueKey('pairing-code-input')), findsNothing);
      final swap = find.byKey(const ValueKey('translator-swap'));
      await Scrollable.ensureVisible(t.element(swap), alignment: .5);
      await t.pumpAndSettle();
      await t.tap(swap);
      await t.pumpAndSettle();
      expect(
        t
            .widget<TextField>(find.byKey(const ValueKey('translator-input')))
            .decoration!
            .hintText,
        'Type in Korean',
      );
      final currentMic = find.byKey(const ValueKey('translator-mic'));
      await t.tap(
        currentMic.evaluate().isNotEmpty
            ? currentMic
            : find.byKey(const ValueKey('translator-mic-ko')),
      );
      await t.pumpAndSettle();
      expect(voice.microphones, ['ko']);
      runtime.output = const HyOutput('Hello');
      voice.complete('안녕하세요');
      await t.pumpAndSettle();
      expect(runtime.prompts.last, contains('into English'));
      expect(voice.readings.last, 'en:Hello');
      expect(prefs.getString('unrelated.setting'), 'preserve-me');
      expect(prefs.getString('saved.learning.sentinel'), 'keep-me');
      await t.pumpWidget(const SizedBox());
      store.dispose();
      voice.dispose();
    },
  );

  testWidgets(
    'missing model is actionable in the real translator without a server',
    (t) async {
      models.failure = 'modelMissing';
      final voice = ConversationVoice();
      final store = LearningStore(await SharedPreferences.getInstance());
      await t.pumpWidget(
        MaterialApp(
          home: ReferenceTranslator(store: store, voice: voice, engine: engine),
        ),
      );
      await t.pumpAndSettle();
      await t.enterText(
        find.byKey(const ValueKey('translator-input')),
        'Hello',
      );
      await t.tap(find.byKey(const ValueKey('translator-send')));
      await t.pumpAndSettle();
      expect(
        find.text('Select an existing GGUF file before translating.'),
        findsOneWidget,
      );
      expect(
        t.widget<RButton>(find.byKey(const ValueKey('translator-send'))).onTap,
        isNull,
      );
      expect(models.verifications, 0);
      expect(find.byKey(const ValueKey('hy-c-settings')), findsOneWidget);
      expect(runtime.prompts, isEmpty);
      expect(voice.readings, isEmpty);
      await t.pumpWidget(const SizedBox());
      store.dispose();
      voice.dispose();
    },
  );
}
