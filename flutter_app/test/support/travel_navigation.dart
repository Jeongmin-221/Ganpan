import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/reference/reference_lesson_grid.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/reference/reference_catalog.dart';

Finder mainTab(int index) => find.byKey(ValueKey('reference-tab-$index'));
Finder namedMainTab(String label) => mainTab(switch (label) {
  'Learn' => 0,
  'Words' || 'Vocabulary' || 'Collection' => 1,
  'Home' || 'ホーム' => 2,
  'Signs' || 'Interpreter' => 3,
  'Settings' || 'My' => 4,
  _ => throw ArgumentError.value(label),
});
int selectedMainTab(WidgetTester tester) =>
    List.generate(5, (i) => i).firstWhere(
      (i) =>
          tester
              .getSemantics(mainTab(i))
              .flagsCollection
              .isSelected
              .toBoolOrNull() ==
          true,
    );
List<String> mainTabLabels(WidgetTester tester) => [
  for (var i = 0; i < 5; i++) tester.getSemantics(mainTab(i)).label,
];
Future<void> tapVisible(WidgetTester tester, Finder target) async {
  await revealCurrent(tester, target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

Future<void> revealCurrent(WidgetTester tester, Finder target) async {
  if (target.evaluate().isEmpty) {
    final horizontal = target.toString().contains('sign-filter-');
    final lists = find.byWidgetPredicate(
      (widget) =>
          widget is ListView &&
          widget.scrollDirection ==
              (horizontal ? Axis.horizontal : Axis.vertical),
    );
    final list = lists.evaluate().lastOrNull;
    if (list != null) {
      final scrollable = find
          .descendant(
            of: find.byWidget(list.widget),
            matching: find.byType(Scrollable),
          )
          .first;
      tester.state<ScrollableState>(scrollable).position.jumpTo(0);
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        target,
        400,
        scrollable: find
            .descendant(
              of: find.byWidget(list.widget),
              matching: find.byType(Scrollable),
            )
            .first,
        maxScrolls: 30,
      );
    }
  }
  await Scrollable.ensureVisible(tester.element(target), alignment: .5);
  await tester.pumpAndSettle();
}

Future<void> openMorePractice(WidgetTester tester) async {
  await tapVisible(tester, mainTab(4));
  await tapVisible(tester, find.byKey(const ValueKey('settings-practice')));
}

Future<void> openPracticeEntry(WidgetTester tester, String title) async {
  await openMorePractice(tester);
  await tapVisible(tester, find.widgetWithText(ListTile, title));
}

Future<void> openLegacyCollection(WidgetTester tester) async {
  await openPracticeEntry(tester, 'Photo cards');
}

Future<void> openLearningDashboard(WidgetTester tester) =>
    openPracticeEntry(tester, 'Learning history');
Future<void> openStagePractice(WidgetTester tester) =>
    openPracticeEntry(tester, 'Stage practice');

Future<void> chooseLearningCategory(WidgetTester tester, String id) async {
  final carousel = find.byKey(const ValueKey('learning-carousel'));
  const categories = travelCategories;
  expect(find.byType(ReferenceLearn), findsWidgets);
  final index = categories.indexWhere((category) => category.id == id);
  expect(index, greaterThanOrEqualTo(0));
  tester.widget<PageView>(carousel).controller!.jumpToPage(index);
  await tester.pumpAndSettle();
  await tapVisible(tester, find.byKey(ValueKey('learn-category-$id')));
  // Start shows the category's card grid; open the card to study.
  await openGridCard(tester);
}

/// Opens a card from the category card grid: [index], or else the
/// bookmarked card, or else the first card.
Future<void> openGridCard(WidgetTester tester, [int? index]) async {
  final grid = tester.widget<ReferenceLessonGrid>(
    find.byType(ReferenceLessonGrid),
  );
  final study = grid.reading.integrated;
  final id = grid.category.id;
  final cards = study.cards(id);
  final i =
      index ??
      cards
          .indexWhere((c) => c.id == study.state(id).position)
          .clamp(0, cards.length - 1);
  final card = find.byKey(ValueKey('grid-card-$i'));
  // Built cards can sit under the footer; scroll until one can be tapped.
  await tester.scrollUntilVisible(
    card.hitTestable(),
    120,
    scrollable: find.descendant(
      of: find.byKey(const ValueKey('lesson-card-grid')),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.tap(card);
  await tester.pumpAndSettle();
}

Future<void> returnToMain(WidgetTester tester) async {
  for (var i = 0; i < 6 && mainTab(2).evaluate().isEmpty; i++) {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }
  expect(mainTab(2), findsOneWidget);
}
