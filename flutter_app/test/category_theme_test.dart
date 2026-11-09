import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/reference/reference_lesson_grid.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/reading/reading_position.dart';
import 'package:ganpan/reference/reference_catalog.dart';
import 'package:ganpan/reference/reference_lesson.dart';
import 'package:ganpan/reference/reference_tools.dart';
import 'package:ganpan/reference/reference_widgets.dart';
import 'package:ganpan/theme/category_theme.dart';
import 'package:ganpan/widgets/sign_photo.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

class _SlowPreferences extends InMemorySharedPreferencesStore {
  _SlowPreferences() : super.withData({'flutter.keep': 'original'});
  int active = 0, maxActive = 0;
  bool failNext = false;
  final values = <Object>[];
  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    active++;
    if (active > maxActive) maxActive = active;
    values.add(value);
    await Future<void>.delayed(const Duration(milliseconds: 2));
    active--;
    if (failNext) {
      failNext = false;
      return false;
    }
    return super.setValue(valueType, key, value);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (call) async => call.method == 'getVoices' ? [] : 1,
        );
  });

  test(
    'missing and invalid theme IDs safely preserve all existing records',
    () async {
      for (final invalid in [null, 'removed-category', 12]) {
        SharedPreferences.setMockInitialValues({
          CategoryThemeController.key: ?invalid,
          LearningStore.currentKey: 'learning-original',
          ReadingPositionStore.key: 'reading-original',
          'ganpan.travel.v1': 'travel-original',
        });
        final prefs = await SharedPreferences.getInstance();
        final before = {for (final key in prefs.getKeys()) key: prefs.get(key)};
        final theme = CategoryThemeController(prefs);
        expect(theme.visual.id, 'restaurant');
        expect(await theme.select('unknown'), false);
        expect({
          for (final key in prefs.getKeys()) key: prefs.get(key),
        }, before);
        theme.dispose();
      }
    },
  );

  test(
    'rapid selections serialize writes, restore the last ID and allow retry',
    () async {
      final platform = _SlowPreferences();
      SharedPreferencesStorePlatform.instance = platform;
      final prefs = await SharedPreferences.getInstance();
      final theme = CategoryThemeController(prefs);
      final selections = [
        theme.select('cafe'),
        theme.select('shopping'),
        theme.select('transport'),
      ];
      expect(theme.visual.id, 'transport');
      expect(await Future.wait(selections), everyElement(true));
      expect(platform.values, ['cafe', 'shopping', 'transport']);
      expect(platform.maxActive, 1);
      await prefs.reload();
      final restored = CategoryThemeController(prefs);
      expect(restored.visual.id, 'transport');
      expect(prefs.getString('keep'), 'original');
      platform.failNext = true;
      expect(await theme.select('stay'), false);
      expect(theme.saveFailed, true);
      final retry = theme.select('stay');
      expect(theme.saveFailed, false);
      expect(await retry, true);
      expect(theme.saveFailed, false);
      await prefs.reload();
      expect(prefs.getString(CategoryThemeController.key), 'stay');
      theme.dispose();
      restored.dispose();
    },
  );

  Future<LearningStore> root(WidgetTester t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final store = LearningStore(await SharedPreferences.getInstance());
    await t.pumpWidget(GanpanApp(store: store));
    await t.pumpAndSettle();
    return store;
  }

  Future<void> tap(WidgetTester t, Finder target) async {
    await t.ensureVisible(target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
  }

  Future<void> tab(WidgetTester t, int i) =>
      tap(t, find.byKey(ValueKey('reference-tab-$i')));
  Future<void> back(WidgetTester t) async {
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
  }

  testWidgets(
    'five tabs share scenery while search, filter and scroll survive restart',
    (t) async {
      final store = await root(t);
      t.view.padding = const FakeViewPadding(top: 24, bottom: 20);
      addTearDown(t.view.resetPadding);
      await t.pumpAndSettle();
      final worldBounds = t.getRect(
        find.byKey(const ValueKey('world-restaurant')),
      );
      expect(worldBounds, const Rect.fromLTWH(0, 0, 390, 844));
      final before = {
        for (final key in store.prefs.getKeys()) key: store.prefs.get(key),
      };
      await tab(t, 1);
      final words = t.state(find.byType(ReferenceWords));
      await t.enterText(
        find.byKey(const ValueKey('category-search')),
        'subway',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();
      await tab(t, 3);
      final signs = t.state(find.byType(ReferenceSigns));
      final scroll = find
          .descendant(
            of: find.byType(ReferenceSigns),
            matching: find.byType(Scrollable),
          )
          .last;
      await t.drag(scroll, const Offset(0, -140));
      await t.pumpAndSettle();
      final position = t.state<ScrollableState>(scroll).position;
      final offset = position.pixels;
      expect(offset, greaterThan(0));
      expect(
        t.getRect(find.byKey(const ValueKey('world-restaurant'))),
        worldBounds,
      );
      await tab(t, 0);
      final learnState = t.state<ReferenceLearnState>(
        find.byType(ReferenceLearn),
      );
      await tap(t, find.byKey(const ValueKey('category-next')));
      await tap(t, find.byKey(const ValueKey('category-next')));
      expect(learnState.index, 2);
      final controller = CategoryThemeScope.read(
        t.element(find.byType(ReferenceLearn)),
      )!;
      await controller.pendingWrites;
      expect(controller.visual.id, 'transport');
      final world = t.renderObject(
        find.byKey(const ValueKey('world-transport')),
      );
      for (final (i, name) in [
        (1, 'words'),
        (2, 'home'),
        (3, 'signs'),
        (4, 'settings'),
      ]) {
        await tab(t, i);
        expect(
          find.byKey(const ValueKey('world-transport')),
          findsOneWidget,
          reason: name,
        );
        expect(
          identical(
            world,
            t.renderObject(find.byKey(const ValueKey('world-transport'))),
          ),
          true,
        );
        expect(
          t.getRect(find.byKey(const ValueKey('reference-sos'))).height,
          greaterThanOrEqualTo(48),
        );
        if (i == 1) {
          expect(identical(words, t.state(find.byType(ReferenceWords))), true);
          expect(
            t.widget<EditableText>(find.byType(EditableText)).controller.text,
            'subway',
          );
          expect(find.text('지하철'), findsOneWidget);
        }
        if (i == 3) {
          expect(identical(signs, t.state(find.byType(ReferenceSigns))), true);
          expect(position.pixels, offset);
          expect(
            t
                .widget<RButton>(find.byKey(const ValueKey('sign-filter-all')))
                .selected,
            true,
          );
          expect(
            find.byKey(const ValueKey('browse-sign:coffee')),
            findsOneWidget,
          );
        }
      }
      await tab(t, 0);
      expect(identical(learnState, t.state(find.byType(ReferenceLearn))), true);
      expect(
        find.byKey(const ValueKey('learn-category-transport')),
        findsOneWidget,
      );
      expect({
        for (final key in store.prefs.getKeys())
          if (key != CategoryThemeController.key) key: store.prefs.get(key),
      }, before);
      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('world-transport')), findsOneWidget);
      await tab(t, 0);
      expect(
        find.byKey(const ValueKey('learn-category-transport')),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'learning, word and original sign details share scenery and retain SOS',
    (t) async {
      SharedPreferences.setMockInitialValues({
        CategoryThemeController.key: 'transport',
      });
      final prefs = await SharedPreferences.getInstance();
      final reading = ReadingPositionStore(prefs);
      await reading.record(const ReadingPosition('cafe', 0));
      reading.dispose();
      await root(t);
      expect(find.byKey(const ValueKey('world-transport')), findsOneWidget);
      expect(find.text('Cafe'), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('home-continue')));
      final lesson = t.state(find.byType(ReferenceLesson));
      expect(
        t.widget<ReferenceLesson>(find.byType(ReferenceLesson)).category.id,
        'cafe',
      );
      expect(find.byKey(const ValueKey('world-cafe')), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('reference-sos')));
      expect(find.byType(ReferenceEmergency), findsOneWidget);
      await back(t);
      expect(identical(lesson, t.state(find.byType(ReferenceLesson))), true);
      await back(t);
      // Back from the card returns to the category's card grid first.
      expect(find.byType(ReferenceLessonGrid), findsOneWidget);
      expect(find.byKey(const ValueKey('world-cafe')), findsOneWidget);
      await back(t);
      await tab(t, 1);
      await t.enterText(
        find.byKey(const ValueKey('category-search')),
        'coffee',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await t.pumpAndSettle();
      await tap(t, find.byKey(const ValueKey('browse-coffee')));
      expect(find.byKey(const ValueKey('world-cafe')), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('reference-sos')).last);
      await back(t);
      expect(find.byKey(const ValueKey('world-cafe')), findsOneWidget);
      await back(t);
      await tab(t, 3);
      await tap(t, find.byKey(const ValueKey('browse-sign:takeaway')));
      expect(find.byKey(const ValueKey('world-cafe')), findsOneWidget);
      final original = t.widget<SignPhoto>(find.byType(SignPhoto).last);
      expect(original.card.id, 'sign:takeaway');
      expect(original.focusRegion, false);
      // Older practice routes share the existing app bar rather than RPage.
      final detailContext = t.element(find.byType(ReferenceSignDetail));
      Navigator.of(detailContext).push(
        MaterialPageRoute<void>(
          builder: (context) => Scaffold(
            appBar: GanpanAppBar(
              context: context,
              title: const Text('Practice fixture'),
            ),
            body: const SizedBox(),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.byType(GanpanAppBar), findsOneWidget);
      expect(find.byKey(const ValueKey('world-cafe')), findsOneWidget);
      expect(find.byKey(const ValueKey('app-sos')), findsOneWidget);
      expect(prefs.getString(CategoryThemeController.key), 'cafe');
      expect(t.takeException(), isNull);
    },
  );
}
