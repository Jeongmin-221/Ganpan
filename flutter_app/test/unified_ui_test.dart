import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/path/path_store.dart';
import 'package:ganpan/path/curriculum.dart';
import 'package:ganpan/screens/sign_home.dart';
import 'package:ganpan/screens/interpreter_page.dart';
import 'package:ganpan/screens/travel_tools_home.dart';
import 'package:ganpan/screens/category_pages.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/theme/app_theme.dart';

import 'support/travel_navigation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final dialerCalls = <MethodCall>[];
  setUp(() {
    SharedPreferences.setMockInitialValues({LocaleController.key: 'en'});
    dialerCalls.clear();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (c) async => c.method == 'isLanguageAvailable' ? true : 1,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugin.csdcorp.com/speech_to_text'),
      (_) async => false,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/url_launcher'),
      (c) async {
        dialerCalls.add(c);
        return false;
      },
    );
  });
  Future<LearningStore> root(WidgetTester t) async {
    final s = LearningStore(await SharedPreferences.getInstance());
    await t.pumpWidget(GanpanApp(store: s));
    await t.pumpAndSettle();
    return s;
  }

  Future<void> tap(WidgetTester t, Finder target) async {
    await t.ensureVisible(target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
  }

  testWidgets(
    'Home prioritizes learning and keeps compact honest travel tools',
    (t) async {
      await root(t);
      expect(find.byType(TravelToolsHome), findsOneWidget);
      expect(find.byKey(const ValueKey('home-interpreter')), findsOneWidget);
      expect(find.text('Camera'), findsOneWidget);
      expect(find.text('Coming soon'), findsOneWidget);
      expect(find.byKey(const ValueKey('app-sos')), findsOneWidget);
      expect(find.byKey(const ValueKey('home-continue')), findsOneWidget);
      expect(find.text('Start learning'), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('home-learn')));
      expect(
        t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        0,
      );
      expect(
        find.byKey(const ValueKey('learn-category-restaurant')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Home interpreter keeps keyboard, direction and the existing unsupported-platform message',
    (t) async {
      await root(t);
      await tap(t, find.byKey(const ValueKey('home-interpreter')));
      expect(find.byType(InterpreterPage), findsOneWidget);
      await tap(t, find.byTooltip('Keyboard input'));
      await t.enterText(find.byType(TextField), '커피 주세요');
      await tap(t, find.byTooltip('Switch languages'));
      expect(find.text('English → Korean'), findsOneWidget);
      expect(find.text('커피 주세요'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(
        t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        2,
      );
      expect(find.byKey(const ValueKey('home-interpreter')), findsOneWidget);
    },
  );

  testWidgets(
    'camera status route returns Home and its browse action opens Signs',
    (t) async {
      await root(t);
      await tap(t, find.byKey(const ValueKey('home-camera')));
      expect(find.byType(CameraAvailabilityPage), findsOneWidget);
      expect(find.textContaining('not available yet'), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.byType(TravelToolsHome), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('home-camera')));
      await tap(t, find.byKey(const ValueKey('camera-browse-signs')));
      expect(
        t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        3,
      );
      expect(find.byKey(const ValueKey('signs-category-cafe')), findsOneWidget);
    },
  );

  testWidgets(
    'emergency flow requires confirmation, cancellation never opens the dialer, failure is honest',
    (t) async {
      await root(t);
      await tap(t, find.byKey(const ValueKey('app-sos')));
      expect(find.byType(EmergencyPage), findsOneWidget);
      await tap(t, find.widgetWithText(FilledButton, '112 · Police'));
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(dialerCalls, isEmpty);
      await tap(t, find.text('Cancel'));
      expect(dialerCalls, isEmpty);
      await tap(t, find.widgetWithText(FilledButton, '112 · Police'));
      await tap(t, find.text('Open dialer · 112'));
      expect(find.textContaining('No phone dialer available'), findsOneWidget);
      expect(dialerCalls.where((c) => c.method == 'launch'), hasLength(1));
      await t.pageBack();
      await t.pumpAndSettle();
      expect(
        t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        2,
      );
    },
  );

  testWidgets('Home category shortcut opens its reading lesson immediately', (
    t,
  ) async {
    await root(t);
    await tap(t, find.widgetWithText(ActionChip, 'Restaurant'));
    final lesson = t.widget<CategoryLessonPage>(
      find.byType(CategoryLessonPage),
    );
    expect(lesson.categoryId, 'restaurant');
    expect(find.text('김밥'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('learn-category-restaurant')),
      findsOneWidget,
    );
  });

  testWidgets(
    'legacy dashboard still continues the saved stage through Settings',
    (t) async {
      final s = await root(t);
      // Select the stage before reconstructing the shell's PathStore.
      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
      final path = PathStore(s);
      await path.selectField('transport');
      final first = stagesFor('transport').first;
      final attempt = (await path.start(first))!;
      for (final q in first.questions) {
        await path.submit(attempt, q.answer);
        await path.advance(attempt);
      }
      await t.pumpWidget(GanpanApp(store: s));
      await t.pumpAndSettle();
      await openLearningDashboard(t);
      expect(find.text('Transportation'), findsOneWidget);
      expect(find.text('1 / 5 stages complete · 20%'), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('home-continue')));
      expect(find.text('Build your words'), findsOneWidget);
      expect(find.text('1 of 4'), findsOneWidget);
      path.dispose();
    },
  );

  testWidgets(
    'five roots fit small, standard and wide viewports with safe insets and 2x text',
    (t) async {
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final s = LearningStore(await SharedPreferences.getInstance());
      for (final size in [
        const Size(320, 568),
        const Size(390, 844),
        const Size(1280, 960),
      ]) {
        t.view.physicalSize = size;
        for (final scale in [1.0, 2.0]) {
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(
            MaterialApp(
              theme: ganpanTheme(),
              builder: (c, child) => MediaQuery(
                data: MediaQuery.of(c).copyWith(
                  textScaler: TextScaler.linear(scale),
                  padding: const EdgeInsets.only(top: 24, bottom: 20),
                ),
                child: child!,
              ),
              home: SignHome(store: s),
            ),
          );
          await t.pumpAndSettle();
          for (var i = 0; i < 5; i++) {
            await tap(t, find.byType(NavigationDestination).at(i));
            expect(t.takeException(), isNull, reason: '$size $scale tab $i');
          }
          if (size.width > 680) {
            expect(
              t.getSize(find.byKey(const ValueKey('main-tab-body'))).width,
              lessThanOrEqualTo(680),
            );
          }
        }
      }
    },
  );

  testWidgets(
    'Home scroll survives tab changes and stored learning progress is preserved',
    (t) async {
      final s = await root(t);
      await s.mark('coffee', 'known');
      final scroller = find
          .descendant(
            of: find.byKey(const PageStorageKey('home-scroll')),
            matching: find.byType(Scrollable),
          )
          .first;
      await t.drag(scroller, const Offset(0, -240));
      await t.pumpAndSettle();
      final offset = t.state<ScrollableState>(scroller).position.pixels;
      expect(offset, greaterThan(0));
      await tap(t, find.byType(NavigationDestination).at(1));
      await tap(t, find.byType(NavigationDestination).at(2));
      expect(t.state<ScrollableState>(scroller).position.pixels, offset);
      expect(s.isLearned('coffee'), isTrue);
    },
  );
}
