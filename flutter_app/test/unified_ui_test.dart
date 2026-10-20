import 'package:ganpan/screens/review_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/screens/sign_home.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/path/path_store.dart';
import 'package:ganpan/path/curriculum.dart';
import 'package:ganpan/path/learning_path.dart';
import 'package:ganpan/widgets/cozy_widgets.dart';
import 'package:ganpan/theme/app_theme.dart';

Finder destination(String name) => find.byWidgetPredicate(
  (w) => w is NavigationDestination && w.label == name,
);
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final calls = <MethodCall>[];
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    calls.clear();
    for (final channel in [
      'flutter_tts',
      'plugin.csdcorp.com/speech_to_text',
    ]) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(MethodChannel(channel), (call) async {
            calls.add(call);
            return channel == 'flutter_tts' ? 1 : false;
          });
    }
  });
  Future<LearningStore> create() async => LearningStore(
    await SharedPreferences.getInstance(),
    clock: () => DateTime(2026, 10, 20, 10),
  );
  Future<void> tapTab(WidgetTester t, String tab) async {
    await t.tap(destination(tab));
    await t.pumpAndSettle();
  }

  Future<void> root(WidgetTester t, LearningStore s) async {
    await t.pumpWidget(GanpanApp(store: s));
    await t.pumpAndSettle();
  }

  Future<void> pass(PathStore p, LearningStage stage) async {
    final a = (await p.start(stage))!;
    for (final q in stage.questions) {
      await p.submit(a, q.answer);
      await p.advance(a);
    }
  }

  testWidgets(
    'Home is a real dashboard and every destination preserves its role',
    (t) async {
      final s = await create();
      await root(t, s);
      expect(find.text('Good morning!'), findsOneWidget);
      expect(find.text('Your first words are waiting'), findsOneWidget);
      expect(find.byType(VillageStageButton), findsNothing);
      for (var i = 0; i < 5; i++) {
        await tapTab(
          t,
          ['Learn', 'Collection', 'Home', 'Interpreter', 'My'][i],
        );
        expect(
          t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
          i,
        );
        expect(t.takeException(), isNull);
      }
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(
        t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        2,
      );
    },
  );
  testWidgets(
    'Home continues selected field current stage directly and Learn agrees',
    (t) async {
      final s = await create();
      final p = PathStore(s);
      await p.selectField('transport');
      await pass(p, stagesFor('transport').first);
      await root(t, s);
      expect(find.text('Transportation'), findsOneWidget);
      expect(find.text('1 / 5 stages complete · 20%'), findsOneWidget);
      await t.ensureVisible(find.byKey(const ValueKey('home-continue')));
      await t.tap(find.byKey(const ValueKey('home-continue')));
      await t.pumpAndSettle();
      expect(find.text('Build your words'), findsOneWidget);
      expect(find.text('1 of 4'), findsOneWidget);
      await t.tap(find.byType(CloseButton));
      await t.pumpAndSettle();
      expect(
        t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        2,
      );
      await tapTab(t, 'Learn');
      final node = t.widget<VillageStageButton>(
        find.byKey(const ValueKey('node-transport:word')),
      );
      expect(node.current, true);
      expect(node.status, StageStatus.inProgress);
    },
  );
  testWidgets(
    'Home vocabulary is learned current-field content and opens filtered Collection detail TTS',
    (t) async {
      final s = await create();
      await s.mark('coffee', 'known');
      await s.mark('exit', 'known');
      await root(t, s);
      expect(find.text('커피'), findsOneWidget);
      expect(find.text('출구'), findsNothing);
      await t.ensureVisible(find.byKey(const ValueKey('home-vocabulary-all')));
      await t.tap(find.byKey(const ValueKey('home-vocabulary-all')));
      await t.pumpAndSettle();
      expect(
        t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        1,
      );
      expect(t.widget<CozyFields>(find.byType(CozyFields)).selected, 'food');
      expect(t.widget<SwitchListTile>(find.byType(SwitchListTile)).value, true);
      await t.scrollUntilVisible(find.text('커피'),160,scrollable:find.descendant(of:find.byKey(const PageStorageKey('collection-scroll')),matching:find.byType(Scrollable)).first);
      await t.tap(find.text('커피'));
      await t.pumpAndSettle();
      expect(find.text('One coffee, please.'), findsOneWidget);
      await t.ensureVisible(find.widgetWithText(FilledButton, 'Listen'));
      await t.tap(find.widgetWithText(FilledButton, 'Listen'));
      await t.pumpAndSettle();
      expect(
        calls.any(
          (c) => c.method == 'speak' && c.arguments.toString().contains('커피'),
        ),
        true,
      );
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(t.widget<CozyFields>(find.byType(CozyFields)).selected, 'food');
    },
  );
  testWidgets(
    'unlearned collection sign opens its actual field without unlocking content',
    (t) async {
      final s = await create();
      await root(t, s);
      await tapTab(t, 'Collection');
      await t.scrollUntilVisible(
        find.byKey(const ValueKey('collect-sign:pharmacy')),
        140,
        scrollable: find
            .descendant(
              of: find.byKey(const PageStorageKey('collection-scroll')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await Scrollable.ensureVisible(
        t.element(find.byKey(const ValueKey('collect-sign:pharmacy'))),
        alignment: .25,
      );
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('collect-sign:pharmacy')));
      await t.pumpAndSettle();
      expect(
        t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        0,
      );
      expect(find.text('Everyday Places'), findsOneWidget);
      expect(PathStore(s).completed, isEmpty);
      expect(s.marks, isEmpty);
    },
  );
  testWidgets(
    'Home review route saves completed review and returns through Review to Home',
    (t) async {
      final s = await create();
      await s.mark('sign:coffee', 'review');
      await root(t, s);
      await t.ensureVisible(find.byKey(const ValueKey('home-review')));
      await t.tap(find.byKey(const ValueKey('home-review')));
      await t.pumpAndSettle();
      expect(find.byType(ReviewPage), findsOneWidget);
      await t.ensureVisible(find.widgetWithText(FilledButton, 'Start review'));
      await t.tap(find.widgetWithText(FilledButton, 'Start review'));
      await t.pumpAndSettle();
      await t.tap(find.text('I know'));
      await t.pumpAndSettle();
      await t.tap(find.text('Done'));
      await t.pumpAndSettle();
      expect(find.byType(ReviewPage), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(
        t.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        2,
      );
      expect(
        (await create()).progress['sign:coffee']!.status,
        LearningStatus.reviewCompleted,
      );
    },
  );
  testWidgets('fully completed Home field has real practice-again action', (
    t,
  ) async {
    final s = await create();
    final p = PathStore(s);
    for (final stage in stagesFor('daily')) {
      await pass(p, stage);
    }
    await root(t, s);
    expect(find.text('All stages complete'), findsOneWidget);
    expect(find.text('4 / 4 stages complete · 100%'), findsOneWidget);
    await t.ensureVisible(find.byKey(const ValueKey('home-continue')));
    await t.tap(find.byKey(const ValueKey('home-continue')));
    await t.pumpAndSettle();
    expect(find.text('Field checkpoint'), findsOneWidget);
    expect(PathStore(s).completed.length, 4);
  });
  testWidgets(
    'all five tabs and settings fit four mobile sizes and a wide screen at 1x 2x',
    (t) async {
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final s = await create();
      await s.mark('sign:coffee', 'review');
      await s.mark('exit', 'known');
      for (final size in [
        const Size(320, 568),
        const Size(360, 800),
        const Size(390, 844),
        const Size(430, 932),
        const Size(1280, 960),
      ]) {
        t.view.physicalSize = size;
        for (final scale in [1.0, 2.0]) {
          await t.pumpWidget(const SizedBox());
          await t.pumpWidget(
            MaterialApp(
              theme: ganpanTheme(),
              builder: (c, child) => MediaQuery(
                data: MediaQuery.of(c)
                    .copyWith(textScaler: TextScaler.linear(scale)),
                child: child!,
              ),
              home: SignHome(store: s),
            ),
          );
          await t.pumpAndSettle();
          if (size.width > 680) {
            expect(
              t.getSize(find.byType(IndexedStack)).width,
              lessThanOrEqualTo(680),
            );
          }
          for (final tab in [
            'Learn',
            'Collection',
            'Home',
            'Interpreter',
            'My',
          ]) {
            await tapTab(t, tab);
            expect(t.takeException(), isNull, reason: '$size $scale $tab');
          }
          await t.ensureVisible(
            find.widgetWithText(OutlinedButton, 'Settings'),
          );
          await t.tap(find.widgetWithText(OutlinedButton, 'Settings'));
          await t.pumpAndSettle();
          expect(t.takeException(), isNull, reason: '$size $scale Settings');
          await t.pageBack();
          await t.pumpAndSettle();
        }
      }
    },
  );
  testWidgets('Home quick audio gives actionable unavailable feedback', (
    t,
  ) async {
    final s = await create();
    await s.mark('coffee', 'known');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (call) async => call.method == 'isLanguageAvailable' ? false : 1,
        );
    await root(t, s);
    await t.ensureVisible(find.byTooltip('Listen to 커피'));
    await t.tap(find.byTooltip('Listen to 커피'));
    await t.pumpAndSettle();
    expect(find.textContaining('Korean voice is unavailable'), findsOneWidget);
  });
  testWidgets('Home scroll and tab state survive a round trip', (t) async {
    await root(t, await create());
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
    await tapTab(t, 'Collection');
    await tapTab(t, 'Home');
    expect(t.state<ScrollableState>(scroller).position.pixels, offset);
  });
}
