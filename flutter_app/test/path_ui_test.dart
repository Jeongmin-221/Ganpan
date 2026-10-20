import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/screens/sign_home.dart';
import 'package:ganpan/screens/learning_panels.dart';
import 'package:ganpan/voice_service.dart';
import 'package:ganpan/path/curriculum.dart';
import 'package:ganpan/path/path_store.dart';
import 'package:ganpan/path/stage_lesson.dart';

class TestVoice extends VoiceService {
  final bool available;
  TestVoice({this.available = true});
  @override
  Future<void> say(String text) async {
    status = available
        ? 'Korean voice requested. Tap the same Listen button to stop.'
        : 'Korean voice is unavailable.';
    notifyListeners();
  }

  @override
  Future<void> stop() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Future<PathStore> create() async =>
      PathStore(LearningStore(await SharedPreferences.getInstance()));
  Future<void> mount(
    WidgetTester t,
    PathStore s,
    StageAttempt a, {
    TestVoice? voice,
    double scale = 1,
  }) async {
    await t.pumpWidget(
      MaterialApp(
        builder: (c, child) => MediaQuery(
          data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: StageLesson(store: s, attempt: a, voice: voice ?? TestVoice()),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> select(WidgetTester t, String answer) async {
    await t.ensureVisible(find.byKey(ValueKey('option-$answer')));
    await t.tap(find.byKey(ValueKey('option-$answer')));
    await t.pumpAndSettle();
  }

  testWidgets(
    'answer required, wrong feedback reveals correct answer, duplicate check records once',
    (t) async {
      final s = await create();
      final a = (await s.start(curriculum.first))!;
      await mount(t, s, a);
      expect(
        t
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Check answer'),
            )
            .onPressed,
        isNull,
      );
      final q = a.stage.questions.first;
      await select(t, q.options.firstWhere((v) => v != q.answer));
      await t.tap(find.text('Check answer'));
      await t.tap(find.text('Check answer'));
      await t.pumpAndSettle();
      expect(a.answers.length, 1);
      expect(a.correct, 0);
      expect(
        find.text('Not quite. Correct answer: ${q.answer}'),
        findsOneWidget,
      );
      await t.tap(find.text('Continue'));
      await t.pumpAndSettle();
      expect(a.index, 1);
      expect(s.completed, isEmpty);
    },
  );
  testWidgets(
    'pass screen unlocks next stage, next action enters correct stage',
    (t) async {
      final s = await create();
      final a = (await s.start(curriculum.first))!;
      await mount(t, s, a);
      for (final q in a.stage.questions) {
        await select(t, q.answer);
        await t.tap(find.text('Check answer'));
        await t.pumpAndSettle();
        expect(find.text('Correct!'), findsOneWidget);
        await t.tap(find.text('Continue'));
        await t.pumpAndSettle();
      }
      expect(find.text('Stage complete!'), findsOneWidget);
      expect(find.text('4 / 4 correct · 100%'), findsOneWidget);
      expect(s.completed, contains(a.stageId));
      await t.tap(find.text('Next stage'));
      await t.pumpAndSettle();
      expect(find.text('Build your words'), findsOneWidget);
      expect(find.text('Ready to check'), findsOneWidget);
    },
  );
  testWidgets(
    'word introduction hides meaning before selecting the check answer',
    (t) async {
      final s = await create();
      s.completed.add(curriculum.first.id);
      final a = (await s.start(stagesFor('food')[1]))!;
      await mount(t, s, a);
      expect(find.text(a.stage.questions.first.answer), findsOneWidget);
      expect(
        find.byKey(ValueKey('option-${a.stage.questions.first.answer}')),
        findsNothing,
      );
      await t.tap(find.text('Ready to check'));
      await t.pumpAndSettle();
      expect(
        find.byKey(ValueKey('option-${a.stage.questions.first.answer}')),
        findsOneWidget,
      );
    },
  );
  testWidgets(
    'listening requires audio request and unavailable voice never silently passes',
    (t) async {
      final s = await create();
      s.completed.addAll(stagesFor('food').take(2).map((v) => v.id));
      final a = (await s.start(stagesFor('food')[2]))!;
      await mount(t, s, a, voice: TestVoice(available: false));
      await select(t, a.stage.questions.first.answer);
      expect(
        t
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Check answer'),
            )
            .onPressed,
        isNull,
      );
      await t.ensureVisible(find.text('Listen in Korean'));
      await t.tap(find.text('Listen in Korean'));
      await t.pumpAndSettle();
      expect(find.text('Korean voice is unavailable.'), findsOneWidget);
      expect(
        t
            .widget<FilledButton>(
              find.widgetWithText(FilledButton, 'Check answer'),
            )
            .onPressed,
        isNull,
      );
      expect(a.answers, isEmpty);
      await mount(t, s, a, voice: TestVoice());
      await t.tap(find.text('Listen in Korean'));
      await t.pumpAndSettle();
      await select(t, a.stage.questions.first.answer);
      await t.tap(find.text('Check answer'));
      await t.pumpAndSettle();
      expect(find.text('Correct!'), findsOneWidget);
    },
  );
  testWidgets(
    'submitted feedback survives app recreation without grading twice',
    (t) async {
      var s = await create();
      final a = (await s.start(curriculum.first))!;
      await s.submit(a, a.stage.questions.first.answer);
      await t.pumpWidget(const SizedBox());
      s = await create();
      final restored = s.attempts[a.id]!;
      await mount(t, s, restored);
      expect(find.text('Correct!'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      expect(restored.answers.length, 1);
    },
  );
  testWidgets('all five exercise layouts fit small phone with double text', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 780);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final s = await create();
    for (final stage in stagesFor('food')) {
      if (stage.prerequisite != null) s.completed.add(stage.prerequisite!);
      final a = (await s.start(stage))!;
      await t.pumpWidget(const SizedBox());
      await mount(t, s, a, scale: 2);
      expect(t.takeException(), isNull);
      if (stage.type == ExerciseType.word) {
        await t.ensureVisible(find.text('Ready to check'));
        await t.tap(find.text('Ready to check'));
        await t.pumpAndSettle();
      }
      if (stage.type == ExerciseType.listening) {
        await t.ensureVisible(find.text('Listen in Korean'));
        await t.tap(find.text('Listen in Korean'));
        await t.pumpAndSettle();
      }
      await select(t, a.stage.questions.first.answer);
      await t.tap(find.text('Check answer'));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
      expect(
        t.getRect(find.widgetWithText(FilledButton, 'Continue')).bottom,
        lessThanOrEqualTo(780),
      );
    }
  });
  testWidgets(
    'Collection learned photos, words and field filter retain old records at 2x',
    (t) async {
      t.view.physicalSize = const Size(320, 780);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final s = await create();
      for (final w in allContent) {
        await s.learning.mark(w.id, 'known');
      }
      await t.pumpWidget(
        MaterialApp(
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(c)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: SignHome(store: s.learning),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(
        find.byWidgetPredicate(
          (w) => w is NavigationDestination && w.label == 'Collection',
        ),
      );
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('36 items'),
        120,
        scrollable: find
            .descendant(
              of: find.byKey(const PageStorageKey('collection-scroll')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('36 items'), findsOneWidget);
      await t.scrollUntilVisible(
        find.text('Little discoveries'),
        -140,
        scrollable: find
            .descendant(
              of: find.byKey(const PageStorageKey('collection-scroll')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Little discoveries'), findsOneWidget);
      await t.scrollUntilVisible(
        find.text('Transportation'),
        140,
        scrollable: find
            .descendant(
              of: find.byKey(const PageStorageKey('collection-scroll')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await t.ensureVisible(find.text('Transportation').last);
      await t.tap(find.text('Transportation').last);
      await t.pumpAndSettle();
      await t.scrollUntilVisible(
        find.text('6 items'),
        120,
        scrollable: find
            .descendant(
              of: find.byKey(const PageStorageKey('collection-scroll')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('6 items'), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );
  testWidgets(
    'completed stage can be replayed without removing successor unlock',
    (t) async {
      final s = await create();
      final stage = curriculum.first;
      final a = (await s.start(stage))!;
      for (final q in stage.questions) {
        await s.submit(a, q.answer);
        await s.advance(a);
      }
      await mount(t, s, a);
      await t.tap(find.text('Practice this stage again'));
      await t.pumpAndSettle();
      expect(find.text('1 of 4'), findsOneWidget);
      expect(find.text('Read the signs'), findsOneWidget);
      expect(s.attempts.length, 2);
      expect(s.completed, contains(stage.id));
      expect(s.status(stagesFor('food')[1]), StageStatus.available);
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: ProgressPanel(store: s.learning),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.scrollUntilVisible(find.text('Recent learning'), 120);
      await t.tap(find.text('Recent learning'));
      await t.pumpAndSettle();
      expect(find.text('커피 · Correct answer'), findsOneWidget);
      expect(find.text('커피 · Review again'), findsNothing);
    },
  );
}
