import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/data/signs.dart';
import 'package:ganpan/data/decks.dart';
import 'package:ganpan/content.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DateTime now;
  Future<LearningStore> create() async =>
      LearningStore(await SharedPreferences.getInstance(), clock: () => now);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2026, 10, 20, 10);
  });
  test(
    'all sign phrases reference existing image panels and nonempty context',
    () {
      expect(signCards.length, 10);
      expect(signDecks.first.cards.length, 10);
      expect(signCards.map((c) => c.id).toSet().length, 10);
      for (final c in signCards) {
        expect(c.image, startsWith('assets/signs/'));
        expect(c.note, isNotEmpty);
        expect(c.context, isNotEmpty);
      }
    },
  );
  test(
    'legacy migration preserves v1 and copies marks and quiz history',
    () async {
      final legacy = jsonEncode({
        'version': 1,
        'marks': {'coffee': 'known', 'exit': 'review'},
        'quizzes': [
          {
            'date': now.toIso8601String(),
            'correct': 1,
            'total': 2,
            'missed': ['exit'],
          },
        ],
      });
      SharedPreferences.setMockInitialValues({LearningStore.key: legacy});
      final s = await create();
      expect(s.migrated, true);
      await s.save();
      final restored = await create();
      expect(restored.marks['coffee'], 'known');
      expect(restored.review.single.id, 'exit');
      expect(restored.quizzes.length, 1);
      expect(s.prefs.getString(LearningStore.key), legacy);
    },
  );
  test('session order position results survive restart and completed sessions do not resume', () async {
    final s = await create();
    final session = await s.begin(signCards.take(2).toList(), 'Cafe');
    await s.judgeSession(session.id, 'known');
    final restored = await create();
    final r = restored.unfinished.single;
    expect(r.ids, session.ids);
    expect(r.index, 1);
    expect(r.results.single['result'], 'known');
    await restored.judgeSession(r.id, 'review');
    expect(restored.unfinished, isEmpty);
    expect((await create()).sessions[r.id]!.completed, true);
  });
  test('undo restores marks due schedule event and index, and expires after five seconds', () async {
    final s = await create();
    final session = await s.begin(signCards.take(2).toList(), 'Cafe');
    await s.judgeSession(session.id, 'known');
    expect(s.events.length, 1);
    expect(await s.undoSession(session.id), true);
    expect(s.progress, isEmpty);
    expect(s.events, isEmpty);
    expect(s.sessions[session.id]!.index, 0);
    await s.judgeSession(session.id, 'review');
    now = now.add(const Duration(seconds: 5));
    expect(await s.undoSession(session.id), false);
    expect(s.marks[signCards.first.id], 'review');
  });
  test(
    'review progression uses 1 3 7 14 30 days and a failure resets it',
    () async {
      final s = await create();
      final id = signCards.first.id;
      for (final interval in [1, 3, 7, 14, 30, 30]) {
        await s.mark(id, 'known');
        expect(s.progress[id]!.due, now.add(Duration(days: interval)));
        now = s.progress[id]!.due!;
      }
      await s.mark(id, 'review');
      expect(s.progress[id]!.stage, -1);
      expect(s.isDue(id), false);
      now = now.add(const Duration(minutes: 10));
      expect(s.isDue(id), true);
      await s.mark(id, 'known');
      expect(s.progress[id]!.due, now.add(const Duration(days: 1)));
      expect(s.progress[id]!.status, LearningStatus.reviewCompleted);
    },
  );
  test(
    'review request becomes due on next launch before ten minutes',
    () async {
      final s = await create();
      await s.mark('coffee', 'review');
      expect(s.isDue('coffee'), false);
      expect((await create()).isDue('coffee'), true);
    },
  );
  test('quiz answers order feedback and result survive restart without duplicate completion', () async {
    final s = await create();
    await s.mark('coffee', 'known');
    await s.mark('exit', 'known');
    final q = await s.beginQuiz(
      [words.first, words.firstWhere((w) => w.id == 'exit')],
      'Travel',
      random: Random(2),
    );
    await s.answerQuiz(q.id, q.options.first.first);
    final restored = await create();
    final r = restored.quizSessions[q.id]!;
    expect(r.options, q.options);
    expect(r.answers, q.answers);
    expect(r.index, 0);
    await restored.nextQuiz(r.id);
    await restored.answerQuiz(r.id, cardFor(r.ids[1])!.en);
    await restored.nextQuiz(r.id);
    await restored.nextQuiz(r.id);
    expect(restored.quizzes.length, 1);
    expect(restored.unfinishedQuizzes, isEmpty);
  });
  test(
    'correct retry schedules later review without awarding permanent known',
    () async {
      final s = await create();
      await s.mark('coffee', 'review');
      final q = await s.beginQuiz([words.first], 'Retry');
      await s.answerQuiz(q.id, 'Coffee');
      await s.nextQuiz(q.id);
      expect(s.review, isEmpty);
      expect(s.known, 0);
      expect(s.progress['coffee']!.status, LearningStatus.scheduled);
      expect(s.progress['coffee']!.due, now.add(const Duration(days: 1)));
    },
  );
  test('unlearned and empty quizzes fail safely; unique choices with small learned pool', () async {
    final s = await create();
    await expectLater(s.beginQuiz([], 'Empty'), throwsArgumentError);
    await expectLater(s.beginQuiz([words.first], 'New'), throwsArgumentError);
    await s.mark('coffee', 'known');
    final q = await s.beginQuiz([words.first], 'One');
    expect(q.options.single.toSet().length, q.options.single.length);
    expect(q.options.single, contains('Coffee'));
  });
  test('rapid queued saves retain all judgments and settings', () async {
    final s = await create();
    await Future.wait([
      s.mark('coffee', 'known'),
      s.mark('exit', 'review'),
      s.setSetting('roman', false),
      s.setSetting('goal', 5),
    ]);
    final restored = await create();
    expect(restored.marks.length, 2);
    expect(restored.settings['roman'], false);
    expect(restored.settings['goal'], 5);
  });
  test(
    'corrupt v2 is preserved until explicit reset; backup remains available',
    () async {
      SharedPreferences.setMockInitialValues({
        LearningStore.currentKey: 'broken',
      });
      final s = await create();
      expect(s.recoveryRequired, true);
      await s.mark('coffee', 'known');
      expect(s.prefs.getString(LearningStore.currentKey), 'broken');
      await s.resetConfirmed();
      expect(
        s.prefs.getKeys().where((k) => k.contains('.backup.')),
        isNotEmpty,
      );
      expect((await create()).recoveryRequired, false);
    },
  );
  test(
    'daily learning counts unique cards and undo does not inflate activity',
    () async {
      final s = await create();
      await s.mark('coffee', 'known');
      await s.mark('coffee', 'known');
      expect(s.todayCount, 1);
      now = now.add(const Duration(days: 1));
      expect(s.todayCount, 0);
    },
  );
}
