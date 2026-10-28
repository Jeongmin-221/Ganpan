import 'package:ganpan/screens/review_page.dart';
import 'package:flutter/material.dart';

import 'support/travel_navigation.dart';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/screens/sign_home.dart';
import 'package:ganpan/widgets/sign_photo.dart';
import 'package:ganpan/screens/photo_lesson.dart';
import 'package:ganpan/data/signs.dart';
import 'package:ganpan/voice_service.dart';

Finder nav(String label) => find.byWidgetPredicate(
  (w) =>
      w is NavigationDestination &&
      w.label ==
          (label == 'My'
              ? 'Settings'
              : label == 'Collection'
              ? 'Vocabulary'
              : label == 'Interpreter'
              ? 'Signs'
              : label),
);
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
  testWidgets('home has five destinations and Learn retains locked stages', (
    tester,
  ) async {
    await tester.pumpWidget(GanpanApp(store: await store()));
    await tester.pumpAndSettle();
    for (final label in ['Learn', 'Vocabulary', 'Home', 'Signs', 'Settings']) {
      expect(nav(label), findsOneWidget);
    }
    expect(find.byType(PageView), findsNothing);
    expect(find.text('TODAY’S LESSON'), findsNothing);
    await tester.tap(nav('Learn'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(
      find.byKey(const ValueKey('open-stage-practice')),
    );
    await tester.tap(find.byKey(const ValueKey('open-stage-practice')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('stage-food:sign')), findsOneWidget);
    expect(find.byKey(const ValueKey('stage-food:word')), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const ValueKey('stage-food:word')))
          .onPressed,
      isNotNull,
    );
    expect(find.byType(GridView), findsNothing);
  });
  testWidgets(
    'tab changes retain path scroll and Android Back returns to Home',
    (tester) async {
      await tester.pumpWidget(GanpanApp(store: await store()));
      await tester.pumpAndSettle();
      await tester.tap(nav('Learn'));
      await tester.pumpAndSettle();
      final scroll = find.byKey(const ValueKey('learning-carousel'));
      await tester.drag(scroll, const Offset(-450, 0));
      await tester.pumpAndSettle();
      final position = tester.widget<PageView>(scroll).controller!.page!;
      expect(position, greaterThan(0));
      await tester.tap(nav('Collection'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        2,
      );
      await tester.tap(nav('Learn'));
      await tester.pumpAndSettle();
      expect(tester.widget<PageView>(scroll).controller!.page, position);
    },
  );
  testWidgets(
    'Collection routes to free deck preview and Back keeps selected tab',
    (tester) async {
      await tester.pumpWidget(GanpanApp(store: await store()));
      await tester.pumpAndSettle();
      await openLegacyCollection(tester);
      await tester.scrollUntilVisible(
        find.text('Free practice decks'),
        150,
        scrollable: find
            .descendant(
              of: find.byKey(const PageStorageKey('collection-scroll')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(find.text('Free practice decks'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('deck-cafe')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('deck-cafe')));
      await tester.pumpAndSettle();
      expect(find.text('Start 2-card lesson'), findsOneWidget);
      expect(find.byType(SignPhoto), findsWidgets);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      if (find.byType(NavigationBar).evaluate().isEmpty) {
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        1,
      );
      expect(
        find.byKey(const ValueKey('vocabulary-category-cafe')),
        findsOneWidget,
      );
    },
  );
  testWidgets(
    'My opens settings without losing learning data or My selection',
    (tester) async {
      final s = await store();
      await s.mark('coffee', 'known');
      await tester.pumpWidget(GanpanApp(store: s));
      await tester.pumpAndSettle();
      await tester.tap(nav('My'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-learning')));
      await tester.pumpAndSettle();
      expect(find.text('Romanization'), findsOneWidget);
      await tester.tap(find.byType(SwitchListTile).first);
      await tester.pumpAndSettle();
      expect(s.settings['roman'], false);
      expect(s.known, 1);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        4,
      );
      expect((await store()).settings['roman'], false);
    },
  );
  testWidgets('category search stays selected across tab navigation', (
    tester,
  ) async {
    await tester.pumpWidget(GanpanApp(store: await store()));
    await tester.pumpAndSettle();
    await tester.tap(nav('Collection'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('vocabulary-category-cafe')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('category-search')),
      'coffee',
    );
    await tester.pumpAndSettle();
    await tester.tap(nav('Learn'));
    await tester.pumpAndSettle();
    await tester.tap(nav('Collection'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('browse-coffee')), findsOneWidget);
    expect(find.byKey(const ValueKey('browse-menu')), findsNothing);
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
        for (final label in [
          'Learn',
          'Collection',
          'Home',
          'Interpreter',
          'My',
        ]) {
          await tester.tap(nav(label));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }
      }
    },
  );
  testWidgets(
    'immersive lesson keeps photo large and judgments reachable at 2x text',
    (tester) async {
      tester.view.physicalSize = const Size(320, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final s = await store();
      await tester.pumpWidget(
        MaterialApp(
          builder: (c, child) => MediaQuery(
            data: MediaQuery.of(c)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: PhotoLesson(
            store: s,
            voice: VoiceService(),
            items: signCards.take(2).toList(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<SignPhoto>(find.byType(SignPhoto)).height,
        greaterThanOrEqualTo(300),
      );
      await tester.scrollUntilVisible(find.text('Reveal meaning'), 100);
      await Scrollable.ensureVisible(
        tester.element(find.text('Reveal meaning')),
        alignment: .3,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reveal meaning'));
      await tester.pumpAndSettle();
      expect(find.text('Coffee'), findsOneWidget);
      expect(
        tester.getRect(find.widgetWithText(FilledButton, 'I know')).bottom,
        lessThanOrEqualTo(780),
      );
      await tester.tap(find.text('I know'));
      await tester.pumpAndSettle();
      expect(s.marks['sign:coffee'], 'known');
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(s.marks['sign:coffee'], isNull);
      expect(find.text('1 of 2'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    },
  );
  testWidgets(
    'review completion returns through Collection Review route and keeps saved state',
    (tester) async {
      final s = await store();
      await s.mark('sign:coffee', 'review');
      await tester.pumpWidget(GanpanApp(store: s));
      await tester.pumpAndSettle();
      await tester.tap(nav('My'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('settings-advanced')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.widgetWithText(ListTile, 'Review list and filters'),
      );
      await tester.tap(
        find.widgetWithText(ListTile, 'Review list and filters'),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Start review'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('I know'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.byType(ReviewPage), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      if (find.byType(NavigationBar).evaluate().isEmpty) {
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        4,
      );
      expect(s.progress['sign:coffee']!.status, LearningStatus.reviewCompleted);
      expect((await store()).marks['sign:coffee'], 'known');
    },
  );
  testWidgets(
    'learning microphone action opens its own target sentence then returns',
    (tester) async {
      final s = await store();
      await tester.pumpWidget(
        MaterialApp(
          home: PhotoLesson(
            store: s,
            voice: VoiceService(),
            items: [signCards.first],
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Practice this sentence'));
      await tester.pumpAndSettle();
      expect(find.text(signCards.first.example), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('1 of 1'), findsOneWidget);
      expect(s.marks, isEmpty);
    },
  );
}
