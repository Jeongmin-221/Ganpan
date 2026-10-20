import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/path/curriculum.dart';
import 'package:ganpan/path/path_store.dart';
import 'package:ganpan/path/learning_path.dart';
import 'package:ganpan/path/village_art.dart';
import 'package:ganpan/voice_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Future<PathStore> create() async =>
      PathStore(LearningStore(await SharedPreferences.getInstance()));
  testWidgets(
    'locked stages retain type icon and explain prerequisites without starting',
    (t) async {
      final s = await create();
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LearningPath(store: s, voice: VoiceService()),
          ),
        ),
      );
      await t.pumpAndSettle();
      final button = find.byKey(const ValueKey('stage-food:word'));
      await t.ensureVisible(button);
      await t.tap(button);
      await t.pumpAndSettle();
      expect(
        find.text(
          'Complete “Read the signs” with at least 80% to unlock this stage.',
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: button,
          matching: find.byIcon(Icons.translate_rounded),
        ),
        findsOneWidget,
      );
      expect(s.attempts, isEmpty);
      expect(s.completed, isEmpty);
      expect(s.status(stagesFor('food')[1]), StageStatus.locked);
    },
  );
  testWidgets(
    'each field shows its own village artwork and two visual chapters',
    (t) async {
      final s = await create();
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LearningPath(store: s, voice: VoiceService()),
          ),
        ),
      );
      for (final f in learningFields) {
        await s.selectField(f.id);
        await t.pumpAndSettle();
        expect(find.byType(VillageScene), findsWidgets);
        for (final scene in t.widgetList<VillageScene>(
          find.byType(VillageScene),
        )) {
          expect(scene.fieldId, f.id);
        }
        expect(find.text('CHAPTER 01 · DISCOVER'), findsOneWidget);
        expect(find.text('Listen & put it together'), findsOneWidget);
        expect(find.text(VillageTheme.forField(f.id).chapter), findsOneWidget);
        expect(t.takeException(), isNull);
      }
    },
  );
  testWidgets('six themes fit 320x568 360x800 390x844 with 1x and 2x text', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final s = await create();
    for (final size in [
      const Size(320, 568),
      const Size(360, 800),
      const Size(390, 844),
    ]) {
      t.view.physicalSize = size;
      for (final scale in [1.0, 2.0]) {
        await t.pumpWidget(const SizedBox());
        await t.pumpWidget(
          MaterialApp(
            builder: (c, child) => MediaQuery(
              data: MediaQuery.of(c)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!,
            ),
            home: Scaffold(
              appBar: AppBar(title: const Text('Ganpan')),
              body: LearningPath(store: s, voice: VoiceService()),
              bottomNavigationBar: const SizedBox(height: 72),
            ),
          ),
        );
        for (final f in learningFields) {
          await s.selectField(f.id);
          await t.pumpAndSettle();
          expect(t.takeException(), isNull, reason: '${f.id} $size $scale');
          final last = find.byKey(ValueKey('stage-${stagesFor(f.id).last.id}'));
          await t.ensureVisible(last);
          await t.pumpAndSettle();
          expect(t.takeException(), isNull);
        }
      }
    }
  });
  testWidgets(
    'completed state keeps lesson type check stars and next stage after relaunch',
    (t) async {
      final s = await create();
      final stage = curriculum.first;
      final a = (await s.start(stage))!;
      for (final q in stage.questions) {
        await s.submit(a, q.answer);
        await s.advance(a);
      }
      final restored = await create();
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: LearningPath(store: restored, voice: VoiceService()),
          ),
        ),
      );
      await t.pumpAndSettle();
      final node = find.byKey(const ValueKey('node-food:sign'));
      expect(
        find.descendant(of: node, matching: find.byIcon(Icons.check_rounded)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: node,
          matching: find.byIcon(Icons.storefront_rounded),
        ),
        findsOneWidget,
      );
      expect(find.text('START'), findsOneWidget);
      final scroller = find
          .descendant(
            of: find.byKey(const PageStorageKey('learn-scroll')),
            matching: find.byType(Scrollable),
          )
          .first;
      expect(t.state<ScrollableState>(scroller).position.pixels, 0);
      expect(restored.status(stagesFor('food')[1]), StageStatus.available);
      expect(restored.completed.length, 1);
    },
  );
  testWidgets(
    'reduced motion settles without repeating animation or changing saved data',
    (t) async {
      final s = await create();
      await s.learning.setSetting('reduceMotion', true);
      await s.save();
      final before = s.learning.prefs.getString(PathStore.key);
      await t.pumpWidget(GanpanApp(store: s.learning));
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 2));
      expect(t.binding.hasScheduledFrame, false);
      expect(s.learning.prefs.getString(PathStore.key), before);
      expect(t.takeException(), isNull);
    },
  );
}
