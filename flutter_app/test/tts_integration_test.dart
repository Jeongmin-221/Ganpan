import 'package:ganpan/reference/reference_home.dart';

import 'support/travel_navigation.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/voice_service.dart';
import 'package:ganpan/voice_navigation.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/path/path_store.dart';
import 'package:ganpan/path/curriculum.dart';
import 'package:ganpan/path/stage_lesson.dart';
import 'package:ganpan/screens/settings_panel.dart';
import 'package:ganpan/screens/card_preview.dart';
import 'package:ganpan/screens/photo_lesson.dart';
import 'package:ganpan/data/signs.dart';

class RecordingVoice extends VoiceService {
  final texts = <String>[];
  int stops = 0;
  bool fail = false;
  @override
  Future<void> say(String text) async {
    texts.add(text);
    speaking = !fail;
    activeText = fail ? '' : text;
    status = fail
        ? 'Korean voice is unavailable.'
        : 'Korean voice requested. Tap the same Listen button to stop.';
    notifyListeners();
  }

  @override
  Future<void> stop() async {
    stops++;
    speaking = false;
    activeText = '';
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const channel = MethodChannel('flutter_tts');
  final calls = <MethodCall>[];
  late VoiceService voice;
  dynamic Function(MethodCall)? response;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    calls.clear();
    response = null;
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (response != null) {
        return response!(call);
      }
      if (call.method == 'getVoices') {
        return [
          {'name': 'English', 'locale': 'en-US'},
          {
            'name': 'Online',
            'locale': 'ko-KR',
            'network_required': 'true',
            'quality': '500',
          },
          {
            'name': 'Installed',
            'locale': 'ko-KR',
            'network_required': 'false',
            'quality': '400',
          },
        ];
      }
      return call.method == 'isLanguageAvailable' ? true : 1;
    });
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugin.csdcorp.com/speech_to_text'),
      (_) async => false,
    );
    voice = VoiceService();
  });
  tearDown(() {
    voice.dispose();
  });
  Future<LearningStore> store() async =>
      LearningStore(await SharedPreferences.getInstance());
  Future<void> event(String name) =>
      voice.tts.platformCallHandler(MethodCall('speak.$name', 'engine error'));
  Iterable<MethodCall> getCalls(String method) =>
      calls.where((c) => c.method == method);

  test('initializes ko-KR and selects an installed offline Korean voice without vendor IDs', () async {
    await voice.say('커피');
    expect(getCalls('setLanguage').single.arguments, 'ko-KR');
    expect(getCalls('setVoice').single.arguments, {
      'name': 'Installed',
      'locale': 'ko-KR',
    });
    expect(getCalls('speak').single.arguments, '커피');
    expect(
      calls.indexWhere((c) => c.method == 'setLanguage'),
      lessThan(calls.indexWhere((c) => c.method == 'speak')),
    );
    expect(getCalls('awaitSpeakCompletion').single.arguments, false);
  });
  test('enumeration failure falls back to supported language', () async {
    response = (c) {
      if (c.method == 'getVoices') throw PlatformException(code: 'unsupported');
      return c.method == 'isLanguageAvailable' ? true : 1;
    };
    await voice.say('약국');
    expect(getCalls('speak').length, 1);
    expect(voice.hasError, false);
  });
  test(
    'missing language never speaks and gives installation guidance',
    () async {
      response = (c) => c.method == 'isLanguageAvailable' ? false : 1;
      await voice.say('커피');
      expect(getCalls('speak'), isEmpty);
      expect(voice.status, contains('install Korean voice data'));
      expect(voice.activeText, isEmpty);
      expect(voice.speaking, false);
      expect(voice.busy, false);
    },
  );
  test('language configuration rejection fails before speaking', () async {
    response = (c) => c.method == 'setLanguage'
        ? 0
        : c.method == 'isLanguageAvailable'
        ? true
        : 1;
    await voice.say('커피');
    expect(getCalls('speak'), isEmpty);
    expect(voice.hasError, true);
  });
  test('blank text stops existing sound and never speaks blank', () async {
    await voice.say('   ');
    expect(getCalls('speak'), isEmpty);
    expect(voice.speaking, false);
    expect(voice.status, contains('Nothing to read'));
  });
  test('word and sentence preserve Korean originals', () async {
    await voice.say('커피');
    await event('onComplete');
    await voice.say('커피 한 잔 주세요.');
    expect(getCalls('speak').map((c) => c.arguments), ['커피', '커피 한 잔 주세요.']);
  });
  test(
    'new text stops previous speech; same active text toggles stop',
    () async {
      await voice.say('커피');
      await voice.say('약국');
      await voice.say('약국');
      expect(getCalls('speak').length, 2);
      final names = calls.map((c) => c.method).toList();
      expect(names.sublist(names.indexOf('speak') + 1), contains('stop'));
      expect(voice.speaking, false);
    },
  );
  test(
    'rapid preparation requests discard intermediate and stale work',
    () async {
      final pending = Completer<bool>();
      response = (c) => c.method == 'isLanguageAvailable' ? pending.future : 1;
      final first = voice.say('커피');
      await Future<void>.delayed(Duration.zero);
      final second = voice.say('약국');
      final third = voice.say('편의점');
      pending.complete(true);
      await Future.wait([first, second, third]);
      expect(getCalls('speak').map((c) => c.arguments), ['편의점']);
      expect(voice.activeText, '편의점');
    },
  );
  test('stopped request cannot restore UI through old callbacks', () async {
    await voice.say('커피');
    final oldComplete = voice.tts.completionHandler!;
    await voice.stop();
    await voice.say('약국');
    oldComplete();
    expect(voice.activeText, '약국');
    expect(voice.speaking, true);
  });
  test('completion and cancel reset active state', () async {
    await voice.say('커피');
    await event('onStart');
    await event('onComplete');
    expect(voice.status, 'Audio finished.');
    expect(voice.activeText, isEmpty);
    expect(voice.speaking, false);
    await voice.say('약국');
    await event('onCancel');
    expect(voice.status, 'Audio stopped.');
    expect(voice.speaking, false);
  });
  test(
    'error and rejected start clear activity with actionable retry',
    () async {
      await voice.say('커피');
      await event('onError');
      expect(voice.hasError, true);
      expect(voice.speaking, false);
      expect(voice.activeText, isEmpty);
      response = (c) => c.method == 'speak'
          ? 0
          : c.method == 'isLanguageAvailable'
          ? true
          : 1;
      await voice.say('약국');
      expect(voice.status, contains('could not start'));
      expect(voice.speaking, false);
    },
  );
  test(
    'completion arriving before speak response is never overwritten',
    () async {
      response = (c) async {
        if (c.method == 'speak') {
          await event('onComplete');
          return 1;
        }
        return c.method == 'isLanguageAvailable' ? true : 1;
      };
      await voice.say('커피');
      expect(voice.status, 'Audio finished.');
      expect(voice.speaking, false);
    },
  );
  test(
    'native saved rates and web normal mapping are platform appropriate',
    () async {
      voice.rate = .58;
      await voice.say('커피');
      expect(getCalls('setSpeechRate').single.arguments, .58);
      expect(VoiceService.engineRate(.42, web: true), 1);
      expect(VoiceService.engineRate(.3, web: true), lessThan(1));
      expect(VoiceService.engineRate(.58, web: true), greaterThan(1));
    },
  );
  test(
    'STT initialization stops TTS first and invalidates its callbacks',
    () async {
      await voice.say('커피');
      final oldStart = voice.tts.startHandler!;
      calls.clear();
      await voice.listen('ko');
      oldStart();
      expect(calls.first.method, 'stop');
      expect(voice.speaking, false);
      expect(voice.activeText, isEmpty);
    },
  );
  test('TTS request invalidates a pending microphone initialization', () async {
    final pending = Completer<bool>();
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugin.csdcorp.com/speech_to_text'),
      (c) async => c.method == 'initialize' ? pending.future : false,
    );
    final mic = voice.listen('ko');
    await Future<void>.delayed(Duration.zero);
    await voice.say('커피');
    pending.complete(true);
    await mic;
    expect(voice.listening, false);
    expect(voice.activeText, '커피');
  });
  test('disposing invalidates engine callbacks and stops output', () async {
    await voice.say('커피');
    final oldStart = voice.tts.startHandler!;
    voice.dispose();
    oldStart();
    await Future<void>.delayed(Duration.zero);
    expect(voice.speaking, false);
    expect(getCalls('stop').length, greaterThan(1));
    // A fresh instance is used by common tearDown.
    voice = VoiceService();
  });

  Future<StageAttempt> mountStage(
    WidgetTester t,
    ExerciseType type,
    RecordingVoice v,
  ) async {
    final path = PathStore(await store());
    path.completed.addAll(curriculum.map((s) => s.id));
    final a = (await path.start(
      stagesFor('food').firstWhere((s) => s.type == type),
      retry: true,
    ))!;
    await t.pumpWidget(
      MaterialApp(
        home: StageLesson(store: path, attempt: a, voice: v),
      ),
    );
    await t.pumpAndSettle();
    return a;
  }

  testWidgets('sign and word buttons speak only the problem target', (t) async {
    final v = RecordingVoice();
    for (final type in [ExerciseType.sign, ExerciseType.word]) {
      await t.pumpWidget(const SizedBox());
      final a = await mountStage(t, type, v);
      await t.ensureVisible(find.text('Listen in Korean'));
      await t.tap(find.text('Listen in Korean'));
      await t.pumpAndSettle();
      expect(v.texts.last, a.stage.questions.first.card.ko);
      expect(a.answers, isEmpty);
    }
  });
  testWidgets('sentence audio and full Korean appear only after checking', (
    t,
  ) async {
    final v = RecordingVoice();
    final a = await mountStage(t, ExerciseType.sentence, v);
    final q = a.stage.questions.first;
    expect(find.text('Listen to completed sentence'), findsNothing);
    expect(find.text(q.card.example), findsNothing);
    await t.ensureVisible(find.byKey(ValueKey('option-${q.answer}')));
    await t.tap(find.byKey(ValueKey('option-${q.answer}')));
    await t.pumpAndSettle();
    await t.tap(find.text('Check answer'));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Listen to completed sentence'));
    await t.tap(find.text('Listen to completed sentence'));
    await t.pumpAndSettle();
    expect(v.texts.single, q.card.example);
  });
  testWidgets(
    'listening failure never reveals source automatically; explicit fallback can proceed',
    (t) async {
      final v = RecordingVoice()..fail = true;
      final a = await mountStage(t, ExerciseType.listening, v);
      final q = a.stage.questions.first;
      expect(find.text('Text alternative: ${q.card.ko}'), findsNothing);
      await t.tap(find.text('Listen in Korean'));
      await t.pumpAndSettle();
      expect(v.texts.single, q.card.ko);
      expect(find.text('Text alternative: ${q.card.ko}'), findsNothing);
      expect(a.answers, isEmpty);
      await t.ensureVisible(find.text('Show text instead of audio'));
      await t.tap(find.text('Show text instead of audio'));
      await t.pumpAndSettle();
      expect(find.text('Text alternative: ${q.card.ko}'), findsOneWidget);
      await t.ensureVisible(find.byKey(ValueKey('option-${q.answer}')));
      await t.tap(find.byKey(ValueKey('option-${q.answer}')));
      await t.pumpAndSettle();
      await t.tap(find.text('Check answer'));
      await t.pumpAndSettle();
      expect(find.text('${q.card.ko} · ${q.card.en}'), findsOneWidget);
      expect(a.answers.length, 1);
      final stops = v.stops;
      await t.tap(find.text('Continue'));
      await t.pumpAndSettle();
      expect(v.stops, greaterThan(stops));
      expect(find.text('Text alternative: ${q.card.ko}'), findsNothing);
    },
  );
  testWidgets(
    'Collection detail word and example are separate original Korean requests',
    (t) async {
      final v = RecordingVoice();
      await t.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (c) => Scaffold(
              body: TextButton(
                onPressed: () => showCardPreview(c, signCards.first, v),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.text('Open'));
      await t.pumpAndSettle();
      await t.ensureVisible(find.text('Listen'));
      await t.tap(find.text('Listen'));
      await t.pumpAndSettle();
      expect(v.texts.last, signCards.first.ko);
      await t.ensureVisible(find.text('Listen to sentence'));
      await t.pumpAndSettle();
      await t.tap(find.text('Listen to sentence'));
      await t.pumpAndSettle();
      expect(v.texts.last, signCards.first.example);
    },
  );
  testWidgets('Review word and sentence playback never grades a card', (
    t,
  ) async {
    final s = await store();
    final v = RecordingVoice();
    await t.pumpWidget(
      MaterialApp(
        home: PhotoLesson(
          store: s,
          voice: v,
          items: [signCards.first],
          title: 'Review',
          mode: 'review',
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byTooltip('Listen to word'));
    await t.pumpAndSettle();
    expect(v.texts.last, signCards.first.ko);
    expect(s.events, isEmpty);
    await t.tap(find.text('Reveal meaning'));
    await t.pumpAndSettle();
    await t.drag(find.byType(ListView), const Offset(0, -450));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Listen to sentence'));
    await t.tap(find.text('Listen to sentence'));
    await t.pumpAndSettle();
    expect(v.texts.last, signCards.first.example);
    expect(s.events, isEmpty);
  });
  testWidgets('speed presets persist and preview uses Korean sentence', (
    t,
  ) async {
    final s = await store();
    final v = RecordingVoice();
    await t.pumpWidget(
      MaterialApp(
        home: SettingsPage(store: s, voice: v),
      ),
    );
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Slow'));
    await t.tap(find.text('Slow'));
    await t.pumpAndSettle();
    expect((await store()).settings['speed'], .3);
    expect(v.rate, .3);
    await t.ensureVisible(find.text('Preview Korean voice'));
    await t.tap(find.text('Preview Korean voice'));
    await t.pumpAndSettle();
    expect(v.texts.single, '안녕하세요. 반갑습니다.');
  });
  testWidgets('Home playback state and tab navigation stop the shared engine', (
    t,
  ) async {
    final s = await store();
    await s.mark('coffee', 'known');
    await t.pumpWidget(GanpanApp(store: s));
    await t.pumpAndSettle();
    await t.tap(mainTab(1));
    await t.pumpAndSettle();
    await tapVisible(t, find.byKey(const ValueKey('vocabulary-category-cafe')));
    await t.pumpAndSettle();
    await tapVisible(t, find.byKey(const ValueKey('word-audio-coffee')));
    await t.pumpAndSettle();
    final sharedVoice = t
        .widget<ReferenceHome>(find.byType(ReferenceHome))
        .voice;
    expect(sharedVoice.speaking, isTrue);
    expect(sharedVoice.activeText, '커피');
    final stops = getCalls('stop').length;
    await t.tap(namedMainTab('Learn'));
    await t.pumpAndSettle();
    expect(getCalls('stop').length, greaterThan(stops));
    expect(sharedVoice.speaking, isFalse);
  });
  testWidgets(
    'pronunciation page plays target then stops TTS before microphone without claiming accuracy',
    (t) async {
      voice = VoiceService();
      await t.pumpWidget(MaterialApp(home: VoicePage(voice: voice)));
      await t.pumpAndSettle();
      expect(
        find.textContaining('does not measure pronunciation accuracy'),
        findsOneWidget,
      );
      await t.ensureVisible(find.text('Listen first'));
      await t.pumpAndSettle();
      await t.tap(find.text('Listen first'));
      await t.pumpAndSettle();
      expect(getCalls('speak'), isNotEmpty, reason: voice.status);
      expect(getCalls('speak').single.arguments, allCards.first.example);
      final stops = getCalls('stop').length;
      await t.ensureVisible(find.text('Start microphone'));
      await t.tap(find.text('Start microphone'));
      await t.pumpAndSettle();
      expect(getCalls('stop').length, greaterThan(stops));
      expect(voice.speaking, false);
    },
  );
  testWidgets('missing completion callback has a bounded playback indicator', (
    t,
  ) async {
    voice = VoiceService();
    await t.pumpWidget(
      MaterialApp(
        home: TextButton(
          onPressed: () => voice.say('약국'),
          child: const Text('Play'),
        ),
      ),
    );
    await t.tap(find.text('Play'));
    await t.pumpAndSettle();
    expect(voice.speaking, true, reason: voice.status);
    await t.pump(const Duration(seconds: 61));
    await t.pumpAndSettle();
    expect(voice.speaking, false);
    expect(voice.status, contains('failed to finish'));
  });
  testWidgets('route replacement disposal cannot stop the next screen audio', (
    t,
  ) async {
    voice = VoiceService();
    final nav = GlobalKey<NavigatorState>();
    final path = PathStore(await store());
    final attempt = (await path.start(curriculum.first))!;
    voiceNavigation.services.add(voice);
    addTearDown(() => voiceNavigation.services.remove(voice));
    await t.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        navigatorObservers: [voiceNavigation],
        home: StageLesson(store: path, attempt: attempt, voice: voice),
      ),
    );
    await t.pumpAndSettle();
    nav.currentState!.pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          body: TextButton(
            onPressed: () => voice.say('약국'),
            child: const Text('New audio'),
          ),
        ),
      ),
    );
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(find.text('New audio'));
    await t.pumpAndSettle();
    expect(voice.activeText, '약국');
    expect(voice.speaking, true);
    await voice.stop();
  });
}
