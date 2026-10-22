import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/path/curriculum.dart';
import 'package:ganpan/path/path_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Future<PathStore> create() async =>
      PathStore(LearningStore(await SharedPreferences.getInstance()));
  Future<StageAttempt> finish(
    PathStore s,
    LearningStage stage, {
    int? correct,
  }) async {
    final a = (await s.start(stage, retry: true))!;
    for (var i = 0; i < stage.questions.length; i++) {
      final q = stage.questions[i];
      await s.submit(
        a,
        i < (correct ?? stage.questions.length)
            ? q.answer
            : q.options.firstWhere((v) => v != q.answer),
      );
      await s.advance(a);
    }
    return a;
  }

  test('six independent fields cover 36 content references with finite ordered stages and all five types', () {
    expect(learningFields.length, 6);
    expect(
      learningFields.expand((f) => f.cardIds).toSet(),
      allContent.map((w) => w.id).toSet(),
    );
    expect(curriculum.length, 28);
    expect(curriculum.map((s) => s.type).toSet(), ExerciseType.values.toSet());
    for (final field in learningFields) {
      final stages = stagesFor(field.id);
      for (var i = 0; i < stages.length; i++) {
        expect(stages[i].order, i + 1);
        expect(stages[i].prerequisite, i == 0 ? null : stages[i - 1].id);
        expect(stages[i].questions, isNotEmpty);
        expect(
          stages[i].questions.map((q) => q.id).toSet().length,
          stages[i].questions.length,
        );
        for (final q in stages[i].questions) {
          expect(q.options.length, 4);
          expect(q.options.toSet().length, 4);
          expect(q.options.where((v) => v == q.answer).length, 1);
          expect(field.cardIds, contains(q.cardId));
        }
      }
    }
  });
  test(
    'curated sentence insertion exactly reproduces original natural example',
    () {
      for (final stage in curriculum.where(
        (s) => s.type == ExerciseType.sentence,
      )) {
        for (final q in stage.questions) {
          expect(
            cloze[q.cardId]!.replaceFirst('___', q.answer),
            q.card.example,
          );
        }
      }
    },
  );
  test(
    'first stage unlocked, locks enforced in store, fields independent',
    () async {
      final s = await create();
      for (final f in learningFields) {
        final list = stagesFor(f.id);
        expect(s.status(list.first), StageStatus.available);
        expect(s.status(list[1]), StageStatus.locked);
        expect(await s.start(list[1]), isNull);
      }
      final first = stagesFor('food').first;
      await finish(s, first);
      expect(s.status(stagesFor('food')[1]), StageStatus.available);
      expect(s.status(stagesFor('transport')[1]), StageStatus.locked);
    },
  );
  test('visiting never completes; submissions graded once including rapid duplicate', () async {
    final s = await create();
    final stage = stagesFor('food').first;
    final a = (await s.start(stage))!;
    expect(s.completed, isEmpty);
    expect(s.status(stage), StageStatus.inProgress);
    await s.advance(a);
    expect(a.index, 0);
    final q = stage.questions.first;
    final calls = await Future.wait([
      s.submit(a, q.answer),
      s.submit(a, q.options.firstWhere((v) => v != q.answer)),
    ]);
    expect(calls, [true, false]);
    expect(a.correct, 1);
    expect(a.answers.length, 1);
    expect(s.completed, isEmpty);
  });
  test('80 percent threshold passes, failure retries, completed stage never relocks successors', () async {
    final s = await create();
    final stage = stagesFor('food').first;
    var a = await finish(s, stage, correct: 3);
    expect(a.passed, false);
    expect(s.status(stagesFor('food')[1]), StageStatus.locked);
    a = await finish(s, stage);
    expect(a.passed, true);
    await finish(s, stage, correct: 0);
    expect(s.status(stage), StageStatus.completed);
    expect(s.status(stagesFor('food')[1]), StageStatus.available);
    final words = stagesFor('food')[1];
    expect(words.questions.length, 5);
    a = await finish(s, words, correct: 4);
    expect(a.passed, true);
  });
  test('selected field, submitted feedback, position and results restore after relaunch', () async {
    var s = await create();
    await s.selectField('transport');
    final stage = stagesFor('transport').first;
    final a = (await s.start(stage))!;
    await s.submit(a, stage.questions.first.answer);
    await s.flush();
    s = await create();
    expect(s.fieldId, 'transport');
    final b = (await s.start(stage))!;
    expect(b.id, a.id);
    expect(b.index, 0);
    expect(b.correct, 1);
    await s.advance(b);
    expect(b.index, 1);
    await s.submit(b, stage.questions[1].answer);
    await s.advance(b);
    final restored = await create();
    expect(restored.completed, contains(stage.id));
    expect(restored.attempts[b.id]!.passed, true);
  });
  test(
    'finished results reconcile to legacy review once with real learned counts',
    () async {
      var s = await create();
      final stage = stagesFor('food').first;
      final a = await finish(s, stage, correct: 2);
      expect(s.learning.quizzes.length, 1);
      expect(s.learning.review.length, 2);
      expect(s.learning.isLearned(stage.questions.first.cardId), true);
      expect(s.learning.known, 0);
      final events = s.learning.events.length;
      await s.syncResult(a);
      expect(s.learning.quizzes.length, 1);
      expect(s.learning.events.length, events);
      s = await create();
      await s.reconcile();
      expect(s.learning.quizzes.length, 1);
      expect(s.learning.review.length, 2);
    },
  );
  test('existing v1 migration and v2 records retained without inventing stage completion', () async {
    final legacy = jsonEncode({
      'version': 1,
      'marks': {'coffee': 'known'},
      'quizzes': [],
    });
    SharedPreferences.setMockInitialValues({LearningStore.key: legacy});
    final s = await create();
    await s.learning.save();
    await s.save();
    final restored = await create();
    expect(restored.learning.marks['coffee'], 'known');
    expect(restored.completed, isEmpty);
    expect(restored.learning.prefs.getString(LearningStore.key), legacy);
    expect(restored.learning.prefs.containsKey(LearningStore.currentKey), true);
  });
  test(
    'corrupt path data preserved and does not damage legacy learning',
    () async {
      var s = await create();
      await s.learning.mark('coffee', 'known');
      await s.learning.prefs.setString(PathStore.key, 'broken');
      s = await create();
      expect(s.recoveryRequired, true);
      expect(await s.start(curriculum.first), isNull);
      await s.save();
      expect(s.learning.prefs.getString(PathStore.key), 'broken');
      expect(s.learning.known, 1);
      await s.resetConfirmed();
      expect(s.recoveryRequired, false);
      expect(s.learning.known, 1);
      expect(
        s.learning.prefs.getKeys().any(
          (k) => k.startsWith('${PathStore.key}.backup.'),
        ),
        true,
      );
    },
  );
  test(
    'full field can complete in order including listening sentence and mixed',
    () async {
      final s = await create();
      for (final stage in stagesFor('food')) {
        await finish(s, stage);
      }
      expect(s.completed.length, 5);
      expect(s.learning.quizzes.length, 5);
      final restored = await create();
      expect(restored.completed.length, 5);
    },
  );
  test('reset card records is not undone by stage reconciliation', () async {
    final s = await create();
    await finish(s, curriculum.first);
    await s.learning.resetConfirmed();
    final restored = await create();
    await restored.reconcile();
    expect(restored.completed, contains(curriculum.first.id));
    expect(restored.learning.quizzes, isEmpty);
    expect(restored.learning.progress, isEmpty);
  });
  test(
    'F03 path alone learns all 36 presentations and reload preserves IDs',
    () async {
      final s = await create();
      for (final stage in curriculum) {
        await finish(s, stage);
      }
      expect(s.completed.length, 28);
      expect(
        s.learning.progress.length,
        26,
      ); // No duplicated persisted records.
      expect(allContent.where((w) => s.learning.isLearned(w.id)).length, 36);
      final before = s.learning.prefs.getString(LearningStore.currentKey);
      final restored = await create();
      expect(
        allContent.every((w) => restored.learning.isLearned(w.id)),
        isTrue,
      );
      expect(
        restored.learning.prefs.getString(LearningStore.currentKey),
        before,
      );
      final signProgress = restored.learning.progress['sign:coffee'];
      await restored.learning.mark('coffee', 'review');
      expect(
        restored.learning.progressFor('coffee')!.status,
        LearningStatus.reviewNeeded,
      );
      expect(restored.learning.progress['sign:coffee'], same(signProgress));
      expect(
        restored.learning.progressFor('coffee'),
        isNot(same(signProgress)),
      );
    },
  );
}
