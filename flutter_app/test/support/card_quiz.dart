import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/reference/reference_card_quiz.dart';

/// Answers the visible card check question correctly (choose + Check), so
/// tests that study a card through the lesson can reach its last step.
/// Does nothing when no unanswered question is shown.
Future<void> answerCardQuiz(WidgetTester t) async {
  final view = find.byType(CardQuizView);
  final check = find.byKey(const ValueKey('quiz-check'));
  if (view.evaluate().isEmpty || check.evaluate().isEmpty) return;
  final answer = t.widget<CardQuizView>(view).quiz.answerId;
  for (final target in [find.byKey(ValueKey('quiz-choice-$answer')), check]) {
    await t.ensureVisible(target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
  }
}
