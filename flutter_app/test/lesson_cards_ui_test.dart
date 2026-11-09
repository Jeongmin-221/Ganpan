import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/reading/lesson_collection.dart';
import 'package:ganpan/reading/reading_position.dart';
import 'package:ganpan/reference/reference_collection.dart';
import 'package:ganpan/reference/reference_lesson.dart';
import 'package:ganpan/reference/reference_widgets.dart';
import 'package:ganpan/voice_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

import 'lesson_collection_test.dart' show RejectCollectionWrite;

class _Voice extends VoiceService {
  final spoken = <(String, double)>[];
  @override
  Future<void> say(String text) async {
    spoken.add((text, rate));
  }

  @override
  Future<void> stop() async {}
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
  late LearningStore store;
  late ReadingPositionStore reading;
  late _Voice voice;
  Future<void> open(
    WidgetTester t, {
    int step = 0,
    double width = 390,
    double scale = 1,
    bool reduced = false,
    Locale locale = const Locale('en'),
  }) async {
    t.view.physicalSize = Size(width, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final prefs = await SharedPreferences.getInstance();
    store = LearningStore(prefs);
    reading = ReadingPositionStore(prefs);
    voice = _Voice();
    addTearDown(store.dispose);
    addTearDown(reading.dispose);
    addTearDown(voice.dispose);
    await t.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: reduced,
          ),
          child: child!,
        ),
        home: ReferenceLesson(
          category: travelCatalog.category('cafe')!,
          store: store,
          voice: voice,
          reading: reading,
          initialStep: step,
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder finder) async {
    await t.ensureVisible(finder);
    await t.pumpAndSettle();
    await t.tap(finder);
    await t.pumpAndSettle();
  }

  Finder key(String value) => find.byKey(ValueKey(value));
  Finder getPager() => find.byType(PageView);
  Future<void> check(WidgetTester t) => tap(t, key('lesson-check'));

