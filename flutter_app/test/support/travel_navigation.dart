import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
  final action = find.widgetWithText(ListTile, 'Learning dashboard');
  await tester.ensureVisible(action);
  await tester.pumpAndSettle();
  await tester.tap(action);
  await tester.pumpAndSettle();
}
