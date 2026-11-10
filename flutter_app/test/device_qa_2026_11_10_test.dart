// Regressions for the 2026-11-10 Android device QA (QA 결과/FUNCTIONAL_QA_2026-11-10).
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/content.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/reading/category_learning_store.dart';
import 'package:ganpan/reading/integrated_cards.dart';
import 'package:ganpan/reading/reading_position.dart';
import 'package:ganpan/reference/reference_catalog.dart';
import 'package:ganpan/reference/reference_lesson.dart';
import 'package:ganpan/reference/reference_tools.dart';
import 'package:ganpan/reference/reference_widgets.dart';
import 'package:ganpan/translation/translation_service.dart';
import 'package:ganpan/travel/travel_store.dart';
import 'package:ganpan/voice_service.dart';
import 'package:ganpan/widgets/translation_credit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'conversation_test.dart' show ConversationVoice;
import 'integrated_learning_test.dart' show smallIntegratedCatalog;

import 'support/card_quiz.dart';

class _Voice extends VoiceService {
  @override
  Future<void> say(String text) async {}
  @override
  Future<void> stop() async {}
}

class _PendingEngine implements ManagedTranslationEngine {
  final requests = <String>[];
  final outputs = <Completer<TranslationResult>>[];
  int cancellations = 0;
  @override
  bool get supported => true;
  @override
  TranslationOrigin get origin => TranslationOrigin.device;
  @override
  Future<TranslationResult> translateResult(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
  }) {
    requests.add(text);
    final result = Completer<TranslationResult>();
    outputs.add(result);
    return result.future;
  }

  @override
  Future<String> translate(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
  }) async => (await translateResult(
    text,
    fromKorean: fromKorean,
    progress: progress,
  )).translated;
  void finish(int i, String output) => outputs[i].complete(
    TranslationResult(requests[i], output, false, engine: 'qa-contract'),
  );
  @override
  void cancel() {
    cancellations++;
    for (final output in outputs) {
      if (!output.isCompleted) {
        output.completeError(
          const TranslationFailure(TranslationFailureCode.cancelled),
        );
      }
    }
  }

  @override
  void dispose() => cancel();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (c) async => c.method == 'getVoices' ? [] : 1,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugin.csdcorp.com/speech_to_text'),
      (_) async => false,
    );
  });
  void viewport(WidgetTester t, Size size) {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
  }

  Widget app(Widget home) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  );

  testWidgets(
    'F1: an English first frame narrower than the tab bar stays error free',
    (t) async {
      // Android can lay out the first frame with a near-zero width.
      viewport(t, const Size(40, 844));
      SharedPreferences.setMockInitialValues({'ganpan.ui.locale.v1': 'en'});
      final store = LearningStore(await SharedPreferences.getInstance());
      // Overflow stripes on a 40px transient frame are expected; any other
      // error (negative constraints) replaces part of the tree with an error.
      final errors = <FlutterErrorDetails>[];
      final previous = FlutterError.onError;
      FlutterError.onError = errors.add;
      await t.pumpWidget(GanpanApp(store: store));
      await t.pump();
      t.view.physicalSize = const Size(390, 844);
      await t.pumpAndSettle();
      FlutterError.onError = previous;
      expect(
        errors
            .map((e) => e.exceptionAsString())
            .where((e) => !e.contains('overflowed')),
        isEmpty,
      );
      for (final tab in [1, 0, 3, 4, 2]) {
        await t.tap(find.byKey(ValueKey('reference-tab-$tab')));
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: 'tab $tab');
      }
      expect(find.text('Settings'), findsWidgets);
    },
  );

  testWidgets('F2: signs without an example still show word, meaning, audio', (
    t,
  ) async {
    viewport(t, const Size(390, 844));
    final store = LearningStore(await SharedPreferences.getInstance());
    final sign = travelCatalog.signs.firstWhere((w) => w.id == 'sign:cafe');
    expect(sign.example, isEmpty);
    await t.pumpWidget(
      app(
        ReferenceSignDetail(
          word: sign,
          store: store,
          voice: _Voice(),
          onLearn: () {},
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.text('카페'), findsWidgets);
    expect(find.byKey(const ValueKey('sign-detail-audio')), findsOneWidget);
    expect(find.text('Cafe'), findsWidgets);
    expect(find.text('EXAMPLE'), findsNothing);
  });

  testWidgets('F10: a saved sign is labelled as a sign and shows its state', (
    t,
  ) async {
    viewport(t, const Size(390, 844));
    final store = LearningStore(await SharedPreferences.getInstance());
    final sign = travelCatalog.signs.firstWhere((w) => w.id == 'sign:cafe');
    await t.pumpWidget(
      app(
        ReferenceSignDetail(
          word: sign,
          store: store,
          voice: _Voice(),
          onLearn: () {},
        ),
      ),
    );
    await t.pumpAndSettle();
    final save = find.byKey(const ValueKey('sign-detail-save'));
    expect(find.bySemanticsLabel('Save sign'), findsOneWidget);
    await t.tap(save);
    await t.pumpAndSettle();
    expect(find.bySemanticsLabel('Already saved.'), findsOneWidget);
    final travel = TravelStore(store.prefs);
    expect(travel.saved.single.origin, 'sign');
    await t.pumpWidget(app(TranslationCredit.forPhrase(travel.saved.single)));
    expect(find.text('Saved from a sign'), findsOneWidget);
    travel.dispose();
  });

  Future<(CategoryLearningStore, Finder)> lessonFixture(WidgetTester t) async {
    viewport(t, const Size(390, 844));
    final prefs = await SharedPreferences.getInstance();
    final store = LearningStore(prefs);
    final reading = ReadingPositionStore(prefs);
    addTearDown(reading.dispose);
    await t.pumpWidget(
      app(
        Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              key: const ValueKey('open'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => ReferenceLesson(
                    category: travelCatalog.category('cafe')!,
                    store: store,
                    reading: reading,
                    voice: _Voice(),
                  ),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.byKey(const ValueKey('open')));
    await t.pump();
    return (reading.integrated, find.byKey(const ValueKey('lesson-step-next')));
  }

  testWidgets('F3: taps that land while the lesson slides in are ignored', (
    t,
  ) async {
    final (study, next) = await lessonFixture(t);
    await t.pump(const Duration(milliseconds: 60));
    expect(next, findsOneWidget);
    await t.tap(next, warnIfMissed: false);
    await t.pumpAndSettle();
    final card = study.cards('cafe').first;
    expect(study.partsDone('cafe', card), isEmpty);
    await t.tap(next);
    await t.pumpAndSettle();
    // One deliberate tap saves one step, never the whole card.
    expect(study.partsDone('cafe', card), hasLength(1));
    expect(study.completed('cafe'), isEmpty);
  });

  testWidgets(
    'F7: finishing a card never dead-ends; it leads back to the card list',
    (t) async {
      final (study, next) = await lessonFixture(t);
      await t.pumpAndSettle();
      final card = study.cards('cafe').first;
      for (var i = 0; i < cardParts(card).length; i++) {
        await answerCardQuiz(t);
        await t.tap(next);
        await t.pumpAndSettle();
      }
      expect(study.completed('cafe'), {card.id});
      expect(find.byKey(const ValueKey('lesson-complete')), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('lesson-finish')));
      await t.pumpAndSettle();
      expect(find.byType(ReferenceLesson), findsNothing);
      expect(find.byKey(const ValueKey('open')), findsOneWidget);
    },
  );

  test('F6: first completions are dated and count toward today', () async {
    SharedPreferences.setMockInitialValues({
      // A record written before completion dates existed.
      CategoryLearningStore.key:
          '{"version":1,"lastCategory":"cafe","categories":{"cafe":'
          '{"completed":["sign/sign:cafe"],"earned":[],'
          '"position":null,"offset":0}}}',
    });
    final prefs = await SharedPreferences.getInstance();
    final study = CategoryLearningStore(
      prefs,
      now: () => DateTime(2026, 11, 10, 9),
    );
    expect(study.saveFailed, isFalse);
    expect(study.todayCount, 0);
    final cards = study.cards('cafe');
    await study.complete('cafe', cards[1].id);
    await study.complete('cafe', cards[1].id);
    await study.complete('cafe', cards.first.id);
    expect(study.todayCount, 1);
    final next = CategoryLearningStore(
      prefs,
      now: () => DateTime(2026, 11, 11, 9),
    );
    expect(next.todayCount, 0);
    expect(next.completed('cafe'), hasLength(2));
  });

  test('F9: near-synonym signs are not distractors and wrong answers vary', () {
    // Near-synonym signs are no longer separate cards at all.
    final signs = travelCatalog.lessonSigns().map((w) => w.id).toSet();
    for (final pair in [
      ['sign:takeout', 'sign:takeaway'],
      ['sign:boarding', 'sign:platform'],
      ['sign:cashier', 'sign:checkout'],
      ['sign:restroom', 'sign:men'],
    ]) {
      expect(signs.intersection(pair.toSet()).length, lessThanOrEqualTo(1));
    }
    final questions = integratedQuestions(travelCatalog, 'transport');
    final distractors = <String>{
      for (final q in questions.where(
        (q) => q.kind == IntegratedQuestionKind.sign,
      ))
        for (final c in q.localized(q.english)!.options)
          if (c.key != q.target.key) c.word!.id,
    };
    expect(distractors.length, greaterThan(3));
  });

  testWidgets(
    'F4: a double tap on Send does not cancel the request it just sent',
    (t) async {
      viewport(t, const Size(390, 844));
      final store = LearningStore(await SharedPreferences.getInstance());
      final engine = _PendingEngine();
      final voice = ConversationVoice();
      await t.pumpWidget(
        app(ReferenceTranslator(store: store, voice: voice, engine: engine)),
      );
      await t.pumpAndSettle();
      final input = find.byKey(const ValueKey('translator-input'));
      final send = find.byKey(const ValueKey('translator-send'));
      await t.enterText(input, 'Could I have the bill, please?');
      await t.tap(send);
      await t.pump(const Duration(milliseconds: 80));
      await t.tap(send, warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 80));
      expect(engine.requests, hasLength(1));
      expect(engine.cancellations, 0);
      expect(find.text('Enter 1–1000 characters.'), findsNothing);
      await t.pump(const Duration(milliseconds: 800));
      await t.tap(send);
      await t.pump();
      expect(engine.cancellations, 1);
      await t.pumpAndSettle();
    },
  );

  testWidgets(
    'F5: repeated saves show one notice that hides itself from the tabs',
    (t) async {
      // Wide enough for the test font's notice action label.
      viewport(t, const Size(700, 844));
      final store = LearningStore(await SharedPreferences.getInstance());
      final engine = _PendingEngine();
      await t.pumpWidget(
        app(
          ReferenceTranslator(
            store: store,
            voice: ConversationVoice(),
            engine: engine,
            onShowSaved: () {},
          ),
        ),
      );
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const ValueKey('translator-input')), 'Hi');
      await t.tap(find.byKey(const ValueKey('translator-send')));
      await t.pump();
      engine.finish(0, '안녕하세요');
      await t.pumpAndSettle();
      final save = find.bySemanticsLabel('Save phrase');
      await t.ensureVisible(save);
      await t.tap(save);
      await t.pumpAndSettle();
      final saved = find.byWidgetPredicate(
        (w) => w is RButton && w.label == 'Already saved.',
      );
      await t.tap(saved);
      await t.pump();
      await t.tap(saved);
      await t.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      await t.pump(const Duration(seconds: 5));
      await t.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
      expect(TravelStore(store.prefs).saved, hasLength(1));
    },
  );

  testWidgets('a stale length warning clears once the text is edited', (
    t,
  ) async {
    viewport(t, const Size(390, 844));
    final store = LearningStore(await SharedPreferences.getInstance());
    await t.pumpWidget(
      app(
        ReferenceTranslator(
          store: store,
          voice: ConversationVoice(),
          engine: _PendingEngine(),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.tap(find.byKey(const ValueKey('translator-send')));
    await t.pumpAndSettle();
    final input = find.byKey(const ValueKey('translator-input'));
    await t.enterText(input, '   ');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    expect(find.text('Enter 1–1000 characters.'), findsOneWidget);
    await t.enterText(input, 'Hello');
    await t.pump();
    expect(find.text('Enter 1–1000 characters.'), findsNothing);
  });

  test('every catalog sign keeps its Korean and meaning available', () {
    for (final Word sign in travelCatalog.signs) {
      expect(sign.ko.trim(), isNotEmpty, reason: sign.id);
      expect(sign.en.trim(), isNotEmpty, reason: sign.id);
    }
    expect(smallIntegratedCatalog().signs, isNotEmpty);
  });
}

typedef LessonCardLike = dynamic;