  testWidgets(
    'sign card tracks the finger, snaps back, swipes both ways and keeps TTS separate',
    (t) async {
      await open(t);
      final signs = travelCatalog.signsFor('cafe');
      await t.drag(getPager(), const Offset(-35, 0));
      await t.pumpAndSettle();
      expect(reading.value!.item, 0);
      await t.drag(getPager(), const Offset(-300, 0));
      await t.pumpAndSettle();
      expect(reading.value!.item, 1);
      expect(find.text('2 / ${signs.length}'), findsOneWidget);
      await tap(t, find.bySemanticsLabel('Listen').first);
      expect(voice.spoken.last.$1, signs[1].ko);
      expect(reading.value!.item, 1);
      await t.drag(getPager(), const Offset(300, 0));
      await t.pumpAndSettle();
      expect(reading.value!.item, 0);
      expect(reading.collection.acquired, isEmpty);
      expect(store.marks, isEmpty);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'one wrong answer teaches the answer; correct retry persists before a 420ms collection flight',
    (t) async {
      await open(t, step: 1);
      final card = lessonCards(travelCatalog, 'cafe', 1).first;
      await check(t);
      final choices = find.byWidgetPredicate(
        (w) =>
            w is RButton &&
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('answer-'),
      );
      final wrong = choices
          .evaluate()
          .map((e) => e.widget as RButton)
          .firstWhere((w) => w.key != ValueKey('answer-${card.key}'));
      await tap(t, find.byKey(wrong.key!));
      expect(reading.collection.result(card).wrong, 1);
      expect(reading.collection.acquired, isEmpty);
      expect(find.textContaining('The answer is'), findsOneWidget);
      await tap(t, key('lesson-relearn'));
      await check(t);
      final answer = key('answer-${card.key}');
      await t.ensureVisible(answer);
      await t.pumpAndSettle();
      await t.tap(answer);
      await t.pump();
      await t.pump(const Duration(milliseconds: 180));
      expect(reading.collection.result(card).acquired, true);
      expect(store.marks, isEmpty);
      final transform = t.widget<Transform>(key('card-acquisition'));
      expect(transform.transform.storage[0], lessThan(1));
      await t.pumpAndSettle();
      expect(reading.value!.item, 1);
      await tap(t, key('lesson-collection'));
      expect(find.byType(ReferenceCollection), findsOneWidget);
      expect(find.text(card.korean), findsOneWidget);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'failed native answer write shows retry without acquiring or advancing',
    (t) async {
      final platform = RejectCollectionWrite();
      SharedPreferencesStorePlatform.instance = platform;
      await open(t, step: 1);
      final card = lessonCards(travelCatalog, 'cafe', 1).first;
      await check(t);
      platform.fail = true;
      final answer = key('answer-${card.key}');
      // Resolve the delayed platform write with fake test time.
      await t.ensureVisible(answer);
      await t.pumpAndSettle();
      await t.tap(answer);
      await t.pump(const Duration(milliseconds: 10));
      await t.pumpAndSettle();
      expect(reading.collection.acquired, isEmpty);
      expect(reading.value!.item, 0);
      expect(find.textContaining('Could not save this answer'), findsOneWidget);
      platform.fail = false;
      await t.tap(answer);
      await t.pump(const Duration(milliseconds: 10));
      await t.pumpAndSettle();
      expect(reading.collection.acquired.length, 1);
      expect(reading.value!.item, 1);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'reduced motion immediately collects with no shrinking animation; repeats do not duplicate cards',
    (t) async {
      await open(t, step: 1, reduced: true);
      final card = lessonCards(travelCatalog, 'cafe', 1).first;
      await check(t);
      await tap(t, key('answer-${card.key}'));
      expect(reading.value!.item, 1);
      expect(
        t.widget<Transform>(key('card-acquisition')).transform.storage[0],
        1,
      );
      await tap(t, key('lesson-previous-card'));
      await check(t);
      await tap(t, key('answer-${card.key}'));
      expect(reading.collection.acquired.length, 1);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'conversation cards swipe, preserve section and use actual dialogue audio and situation checks',
    (t) async {
      await open(t, step: 2);
      await t.drag(getPager(), const Offset(-300, 0));
      await t.pumpAndSettle();
      expect(reading.value!.item, 1);
      await tap(t, key('conversation-dialogues'));
      final dialogue = travelCatalog.dialoguesFor('cafe').first;
      await tap(t, key('dialogue-play-${dialogue.id}'));
      expect(
        voice.spoken.last.$1,
        dialogue.lines.map(travelCatalog.lineText).join(' '),
      );
      expect(reading.value!.conversationSection, 'dialogues');
      expect(reading.value!.item, 0);
      await check(t);
      expect(
        find.text('Which situation matches this conversation?'),
        findsOneWidget,
      );
      final card = lessonCards(
        travelCatalog,
        'cafe',
        2,
        section: 'dialogues',
      ).first;
      await tap(t, key('answer-${card.key}'));
      expect(reading.collection.result(card).acquired, true);
      expect(reading.completedPhases('cafe'), isEmpty);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'narrow large text cards, options and step switching do not overflow or create completion',
    (t) async {
      await open(
        t,
        step: 1,
        width: 320,
        scale: 2,
        locale: const Locale('ko', 'KR'),
      );
      await check(t);
      expect(t.takeException(), isNull);
      await tap(t, key('lesson-step-2'));
      await tap(t, key('conversation-dialogues'));
      await check(t);
      expect(t.takeException(), isNull);
      await tap(t, key('lesson-step-0'));
      expect(reading.value!.step, 0);
      expect(reading.completedPhases('cafe'), isEmpty);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'home tools share one compact surface; icons and text show an ordered three-step flow',
    (t) async {
      final prefs = await SharedPreferences.getInstance();
      final store = LearningStore(prefs);
      addTearDown(store.dispose);
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      final tools = key('home-travel-tools');
      expect(
        find.descendant(of: tools, matching: key('home-interpreter')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: tools, matching: key('home-camera')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: tools, matching: key('home-emergency')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: tools, matching: find.text('Coming soon')),
        findsOneWidget,
      );
      expect(find.text('SOS'), findsOneWidget);
      final surface = t.widget<RSurface>(key('home-learning-card'));
      expect(surface.color.a, lessThan(.8));
      for (var i = 0; i < 5; i++) {
        expect(key('reference-tab-$i'), findsOneWidget);
      }
      final camera = t.getRect(key('home-camera')),
          translator = t.getRect(key('home-interpreter'));
      expect(camera.top, translator.top);
      expect(t.takeException(), isNull);
    },
  );
}
