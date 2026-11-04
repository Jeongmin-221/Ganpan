import 'support/travel_navigation.dart';

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/l10n/message_catalog.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/path/curriculum.dart';
import 'package:ganpan/path/path_store.dart';
import 'package:ganpan/reading/reading_position.dart';
import 'package:ganpan/reference/reference_catalog.dart';
import 'package:ganpan/reference/reference_lesson.dart';
import 'package:ganpan/reference/reference_widgets.dart';
import 'package:ganpan/travel/travel_store.dart';
import 'package:ganpan/voice_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (call) async => call.method == 'getVoices'
          ? []
          : call.method == 'isLanguageAvailable'
          ? true
          : 1,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugin.csdcorp.com/speech_to_text'),
      (_) async => false,
    );
  });

  void viewport(WidgetTester t, {double width = 390}) {
    t.view.physicalSize = Size(width, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
  }

  Future<void> tap(WidgetTester t, Finder target) async {
    await revealCurrent(t, target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
  }

  Future<void> direct(
    WidgetTester t,
    LearningStore store,
    ReadingPositionStore reading,
    _Voice voice, {
    int step = 1,
    Locale locale = const Locale('ko', 'KR'),
    double scale = 1,
  }) async {
    await t.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: uiLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => ReferenceLesson(
                    category: travelCatalog.category('restaurant')!,
                    store: store,
                    reading: reading,
                    voice: voice,
                    initialStep: step,
                  ),
                ),
              ),
              child: const Text('open fixture'),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await tap(t, find.text('open fixture'));
  }

  void selected(WidgetTester t, String prefix, int active) {
    for (var i = 0; i < 3; i++) {
      final node = t
          .getSemantics(find.byKey(ValueKey('$prefix-$i')))
          .getSemanticsData();
      expect(
        node.flagsCollection.isSelected.toBoolOrNull(),
        i == active,
        reason: '$prefix-$i',
      );
      expect(node.flagsCollection.isChecked.toString(), contains('none'));
    }
  }

  test(
    'D03/D04 copy and argument templates exist in all six locales',
    () async {
      missingTranslationKeys.clear();
      final keys = englishMessagesByKey.keys.where(
        (k) =>
            k.startsWith('rLesson') ||
            [
              'rFinishLessonHint',
              'rReadingStage',
              'rWordPosition',
              'rTopicPosition',
            ].contains(k),
      );
      expect(keys.length, 26);
      final en = await AppLocalizations.delegate.load(uiLocales.first);
      for (final locale in uiLocales) {
        final l = await AppLocalizations.delegate.load(locale);
        for (final key in keys) {
          final text = translateKey(l, key, args: ['3', '8']);
          expect(text, isNot(contains('{p')));
          if (locale.languageCode != 'en') {
            expect(
              text,
              isNot(translateKey(en, key, args: ['3', '8'])),
              reason: '${localeId(locale)} $key',
            );
          }
        }
      }
      expect(missingTranslationKeys, isEmpty);
    },
  );

  testWidgets(
    'D03 known, next word, last-word stage and audio controls match their actions',
    (t) async {
      viewport(t);
      final prefs = await SharedPreferences.getInstance();
      final store = LearningStore(prefs), reading = ReadingPositionStore(prefs);
      final voice = _Voice();
      addTearDown(store.dispose);
      addTearDown(reading.dispose);
      addTearDown(voice.dispose);
      final words = travelCatalog.wordsFor('restaurant');
      await direct(t, store, reading, voice);
      selected(t, 'lesson-step', 1);
      expect(
        t
            .getSemantics(find.bySemanticsLabel('이전 단어'))
            .getSemanticsData()
            .flagsCollection
            .isEnabled
            .toBoolOrNull(),
        false,
      );
      await tap(t, find.bySemanticsLabel('천천히 듣기'));
      expect(voice.spoken.last, (words.first.ko, .315));
      expect(voice.rate, store.settings['speed']);
      await tap(t, find.byKey(const ValueKey('lesson-next-word')));
      expect(reading.value!.item, 1);
      expect(store.marks, isEmpty);
      await tap(t, find.byKey(const ValueKey('lesson-mark-known')));
      expect(
        TravelStore(prefs, legacy: store).state(words[1].id)['learned'],
        true,
      );
      // Jump only the bookmark to the last card; do not synthesize completion.
      await reading.record(
        ReadingPosition('restaurant', 1, item: words.length - 1),
      );
      await direct(t, store, reading, voice);
      final next = find.byKey(const ValueKey('lesson-next-word'));
      await t.ensureVisible(next);
      await t.pumpAndSettle();
      expect(t.getSemantics(next).label, '회화 학습으로');
      await tap(t, next);
      selected(t, 'lesson-step', 2);
      await tap(t, find.byKey(const ValueKey('lesson-step-0')));
      final signs = travelCatalog.signsFor('restaurant');
      for (var i = 0; i < signs.length; i++) {
        final signNext = find.byKey(const ValueKey('lesson-next-sign'));
        if (signs.length <= 1) break;
        await t.ensureVisible(signNext);
        await t.pumpAndSettle();
        expect(
          t.getSemantics(signNext).label,
          i + 1 < signs.length ? '다음 간판' : '단어 학습으로',
        );
        await tap(t, signNext);
      }
      await tap(t, find.byKey(const ValueKey('lesson-step-2')));
      await tap(t, find.byKey(const ValueKey('conversation-dialogues')));
      await tap(t, find.bySemanticsLabel('대화 전체 듣기').first);
      final dialogue = travelCatalog.dialoguesFor('restaurant').first;
      expect(
        voice.spoken.last.$1,
        dialogue.lines.map(travelCatalog.lineText).join(' '),
      );
      expect(find.text('학습 마치기'), findsOneWidget);
      expect(
        t.getSemantics(find.byKey(const ValueKey('lesson-next-step'))).label,
        '읽기 완료로 저장하고 돌아갑니다.',
      );
      final beforeFinish = prefs.getString(PathStore.key);
      await tap(t, find.byKey(const ValueKey('lesson-next-step')));
      expect(find.byType(ReferenceLesson), findsNothing);
      expect(prefs.getString(PathStore.key), beforeFinish);
      expect(reading.value!.step, 2);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'D04 jumping and returning keep existing achievements but never infer four-step completion',
    (t) async {
      viewport(t);
      final prefs = await SharedPreferences.getInstance();
      final store = LearningStore(prefs);
      addTearDown(store.dispose);
      await store.mark('sign:open', 'known');
      final completedId = stagesFor('food').first.id;
      await prefs.setString(
        PathStore.key,
        jsonEncode({
          'version': 1,
          'field': 'food',
          'completed': [completedId],
          'attempts': [],
          'active': {},
        }),
      );
      final reading = ReadingPositionStore(prefs);
      await reading.record(const ReadingPosition('restaurant', 0));
      reading.dispose();
      final learningBefore = prefs.getString(LearningStore.currentKey),
          pathBefore = prefs.getString(PathStore.key),
          travelBefore = prefs.getString(TravelStore.key);
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      selected(t, 'home-position', 0);
      await tap(t, find.byKey(const ValueKey('home-continue')));
      selected(t, 'lesson-step', 0);
      await tap(t, find.byKey(const ValueKey('lesson-step-2')));
      await tap(t, find.byKey(const ValueKey('conversation-dialogues')));
      selected(t, 'lesson-step', 2);
      await tap(t, find.byKey(const ValueKey('lesson-step-0')));
      selected(t, 'lesson-step', 0);
      await tap(t, find.byKey(const ValueKey('lesson-step-2')));
      await tap(t, find.byKey(const ValueKey('conversation-dialogues')));
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(find.text('Reading position: Conversation'), findsOneWidget);
      selected(t, 'home-position', 2);
      await tap(t, find.byKey(const ValueKey('reference-tab-0')));
      await t.scrollUntilVisible(
        find.byKey(const ValueKey('learn-position-0')),
        150,
        scrollable: find
            .descendant(
              of: find.byType(ReferenceLearn),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      selected(t, 'learn-position', 2);
      expect(
        find.descendant(
          of: find.byType(ReferenceLearn),
          matching: find.byWidgetPredicate((w) => w is Ri && w.name == 'check'),
        ),
        findsNothing,
      );
      expect(prefs.getString(LearningStore.currentKey), learningBefore);
      expect(prefs.getString(PathStore.key), pathBefore);
      expect(prefs.getString(TravelStore.key), travelBefore);
      final restoredPath = PathStore(LearningStore(prefs));
      expect(restoredPath.completed, contains(completedId));
      restoredPath.dispose();
      expect(store.marks['sign:open'], 'known');
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'D04 partial reading and app restart resume the same word without learning writes',
    (t) async {
      viewport(t);
      final prefs = await SharedPreferences.getInstance();
      var store = LearningStore(prefs);
      var reading = ReadingPositionStore(prefs);
      final voice = _Voice();
      addTearDown(voice.dispose);
      await direct(t, store, reading, voice, locale: uiLocales.first);
      await tap(t, find.byKey(const ValueKey('lesson-next-word')));
      final bookmark = prefs.getString(ReadingPositionStore.key);
      expect(reading.value!.item, 1);
      expect(store.todayCount, 0);
      expect(prefs.getString(TravelStore.key), isNull);
      expect(prefs.getString(PathStore.key), isNull);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpAndSettle();
      store.dispose();
      reading.dispose();
      store = LearningStore(prefs);
      reading = ReadingPositionStore(prefs);
      addTearDown(store.dispose);
      addTearDown(reading.dispose);
      await direct(
        t,
        store,
        reading,
        voice,
        step: reading.value!.step,
        locale: uiLocales.first,
      );
      expect(
        find.text(travelCatalog.wordsFor('restaurant')[1].ko),
        findsOneWidget,
      );
      expect(
        find.text(
          'Reading word 2 of ${travelCatalog.wordsFor('restaurant').length}',
        ),
        findsOneWidget,
      );
      expect(reading.value!.item, 1);
      // Offset may be restored by the app caller, but schema and card index persist.
      expect(jsonDecode(bookmark!)['item'], 1);
      expect(store.marks, isEmpty);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'D03 representative narrow layouts and localized semantics do not overflow',
    (t) async {
      viewport(t, width: 320);
      final prefs = await SharedPreferences.getInstance();
      final store = LearningStore(prefs), reading = ReadingPositionStore(prefs);
      final voice = _Voice();
      addTearDown(store.dispose);
      addTearDown(reading.dispose);
      addTearDown(voice.dispose);
      // Only the changed controls, not all languages × all learning content.
      for (final example in [
        (uiLocales[1], 2.0),
        (uiLocales[3], 1.0),
        (uiLocales[5], 1.0),
      ]) {
        await direct(
          t,
          store,
          reading,
          voice,
          locale: example.$1,
          scale: example.$2,
        );
        final context = t.element(find.byType(ReferenceLesson));
        expect(find.byKey(const ValueKey('lesson-next-step')), findsOneWidget);
        await t.scrollUntilVisible(
          find.byKey(const ValueKey('lesson-mark-known')),
          200,
          scrollable: find
              .descendant(
                of: find.byType(ReferenceLesson),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await t.pumpAndSettle();
        expect(
          t.getSemantics(find.byKey(const ValueKey('lesson-mark-known'))).label,
          rLabel(context, 'Mark as known and continue'),
        );
        expect(
          t.getRect(find.byKey(const ValueKey('lesson-mark-known'))).right,
          lessThanOrEqualTo(320),
        );
        expect(
          t.getRect(find.byKey(const ValueKey('lesson-next-word'))).right,
          lessThanOrEqualTo(320),
        );
        for (var i = 0; i < 3; i++) {
          expect(
            t.getSemantics(find.byKey(ValueKey('lesson-step-$i'))).label,
            rStepLabel(context, i),
          );
        }
        await tap(t, find.byKey(const ValueKey('lesson-step-2')));
        await tap(t, find.byKey(const ValueKey('conversation-dialogues')));
        selected(t, 'lesson-step', 2);
        await t.scrollUntilVisible(
          find.byKey(
            ValueKey(
              'dialogue-play-${travelCatalog.dialoguesFor('restaurant').first.id}',
            ),
          ),
          200,
          scrollable: find
              .descendant(
                of: find.byType(ReferenceLesson),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(
          t.getRect(find.byKey(const ValueKey('lesson-next-step'))).right,
          lessThanOrEqualTo(320),
        );
        expect(
          t.takeException(),
          isNull,
          reason: '${localeId(example.$1)} scale ${example.$2}',
        );
      }
    },
  );
}
