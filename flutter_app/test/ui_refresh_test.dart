import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/reference/reference_lesson_grid.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/reading/reading_position.dart';
import 'package:ganpan/reference/reference_catalog.dart';
import 'package:ganpan/reference/reference_lesson.dart';
import 'package:ganpan/reference/reference_tools.dart';
import 'package:ganpan/widgets/sign_photo.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <MethodCall>[];
  setUpAll(() async {
    for (final family in ['Plus Jakarta Sans', 'Noto Sans KR']) {
      final loader = FontLoader(family);
      final file = family == 'Plus Jakarta Sans'
          ? 'PlusJakartaSans'
          : 'NotoSansKR';
      for (final weight in [400, 600, 700, 800]) {
        loader.addFont(rootBundle.load('assets/reference/$file-$weight.ttf'));
      }
      await loader.load();
    }
  });
  setUp(() {
    calls.clear();
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
          call,
        ) async {
          calls.add(call);
          if (call.method == 'getVoices') return [];
          return call.method == 'isLanguageAvailable' ? true : 1;
        });
  });
  Future<void> tap(WidgetTester t, Finder target) async {
    await t.ensureVisible(target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
  }

  Future<LearningStore> start(WidgetTester t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    final store = LearningStore(await SharedPreferences.getInstance());
    await t.pumpWidget(GanpanApp(store: store));
    await t.pumpAndSettle();
    return store;
  }

  testWidgets(
    'carousel controls and swipe resume real learning without marking completion',
    (t) async {
      final store = await start(t);
      final reading = ReadingPositionStore(store.prefs);
      await reading.record(const ReadingPosition('cafe', 2, item: 1));
      reading.dispose();
      // Restart reads the bookmark written through the existing persistence API.
      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      expect(find.text('Continue learning'), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('reference-tab-0')));
      await tap(t, find.byKey(const ValueKey('category-next')));
      expect(find.byKey(const ValueKey('learn-category-cafe')), findsOneWidget);
      await t.drag(
        find.byKey(const ValueKey('learning-carousel')),
        const Offset(-330, 0),
      );
      await t.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('learn-category-transport')),
        findsOneWidget,
      );
      await store.setSetting('reduceMotion', true);
      await t.pumpAndSettle();
      await tap(t, find.byKey(const ValueKey('category-previous')));
      final before = store.prefs.getString(LearningStore.currentKey);
      await tap(t, find.byKey(const ValueKey('learn-category-cafe')));
      // Resume opens the category's card grid, not a card.
      final grid = t.widget<ReferenceLessonGrid>(
        find.byType(ReferenceLessonGrid),
      );
      expect(grid.category.id, 'cafe');
      expect(find.byType(ReferenceLesson), findsNothing);
      expect(store.prefs.getString(LearningStore.currentKey), before);
      expect(store.marks, isEmpty);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'three-column photo grid keeps original photos, audio and SOS return route',
    (t) async {
      await start(t);
      await tap(t, find.byKey(const ValueKey('reference-tab-3')));
      final first = find.byKey(const ValueKey('browse-sign:restaurant'));
      final second = find.byKey(const ValueKey('browse-sign:snack-shop'));
      // A sign without a readable photo yet shows its practice art.
      final third = find.byKey(const ValueKey('browse-sign:self-service'));
      final firstRect = t.getRect(first);
      expect(t.getRect(second).top, firstRect.top);
      expect(t.getRect(third).top, firstRect.top);
      expect(t.getRect(second).left, greaterThan(firstRect.right));
      expect(firstRect.width, greaterThan(48));
      final photo = t.widget<SignPhoto>(
        find.descendant(of: third, matching: find.byType(SignPhoto)),
      );
      expect(
        photo.card.image,
        travelCatalog.sign('restaurant', 'sign:self-service')!.image,
      );
      expect(photo.focusRegion, true);
      await tap(t, third);
      final detail = t.widget<ReferenceSignDetail>(
        find.byType(ReferenceSignDetail),
      );
      final original = t.widget<SignPhoto>(find.byType(SignPhoto).last);
      expect(original.card.id, 'sign:self-service');
      expect(original.focusRegion, false);
      final audio = find.byKey(const ValueKey('sign-detail-audio'));
      await t.scrollUntilVisible(
        audio,
        160,
        scrollable: find.byType(Scrollable).last,
      );
      await tap(t, audio);
      expect(
        calls.where((call) => call.method == 'speak').last.arguments,
        '셀프',
      );
      expect(
        calls.where((call) => call.method == 'setLanguage').last.arguments,
        'ko-KR',
      );
      await tap(t, find.byKey(const ValueKey('reference-sos')));
      expect(find.byType(ReferenceEmergency), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(
        identical(
          detail,
          t.widget<ReferenceSignDetail>(find.byType(ReferenceSignDetail)),
        ),
        true,
      );
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'small phone enlarged text and landscape keep tabs and SOS usable',
    (t) async {
      final store = await start(t);
      final before = {
        for (final key in store.prefs.getKeys()) key: store.prefs.get(key),
      };
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      t.view.padding = const FakeViewPadding(top: 24, bottom: 20);
      addTearDown(t.view.resetPadding);
      for (final sample in [
        (const Size(320, 844), 2.0),
        (const Size(844, 390), 1.0),
      ]) {
        t.view.physicalSize = sample.$1;
        t.platformDispatcher.textScaleFactorTestValue = sample.$2;
        await t.pumpAndSettle();
        Rect? sosRect;
        for (final i in [0, 1, 2, 3, 4]) {
          await tap(t, find.byKey(ValueKey('reference-tab-$i')));
          final sos = find.byKey(const ValueKey('reference-sos'));
          final rect = t.getRect(sos);
          expect(rect.width, greaterThanOrEqualTo(48));
          expect(rect.height, greaterThanOrEqualTo(48));
          expect(rect.top, greaterThanOrEqualTo(24));
          if (sosRect != null) expect(rect, sosRect);
          sosRect = rect;
          expect(t.takeException(), isNull, reason: 'tab $i / $sample');
        }
      }
      expect({
        for (final key in store.prefs.getKeys()) key: store.prefs.get(key),
      }, before);
    },
  );
}
