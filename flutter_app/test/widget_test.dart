import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/content.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/voice_service.dart';

import 'package:ganpan/screens/photo_lesson.dart';
import 'package:ganpan/data/signs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (call) async => 1,
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugin.csdcorp.com/speech_to_text'),
          (call) async => false,
        );
  });
  Future<LearningStore> store() async =>
      LearningStore(await SharedPreferences.getInstance());
  test(
    'all six situations contain words with unique ids and valid quiz choices',
    () {
      expect(words.map((w) => w.id).toSet().length, words.length);
      for (final c in categories) {
        expect(words.where((w) => w.category == c), isNotEmpty);
      }
      for (final w in words) {
        final q = Question(w, Random(42));
        expect(q.options.length, 4);
        expect(q.options.toSet().length, 4);
        expect(q.isCorrect(w.en), true);
        expect(q.isCorrect(q.options.firstWhere((o) => o != w.en)), false);
      }
    },
  );
  test(
    'marks, quiz results, and missed words survive store recreation',
    () async {
      final s = await store();
      await s.mark('coffee', 'known');
      await s.mark('exit', 'review');
      await s.recordQuiz(1, 2, ['menu']);
      final restored = await store();
      expect(restored.known, 1);
      expect(restored.review.map((w) => w.id), containsAll(['exit', 'menu']));
      expect(restored.quizzes.single['correct'], 1);
      await restored.mark('exit', 'known');
      expect(restored.review.map((w) => w.id), isNot(contains('exit')));
    },
  );
  test('corrupt storage is handled without crashing', () async {
    SharedPreferences.setMockInitialValues({LearningStore.key: 'broken json'});
    final s = await store();
    expect(s.warning, isNotNull);
    expect(s.known, 0);
  });
  test(
    'unsupported STT reports an actionable status without fake text',
    () async {
      final voice = VoiceService();
      await voice.listen('ko');
      expect(voice.listening, false);
      expect(voice.transcript, isEmpty);
      expect(
        voice.status,
        anyOf(contains('unavailable'), contains('permission denied')),
      );
    },
  );
  test('TTS requests Korean text and reports missing Korean voices', () async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
          call,
        ) async {
          calls.add(call);
          return call.method == 'isLanguageAvailable' ? true : 1;
        });
    final voice = VoiceService();
    await voice.say('커피');
    expect(calls.any((c) => c.method == 'speak'), true);
    expect(
      calls.any((c) => c.method == 'setLanguage' && c.arguments == 'ko-KR'),
      true,
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (call) async => false,
        );
    await voice.stop();
    await voice.say('커피');
    expect(voice.status, contains('Korean voice is unavailable'));
  });
  test('speech comparison ignores spacing and punctuation, not words', () {
    expect(normalizeSpeech('커피 한 잔 주세요.'), normalizeSpeech('커피한잔주세요'));
    expect(normalizeSpeech('물 주세요'), isNot(normalizeSpeech('커피 주세요')));
  });
  testWidgets('320px lesson flow saves a review mark and completes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final s = await store();
    await tester.pumpWidget(
      MaterialApp(
        home: LessonPage(
          store: s,
          voice: VoiceServiceForTest(),
          items: [words.first],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reveal meaning'));
    await tester.pumpAndSettle();
    expect(find.text('Coffee'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Review again'), 150);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review again'));
    await tester.pumpAndSettle();
    expect(find.text('A little win today.'), findsOneWidget);
    expect(s.review.single.id, 'coffee');
    expect(tester.takeException(), isNull);
  });
  testWidgets('quiz wrong answer, result persistence, retry, correct answer', (
    tester,
  ) async {
    final s = await store();
    await s.mark('coffee', 'known');
    await tester.pumpWidget(
      MaterialApp(
        home: QuizPage(store: s, items: [words.first]),
      ),
    );
    await tester.pumpAndSettle();
    final wrong = words
        .firstWhere(
          (w) => w.en != 'Coffee' && find.text(w.en).evaluate().isNotEmpty,
        )
        .en;
    await tester.tap(find.text(wrong));
    await tester.pumpAndSettle();
    expect(find.text('Not quite. Correct answer: Coffee'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('See results'), 150);
    await tester.pumpAndSettle();
    await tester.tap(find.text('See results'));
    await tester.pumpAndSettle();
    expect(s.quizzes.single['correct'], 0);
    expect(s.review.single.id, 'coffee');
    await tester.tap(find.text('Retry missed questions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Coffee'));
    await tester.pumpAndSettle();
    expect(find.text('Correct!'), findsOneWidget);
  });
  testWidgets('emergency confirmation shows number and cancel does not dial', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: EmergencyPage(voice: VoiceServiceForTest())),
    );
    await tester.tap(find.text('112 · Police'));
    await tester.pumpAndSettle();
    expect(find.text('Police · 112'), findsOneWidget);
    expect(find.text('Open dialer · 112'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });
  testWidgets('interpreter opens input without fabricating a translation', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: VoicePage(voice: VoiceServiceForTest(), interpreter: true),
      ),
    );
    expect(find.text('Interpreter'), findsOneWidget);
    await tester.tap(find.byTooltip('Keyboard input'));
    await tester.pumpAndSettle();
    expect(find.text('Korean text'), findsOneWidget);
    expect(find.text('Read translation'), findsNothing);
  });
  testWidgets('home and review fit mobile widths', (tester) async {
    final s = await store();
    for (final width in [320.0, 390.0, 428.0]) {
      tester.view.physicalSize = Size(width, 844);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(GanpanApp(store: s));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('home-interpreter')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  testWidgets('speech, emergency and progress screens fit 320px', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final page in <Widget>[
      VoicePage(voice: VoiceServiceForTest()),
      VoicePage(voice: VoiceServiceForTest(), interpreter: true),
      EmergencyPage(voice: VoiceServiceForTest()),
    ]) {
      await tester.pumpWidget(MaterialApp(home: page));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    await tester.pumpWidget(GanpanApp(store: await store()));
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is NavigationDestination && w.label == 'Settings',
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-learning')));
    await tester.pumpAndSettle();
    expect(find.text('Romanization'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is NavigationDestination && w.label == 'Settings',
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-advanced')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.widgetWithText(ListTile, 'Review list and filters'),
    );
    await tester.tap(find.widgetWithText(ListTile, 'Review list and filters'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nothing to review yet'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets(
    'photo lesson buttons, duplicate input and undo restore judgment',
    (tester) async {
      final s = await store();
      await tester.pumpWidget(
        MaterialApp(
          home: PhotoLesson(
            store: s,
            voice: VoiceServiceForTest(),
            items: signCards.take(2).toList(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Image), findsOneWidget);
      await tester.tap(find.text('I know'));
      await tester.tap(find.text('I know'));
      await tester.pumpAndSettle();
      expect(s.marks['sign:coffee'], 'known');
      expect(s.marks['sign:takeaway'], isNull);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(s.marks['sign:coffee'], isNull);
      expect(find.text('1 of 2'), findsOneWidget);
      await tester.drag(
        find.byKey(const ValueKey('learning-card')),
        const Offset(-180, 0),
      );
      await tester.pumpAndSettle();
      expect(s.marks['sign:coffee'], 'review');
      await tester.pump(const Duration(seconds: 6));
      expect(find.text('Undo'), findsNothing);
    },
  );
  testWidgets('empty photo deck stays usable', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PhotoLesson(
          store: await store(),
          voice: VoiceServiceForTest(),
          items: const [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No cards in this lesson.'), findsOneWidget);
  });
}

class VoiceServiceForTest extends VoiceService {
  @override
  Future<void> stop() async {}
}
