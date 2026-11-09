import 'package:ganpan/reference/reference_lesson_grid.dart';
import 'package:ganpan/widgets/translation_mode_bar.dart';
import 'package:ganpan/reference/reference_home.dart';
import 'package:ganpan/reference/reference_lesson.dart';
import 'package:ganpan/reference/reference_tools.dart';
import 'package:ganpan/reference/reference_widgets.dart';
import 'package:ganpan/voice_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/path/path_store.dart';
import 'package:ganpan/path/curriculum.dart';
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
      const MethodChannel('traversation/hy_model'),
      (call) async => call.method == 'modelExists' ? false : null,
    );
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
    await revealCurrent(t, target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
  }

  testWidgets(
    'Home prioritizes learning and keeps compact honest travel tools',
    (t) async {
      await root(t);
      expect(find.byType(ReferenceHome), findsOneWidget);
      expect(find.byKey(const ValueKey('home-interpreter')), findsOneWidget);
      await revealCurrent(t, find.byKey(const ValueKey('home-camera')));
      expect(find.text('Sign camera'), findsOneWidget);
      expect(find.text('Coming soon'), findsOneWidget);
      expect(find.byKey(const ValueKey('reference-sos')), findsOneWidget);
      expect(find.byKey(const ValueKey('home-continue')), findsOneWidget);
      expect(find.text('Start'), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('home-continue')));
      expect(selectedMainTab(t), 0);
      expect(
        find.byKey(const ValueKey('learn-category-restaurant')),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Home interpreter keeps keyboard and direction and reports missing model',
    (t) async {
      await root(t);
      await tap(t, find.byKey(const ValueKey('home-interpreter')));
      expect(find.byType(ReferenceTranslator), findsOneWidget);
      await t.enterText(find.byType(TextField), '커피 주세요');
      await tap(t, find.byKey(const ValueKey('translator-swap')));
      await revealCurrent(t, find.byKey(const ValueKey('hy-c-settings')));
      final controller = t
          .widget<TranslationModeBar>(find.byType(TranslationModeBar))
          .conversation;
      expect(controller.canTranslate, isFalse);
      expect(
        find.text(
          controller.engine.supported
              ? 'Prepare translation model'
              : 'Translation unavailable · Android app required.',
        ),
        findsOneWidget,
      );
      expect(find.text('커피 주세요'), findsOneWidget);
      expect(
        t.widget<RButton>(find.byKey(const ValueKey('translator-send'))).onTap,
        isNull,
      );
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(selectedMainTab(t), 2);
      expect(find.byKey(const ValueKey('home-interpreter')), findsOneWidget);
    },
  );

  testWidgets(
    'camera status route returns Home and its browse action opens Signs',
    (t) async {
      await root(t);
      await tap(t, find.byKey(const ValueKey('home-camera')));
      expect(find.byType(ReferenceCamera), findsOneWidget);
      expect(find.text('SOON'), findsOneWidget);
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.byType(ReferenceHome), findsOneWidget);
      await tap(t, find.byKey(const ValueKey('home-camera')));
      await tap(t, find.widgetWithText(RButton, 'Signs'));
      expect(selectedMainTab(t), 3);
      expect(find.byKey(const ValueKey('sign-filter-cafe')), findsOneWidget);
    },
  );

  testWidgets(
    'emergency flow requires confirmation, cancellation never opens the dialer, failure is honest',
    (t) async {
      await root(t);
      await tap(t, find.byKey(const ValueKey('reference-sos')));
      expect(find.byType(ReferenceEmergency), findsOneWidget);
      await tap(t, find.bySemanticsLabel('112 Police'));
      expect(find.text('Open phone app'), findsOneWidget);
      expect(dialerCalls, isEmpty);
      await tap(t, find.text('Cancel'));
      expect(dialerCalls, isEmpty);
      await tap(t, find.bySemanticsLabel('112 Police'));
      await tap(t, find.text('Open phone app'));
      expect(find.textContaining('112'), findsWidgets);
      expect(dialerCalls.where((c) => c.method == 'launch'), hasLength(1));
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(selectedMainTab(t), 2);
    },
  );

  testWidgets('Home category shortcut opens its reading lesson immediately', (
    t,
  ) async {
    await root(t);
    await tap(t, find.byKey(const ValueKey('home-continue')));
    await chooseLearningCategory(t, 'restaurant');
    final lesson = t.widget<ReferenceLesson>(find.byType(ReferenceLesson));
    expect(lesson.category.id, 'restaurant');
    expect(find.text('포장'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(ReferenceLessonGrid), findsOneWidget);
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
      expect(
        find.byKey(const ValueKey('stage-transport:word')),
        findsOneWidget,
      );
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
              home: ReferenceHome(store: s, voice: VoiceService()),
            ),
          );
          await t.pumpAndSettle();
          for (var i = 0; i < 5; i++) {
            await tap(t, mainTab(i));
            expect(t.takeException(), isNull, reason: '$size $scale tab $i');
          }
          if (size.width > 680) {
            expect(
              t
                  .getSize(
                    find
                        .descendant(
                          of: find.byType(RViewport).first,
                          matching: find.byType(ConstrainedBox),
                        )
                        .first,
                  )
                  .width,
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
            of: find.byKey(const PageStorageKey('reference-home')),
            matching: find.byType(Scrollable),
          )
          .first;
      await t.drag(scroller, const Offset(0, -240));
      await t.pumpAndSettle();
      final offset = t.state<ScrollableState>(scroller).position.pixels;
      expect(offset, greaterThan(0));
      await tap(t, mainTab(1));
      await tap(t, mainTab(2));
      expect(t.state<ScrollableState>(scroller).position.pixels, offset);
      expect(s.isLearned('coffee'), isTrue);
    },
  );
}
