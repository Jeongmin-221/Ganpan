import '../content.dart';
import '../learning_store.dart';
import 'curriculum.dart';
import 'path_store.dart';

/// Read-only derived dashboard data; no guessed dates or synthetic progress.
class DashboardFacts {
  final PathStore path;
  LearningStore get learning => path.learning;
  DashboardFacts(this.path);
  LearningField get field =>
      learningFields.firstWhere((f) => f.id == path.fieldId);
  List<LearningStage> get stages => stagesFor(field.id);
  LearningStage get current => path.next(field.id);
  int get completed =>
      stages.where((s) => path.completed.contains(s.id)).length;
  bool get fieldComplete => completed == stages.length;
  double get progress => completed / stages.length;
  List<Word> get vocabulary =>
      uniqueWords(field.cards.where((w) => learning.isLearned(w.id)));
  List<Word> get review => allCards
      .where((w) => learning.isDue(w.id) || learning.marks[w.id] == 'review')
      .toList();
  bool today(String? date) =>
      date != null &&
      LearningStore.dayOf(DateTime.parse(date).toLocal()) ==
          LearningStore.dayOf(learning.clock().toLocal());
  int get todayQuestions =>
      path.attempts.values.fold(
        0,
        (sum, a) => sum + a.answerDates.values.where(today).length,
      ) +
      learning.quizSessions.values.fold(
        0,
        (sum, q) => sum + q.answerDates.where(today).length,
      );
  int get todayStages => path.attempts.values
      .where((a) => a.passed && today(a.finishedAt))
      .map((a) => a.stageId)
      .toSet()
      .length;
  bool get hasUndatedHistory =>
      path.attempts.values.any(
        (a) =>
            a.answers.length > a.answerDates.length ||
            a.finished && a.finishedAt == null,
      ) ||
      learning.quizSessions.values.any(
        (q) =>
            q.answers.whereType<String>().length >
            q.answerDates.whereType<String>().length,
      ) ||
      learning.quizzes.any(
        (q) =>
            !learning.quizSessions.containsKey(q['id']) &&
            !path.attempts.containsKey(q['id']),
      );
  String get greeting {
    final hour = learning.clock().toLocal().hour;
    return hour < 12
        ? 'Good morning!'
        : hour < 18
        ? 'Good afternoon!'
        : 'Good evening!';
  }
}
