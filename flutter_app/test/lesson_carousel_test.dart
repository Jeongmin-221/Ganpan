import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/data/decks.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/widgets/lesson_carousel.dart';
import 'package:ganpan/widgets/sign_photo.dart';

void main() {
  testWidgets('hero photo fills the card width with cover and keeps its clip', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: LessonCarousel(onStart: (_) {})),
      ),
    );
    await tester.pumpAndSettle();
    final card = find.byKey(const ValueKey('featured-deck-city'));
    final photo = find.descendant(of: card, matching: find.byType(SignPhoto));
    final image = find.descendant(of: photo, matching: find.byType(Image));
    expect(tester.widget<Image>(image).fit, BoxFit.cover);
    expect(tester.getSize(image).width, tester.getSize(card).width);
    expect(
      tester.widget<ClipRRect>(card).borderRadius,
      BorderRadius.circular(22),
    );
    expect(
      tester.getSize(card).width,
      tester.view.physicalSize.width / tester.view.devicePixelRatio - 16,
    );
  });
  testWidgets(
    'slides change photo description indicator and Start target as one card',
    (tester) async {
      SignDeck? started;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: LessonCarousel(onStart: (d) => started = d)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(
        find.byKey(const ValueKey('today-lesson-pages')),
        const Offset(-650, 0),
      );
      await tester.pumpAndSettle();
      final card = find.byKey(const ValueKey('featured-deck-food'));
      expect(card, findsOneWidget);
      expect(
        find.descendant(
          of: card,
          matching: find.text(signDecks[2].description),
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<SignPhoto>(
              find.descendant(of: card, matching: find.byType(SignPhoto)),
            )
            .card
            .image,
        signDecks[2].cards.first.image,
      );
      final indicator = tester.widget<Container>(
        find.byKey(const ValueKey('lesson-indicator-1')),
      );
      expect(
        (indicator.decoration as BoxDecoration).color,
        const Color(0xff17324d),
      );
      await tester.tap(find.byKey(const ValueKey('start-featured-food')));
      expect(started?.id, 'food');
      await tester.drag(
        find.byKey(const ValueKey('today-lesson-pages')),
        const Offset(650, 0),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('featured-deck-city')), findsOneWidget);
    },
  );
  testWidgets(
    'finite pages use distinct existing photos and do not auto advance',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: LessonCarousel(onStart: (_) {})),
        ),
      );
      await tester.pumpAndSettle();
      final images = <String>{};
      for (var i = 0; i < 5; i++) {
        final view = tester.widget<PageView>(find.byType(PageView));
        expect(view.controller!.page!.round(), i);
        final current = find.byType(SignPhoto).hitTestable();
        images.add(tester.widget<SignPhoto>(current).card.image!);
        await tester.drag(find.byType(PageView), const Offset(-650, 0));
        await tester.pumpAndSettle();
      }
      expect(images.length, 5);
      expect(
        tester
            .widget<PageView>(find.byType(PageView))
            .controller!
            .page!
            .round(),
        4,
      );
      await tester.pump(const Duration(seconds: 20));
      expect(
        tester
            .widget<PageView>(find.byType(PageView))
            .controller!
            .page!
            .round(),
        4,
      );
      await tester.drag(find.byType(PageView), const Offset(650, 0));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<PageView>(find.byType(PageView))
            .controller!
            .page!
            .round(),
        3,
      );
    },
  );
  testWidgets('a single deck hides dots; an empty catalog is safe', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LessonCarousel(decks: [signDecks.first], onStart: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('lesson-indicator-0')), findsNothing);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LessonCarousel(decks: const [], onStart: (_) {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(PageView), findsNothing);
  });
  testWidgets(
    'carousel fits small phones and enlarged text with vertical scroll access',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final width in [320.0, 390.0, 428.0]) {
        for (final scale in [1.0, 1.5, 2.0]) {
          tester.view.physicalSize = Size(width, 740);
          tester.view.devicePixelRatio = 1;
          await tester.pumpWidget(
            MaterialApp(
              builder: (c, child) => MediaQuery(
                data: MediaQuery.of(c)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: Scaffold(
                body: SingleChildScrollView(
                  child: LessonCarousel(
                    key: ValueKey('$width-$scale'),
                    onStart: (_) {},
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          await tester.ensureVisible(
            find.byKey(const ValueKey('start-featured-city')),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
    },
  );
  testWidgets(
    'home slide starts its own deck without changing learning rules',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final s = LearningStore(await SharedPreferences.getInstance());
      await s.setSetting('onboarded', true);
      await tester.pumpWidget(GanpanApp(store: s));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('today-lesson-pages')),
        100,
        scrollable: find.byWidgetPredicate(
          (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
        ),
      );
      await tester.drag(
        find.byKey(const ValueKey('today-lesson-pages')),
        const Offset(-650, 0),
      );
      await tester.pumpAndSettle();
      await Scrollable.ensureVisible(
        tester.element(find.byKey(const ValueKey('start-featured-food'))),
        alignment: .3,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('start-featured-food')));
      await tester.pumpAndSettle();
      expect(find.text('1 of 2'), findsOneWidget);
      expect(s.unfinished.single.title, signDecks[2].name);
      expect(
        s.unfinished.single.ids,
        signDecks[2].cards.map((c) => c.id).toList(),
      );
      expect(s.marks, isEmpty);
      final lessonPhoto = tester.widget<SignPhoto>(find.byType(SignPhoto));
      expect(lessonPhoto.fit, BoxFit.contain);
    },
  );
  testWidgets(
    'rapid horizontal flings remain bounded while vertical scroll stays independent',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 100),
                  LessonCarousel(onStart: (_) {}),
                  const SizedBox(height: 800),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final vertical = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
      );
      final before = tester.state<ScrollableState>(vertical).position.pixels;
      final pages = find.byKey(const ValueKey('today-lesson-pages'));
      await tester.fling(pages, const Offset(-250, 0), 1800);
      await tester.pump(const Duration(milliseconds: 30));
      await tester.fling(pages, const Offset(-250, 0), 1800);
      await tester.pumpAndSettle();
      final controller = tester.widget<PageView>(pages).controller!;
      expect(controller.page!, inInclusiveRange(0.0, 4.0));
      expect(tester.state<ScrollableState>(vertical).position.pixels, before);
      final currentPage = controller.page!;
      await tester.drag(pages, const Offset(0, -160));
      await tester.pumpAndSettle();
      expect(controller.page!, currentPage);
      expect(
        tester.state<ScrollableState>(vertical).position.pixels,
        greaterThan(before),
      );
      expect(tester.takeException(), isNull);
    },
  );
}
