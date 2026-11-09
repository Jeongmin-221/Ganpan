import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/reference/reference_lesson_grid.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/reference/reference_catalog.dart';
import 'package:ganpan/theme/category_theme.dart';
import 'package:ganpan/widgets/category_scenery.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/travel_navigation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({
      CategoryThemeController.key: 'cafe',
    });
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (call) async => call.method == 'getVoices' ? [] : 1,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugin.csdcorp.com/speech_to_text'),
      (_) async => false,
    );
  });

  testWidgets(
    'revisiting cafe before outgoing worlds finish never duplicates sibling keys',
    (t) async {
      final theme = CategoryThemeController(
        await SharedPreferences.getInstance(),
      );
      await t.pumpWidget(
        MaterialApp(
          home: CategoryThemeScope(
            controller: theme,
            child: const CategoryCanvas(child: SizedBox()),
          ),
        ),
      );
      await t.pumpAndSettle();
      for (final id in ['restaurant', 'cafe', 'restaurant', 'transport']) {
        final saved = theme.select(id);
        await t.pump();
        await t.pump(const Duration(milliseconds: 20));
        expect(t.takeException(), isNull, reason: 'rapid transition to $id');
        await saved;
      }
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('world-transport')), findsOneWidget);
      expect(find.byKey(const ValueKey('world-cafe')), findsNothing);
      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
      await theme.pendingWrites;
      theme.dispose();
    },
  );

  testWidgets(
    'all eight categories, endpoint wrapping and same-category selection retain their identity',
    (t) async {
      SharedPreferences.setMockInitialValues({});
      final store = LearningStore(await SharedPreferences.getInstance());
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      final before = {
        for (final key in store.prefs.getKeys()) key: store.prefs.get(key),
      };
      await tapVisible(t, mainTab(0));
      final theme = CategoryThemeScope.read(
        t.element(find.byType(ReferenceLearn)),
      )!;
      for (var i = 0; i < 8; i++) {
        final id = travelCategories[i].id;
        expect(find.byKey(ValueKey('learn-category-$id')), findsOneWidget);
        expect(find.byKey(ValueKey('world-$id')), findsOneWidget);
        expect(theme.visual.id, id);
        await tapVisible(t, find.byKey(const ValueKey('category-next')));
        expect(t.takeException(), isNull, reason: id);
      }
      expect(theme.visual.id, 'restaurant');
      await tapVisible(t, find.byKey(const ValueKey('category-previous')));
      expect(theme.visual.id, 'everyday');
      final world = t.renderObject(
        find.byKey(const ValueKey('world-everyday')),
      );
      await theme.select('everyday');
      await t.pumpAndSettle();
      expect(
        identical(
          world,
          t.renderObject(find.byKey(const ValueKey('world-everyday'))),
        ),
        isTrue,
      );
      await theme.pendingWrites;
      expect({
        for (final key in store.prefs.getKeys())
          if (key != CategoryThemeController.key) key: store.prefs.get(key),
      }, before);
      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
      store.dispose();
    },
  );

  testWidgets(
    'rapid page reversals, tab reentry and lesson back restore the actual selected category',
    (t) async {
      final store = LearningStore(await SharedPreferences.getInstance());
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      await tapVisible(t, mainTab(0));
      final page = find.byKey(const ValueKey('learning-carousel'));
      for (var i = 0; i < 10; i++) {
        await t.fling(page, Offset(i.isEven ? -250 : 250, 0), 5000);
        await t.pump(const Duration(milliseconds: 16));
        expect(t.takeException(), isNull);
      }
      await t.pumpAndSettle();
      final state = t.state<ReferenceLearnState>(find.byType(ReferenceLearn));
      final id = travelCategories[state.index].id;
      final theme = CategoryThemeScope.read(
        t.element(find.byType(ReferenceLearn)),
      )!;
      expect(theme.visual.id, id);
      await tapVisible(t, mainTab(2));
      await tapVisible(t, mainTab(0));
      expect(identical(state, t.state(find.byType(ReferenceLearn))), isTrue);
      await tapVisible(t, find.byKey(ValueKey('learn-category-$id')));
      // Start opens the category's card grid.
      expect(
        t
            .widget<ReferenceLessonGrid>(find.byType(ReferenceLessonGrid))
            .category
            .id,
        id,
      );
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byKey(ValueKey('learn-category-$id')), findsOneWidget);
      expect(find.byKey(ValueKey('world-$id')), findsOneWidget);
      expect(t.takeException(), isNull);
      await theme.pendingWrites;
      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
      store.dispose();
    },
  );

  testWidgets(
    'disposal during multiple overlapping fades releases every transition',
    (t) async {
      final theme = CategoryThemeController(
        await SharedPreferences.getInstance(),
      );
      await t.pumpWidget(
        MaterialApp(
          home: CategoryThemeScope(
            controller: theme,
            child: const CategoryCanvas(child: SizedBox()),
          ),
        ),
      );
      await t.pumpAndSettle();
      for (final id in ['restaurant', 'cafe', 'transport', 'cafe']) {
        final write = theme.select(id);
        await t.pump();
        await t.pump(const Duration(milliseconds: 20));
        await write;
      }
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
      expect(t.takeException(), isNull);
      await theme.pendingWrites;
      theme.dispose();
    },
  );
}
