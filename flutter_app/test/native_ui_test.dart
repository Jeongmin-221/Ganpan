import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/screens/sign_home.dart';
import 'package:ganpan/widgets/sign_photo.dart';

Finder nav(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (call) async => 1,
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugin.csdcorp.com/speech_to_text'),
          (call) async => false,
        );
  });
  Future<LearningStore> store() async =>
      LearningStore(await SharedPreferences.getInstance());
  testWidgets(
    'dashboard has four destinations compact lesson and two-column deck grid',
    (tester) async {
      await tester.pumpWidget(GanpanApp(store: await store()));
      await tester.pumpAndSettle();
      for (final label in ['Home', 'Learn', 'Review', 'My']) {
        expect(nav(label), findsOneWidget);
      }
      expect(find.byType(PageView), findsNothing);
      expect(find.text('TODAY’S LESSON'), findsNothing);
      expect(
        find.byKey(const ValueKey('current-lesson-action')),
        findsOneWidget,
      );
      final cafe = tester.getRect(find.byKey(const ValueKey('deck-cafe')));
      final food = tester.getRect(find.byKey(const ValueKey('deck-food')));
      expect(cafe.top, food.top);
      expect(food.left, greaterThan(cafe.right));
    },
  );
  testWidgets(
    'tab changes retain home scroll and Android Back returns to Home',
    (tester) async {
      await tester.pumpWidget(GanpanApp(store: await store()));
      await tester.pumpAndSettle();
      final scroll = find
          .descendant(
            of: find.byKey(const PageStorageKey('home-scroll')),
            matching: find.byType(Scrollable),
          )
          .first;
      await tester.drag(scroll, const Offset(0, -240));
      await tester.pumpAndSettle();
      final position = tester.state<ScrollableState>(scroll).position.pixels;
      expect(position, greaterThan(0));
      await tester.tap(nav('Learn'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        0,
      );
      expect(tester.state<ScrollableState>(scroll).position.pixels, position);
    },
  );
  testWidgets('Learn routes to deck preview and Back keeps selected tab', (
    tester,
  ) async {
    await tester.pumpWidget(GanpanApp(store: await store()));
    await tester.pumpAndSettle();
    await tester.tap(nav('Learn'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('deck-cafe')));
    await tester.pumpAndSettle();
    expect(find.text('Start 2-card lesson'), findsOneWidget);
    expect(find.byType(SignPhoto), findsWidgets);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
    expect(find.byKey(const PageStorageKey('learn-scroll')), findsOneWidget);
  });
  testWidgets(
    'My opens settings without losing learning data or My selection',
    (tester) async {
      final s = await store();
      await s.mark('coffee', 'known');
      await tester.pumpWidget(GanpanApp(store: s));
      await tester.pumpAndSettle();
      await tester.tap(nav('My'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Romanization'), findsOneWidget);
      await tester.tap(find.byType(SwitchListTile).first);
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(s.settings['roman'], false);
      expect(s.known, 1);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        3,
      );
      expect((await store()).settings['roman'], false);
    },
  );
  testWidgets('Review filter stays selected across navigation', (tester) async {
    final s = await store();
    await s.mark('sign:coffee', 'review');
    await tester.pumpWidget(GanpanApp(store: s));
    await tester.pumpAndSettle();
    await tester.tap(nav('Review'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('All learned'));
    await tester.pumpAndSettle();
    await tester.tap(nav('Home'));
    await tester.pumpAndSettle();
    await tester.tap(nav('Review'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'All learned'))
          .selected,
      true,
    );
  });
  testWidgets(
    'all root tabs fit 320 390 428px with enlarged text and safe insets',
    (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final s = await store();
      for (final width in [320.0, 390.0, 428.0]) {
        tester.view.physicalSize = Size(width, 780);
        tester.view.devicePixelRatio = 1;
        await tester.pumpWidget(
          MaterialApp(
            builder: (c, child) => MediaQuery(
              data: MediaQuery.of(c).copyWith(
                textScaler: const TextScaler.linear(2),
                padding: const EdgeInsets.only(top: 24, bottom: 20),
              ),
              child: child!,
            ),
            home: SignHome(key: ValueKey(width), store: s),
          ),
        );
        await tester.pumpAndSettle();
        for (final label in ['Home', 'Learn', 'Review', 'My']) {
          await tester.tap(nav(label));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
    },
  );
}
