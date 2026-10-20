import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/path/path_store.dart';
import 'package:ganpan/path/dashboard_facts.dart';
import 'package:ganpan/path/curriculum.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DateTime now;
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    now = DateTime(2026, 10, 20, 9);
  });
  Future<PathStore> create() async => PathStore(
    LearningStore(await SharedPreferences.getInstance(), clock: () => now),
  );
  Future<void> pass(PathStore s) async {
    final a = (await s.start(curriculum.first, retry: true))!;
    for (final q in a.stage.questions) {
      await s.submit(a, q.answer);
      await s.advance(a);
    }
  }

  test(
    'current field progress and vocabulary use actual learning records',
    () async {
      final s = await create();
      expect(DashboardFacts(s).completed, 0);
      expect(DashboardFacts(s).vocabulary, isEmpty);
      await s.learning.mark('coffee', 'known');
      await s.learning.mark('exit', 'known');
      expect(DashboardFacts(s).vocabulary.single.id, 'coffee');
      await pass(s);
      expect(DashboardFacts(s).progress, .2);
      expect(DashboardFacts(s).current.id, 'food:word');
      await s.selectField('transport');
      expect(DashboardFacts(s).completed, 0);
      expect(DashboardFacts(s).vocabulary.single.id, 'exit');
    },
  );
  test(
    'answer times recorded once and local midnight separates today',
    () async {
      final s = await create();
      final a = (await s.start(curriculum.first))!;
      final q = a.stage.questions.first;
      await s.submit(a, q.answer);
      now = DateTime(2026, 10, 21, 0, 1);
      await s.submit(a, q.answer);
      expect(a.answerDates[q.id], DateTime(2026, 10, 20, 9).toIso8601String());
      expect(DashboardFacts(s).todayQuestions, 0);
      await s.advance(a);
      await s.submit(a, a.stage.questions[1].answer);
      expect(DashboardFacts(s).todayQuestions, 1);
      expect(DashboardFacts(await create()).todayQuestions, 1);
    },
  );
  test('stage result history never double counts dated answers', () async {
    final s = await create();
    await pass(s);
    expect(DashboardFacts(s).todayQuestions, 4);
    expect(DashboardFacts(s).todayStages, 1);
    expect(DashboardFacts(await create()).todayQuestions, 4);
  });
  test(
    'old path answers preserved without guessed answer or completion dates',
    () async {
      var s = await create();
      await pass(s);
      final j = jsonDecode(
        s.learning.prefs.getString(PathStore.key)!,
      ) as Map<String, dynamic>;
      for (final a in j['attempts'] as List) {
        (a as Map).remove('answerDates');
        a.remove('finishedAt');
      }
      await s.learning.prefs.setString(PathStore.key, jsonEncode(j));
      s = await create();
      expect(s.recoveryRequired, false);
      expect(s.completed.length, 1);
      expect(DashboardFacts(s).todayQuestions, 0);
      expect(DashboardFacts(s).hasUndatedHistory, true);
    },
  );
  test(
    'completed field offers practice and other fields remain independent',
    () async {
      final s = await create();
      for (final stage in stagesFor('daily')) {
        final a = (await s.start(stage))!;
        for (final q in stage.questions) {
          await s.submit(a, q.answer);
          await s.advance(a);
        }
      }
      expect(DashboardFacts(s).fieldComplete, true);
      expect(DashboardFacts(s).todayStages, 4);
      await s.selectField('food');
      expect(DashboardFacts(s).fieldComplete, false);
    },
  );
  test(
    'regular quiz answer dates restore and old undated sessions stay valid',
    () async {
      final s = await create();
      await s.learning.mark('coffee', 'known');
      final q = await s.learning.beginQuiz([
        allCards.firstWhere((w) => w.id == 'coffee'),
      ], 'Quiz');
      await s.learning.answerQuiz(q.id, 'Coffee');
      await s.learning.answerQuiz(q.id, 'Coffee');
      expect(DashboardFacts(s).todayQuestions, 1);
      final restored = await create();
      expect(
        restored.learning.quizSessions[q.id]!.answerDates.single,
        now.toIso8601String(),
      );
      final j = jsonDecode(
        s.learning.prefs.getString(LearningStore.currentKey)!,
      ) as Map<String, dynamic>;
      for (final q in j['quizSessions'] as List) {
        (q as Map).remove('answerDates');
      }
      await s.learning.prefs.setString(LearningStore.currentKey, jsonEncode(j));
      final legacy = await create();
      expect(legacy.learning.recoveryRequired, false);
      expect(DashboardFacts(legacy).todayQuestions, 0);
      expect(DashboardFacts(legacy).hasUndatedHistory, true);
    },
  );
}
