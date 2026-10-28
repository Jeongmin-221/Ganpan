import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/screens/category_explorers.dart';

Future<void> openLegacyCollection(WidgetTester tester) async {
  await tester.tap(find.byType(NavigationDestination).at(1));
  await tester.pumpAndSettle();
  final action = find.byKey(const ValueKey('open-learning-collection'));
  await tester.ensureVisible(action);
  await tester.pumpAndSettle();
  await tester.tap(action);
  await tester.pumpAndSettle();
}

Future<void> openLearningDashboard(WidgetTester tester) async {
  await tester.tap(find.byType(NavigationDestination).at(4));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('settings-advanced')));
  await tester.pumpAndSettle();
  final action = find.widgetWithText(ListTile, 'Learning dashboard');
  await tester.ensureVisible(action);
  await tester.pumpAndSettle();
  await tester.tap(action);
  await tester.pumpAndSettle();
}

Future<void> chooseLearningCategory(WidgetTester tester, String id) async {
  final carousel = find.byType(LearningCarousel);
  final data = tester.widget<LearningCarousel>(carousel).catalog;
  final index = data.categories.indexWhere((category) => category.id == id);
  final page = tester.widget<PageView>(
    find.descendant(of: carousel, matching: find.byType(PageView)),
  );
  page.controller!.jumpToPage(index);
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(ValueKey('learn-category-$id')));
  await tester.tap(find.byKey(ValueKey('learn-category-$id')));
  await tester.pumpAndSettle();
}
