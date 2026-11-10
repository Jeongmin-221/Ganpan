import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/data/sign_curriculum.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/l10n/content_catalog.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/reading/category_learning_store.dart';
import 'package:ganpan/reading/integrated_cards.dart';
import 'package:ganpan/reading/reading_position.dart';
import 'package:ganpan/reference/reference_lesson.dart';
import 'package:ganpan/voice_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Voice extends VoiceService {
  @override
  Future<void> say(String text) async {}
  @override
  Future<void> stop() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final catalog = travelCatalog;
  final cards = [
    for (final c in catalog.categories) ...integratedCards(catalog, c.id),
  ];

  test('all 38 cards have exactly one resolvable check question as step 4', () {
    expect(cards, hasLength(38));
    expect(
      cardQuizzes.keys.toSet(),
      signCurriculum.map((l) => l.signId).toSet(),
    );
    for (final card in cards) {
      final quiz = card.quiz;
      expect(quiz, isNotNull, reason: card.key);
      expect(cardParts(card), ['sign', 'words', 'dialogue', 'quiz']);
      expect(quiz!.choices, hasLength(3), reason: card.key);
      expect(quiz.choices.map((c) => c.id).toSet(), hasLength(3));
      expect(quiz.choices.where((c) => quiz.correct(c.id)), hasLength(1));
    }
  });

  test('questions only ask what the card taught', () {
    for (final card in cards) {
      final quiz = card.quiz!;
      switch (quiz.kind) {
        case QuizKind.sign:
          // Only on cards whose readable photo the question shows.
          expect(quiz.answerId, card.sign!.id, reason: card.key);
          expect(testPhoto(card), isNotNull, reason: card.key);
          for (final c in quiz.choices) {
            expect(catalog.lessonSigns().map((w) => w.id), contains(c.id));
          }
        case QuizKind.word:
          expect(card.words.map((w) => w.id), contains(quiz.answerId));
          expect(quiz.subject!.id, quiz.answerId);
        case QuizKind.reply:
          final lines = card.dialogue!.lines;
          final at = lines.indexWhere((l) => l.id == quiz.prompt!.id);
          expect(at, greaterThanOrEqualTo(0), reason: card.key);
          expect(quiz.prompt!.speaker, isNot('Traveler'));
          expect(lines[at + 1].id, quiz.answerId, reason: card.key);
          for (final c in quiz.choices) {
            expect(c.line!.speaker, 'Traveler', reason: c.id);
          }
      }
    }
    final kinds = cards.map((c) => c.quiz!.kind).toList();
    for (final k in QuizKind.values) {
      expect(kinds.where((x) => x == k).length, greaterThanOrEqualTo(6));
    }
  });

  test(
    'choices never collide or overlap in any of the six languages',
    () async {
      for (final locale in uiLocales) {
        final l = await AppLocalizations.delegate.load(locale);
        for (final card in cards) {
          final quiz = card.quiz!;
          final labels = [
            for (final c in quiz.choices)
              c.line != null
                  ? catalog.lineText(c.line!)
                  : translateKey(l, contentMessageKeys[c.id]!['meaning']!),
          ];
          expect(labels.every((s) => s.trim().isNotEmpty), true);
          expect(
            labels.map((s) => s.trim().toLowerCase()).toSet(),
            hasLength(3),
            reason: '${card.key} $locale $labels',
          );
        }
      }
      // Known overlap from the earlier audit: never offer 남자/여자 for 화장실.
      final restroom = cards.firstWhere((c) => c.sign!.id == 'sign:restroom');
      expect(
        restroom.quiz!.choices.map((c) => c.id),
        isNot(anyElement(anyOf('sign:men', 'sign:women'))),
      );
    },
  );

  test(
    'older records: completed cards stay complete, 3-step progress resumes',
    () async {
      final stored = jsonEncode({
        'version': 1,
        'categories': {
          'cafe': {
            'completed': ['sign/sign:cafe'],
            'earned': ['sign/sign:cafe'],
            'parts': {
              'sign/sign:order-counter': ['sign', 'words'],
              // Saved before this version could only reach 3 steps.
              'sign/sign:pickup': ['sign', 'words', 'dialogue'],
            },
            'position': null,
            'offset': 0,
          },
        },
      });
      SharedPreferences.setMockInitialValues({
        CategoryLearningStore.key: stored,
      });
      final prefs = await SharedPreferences.getInstance();
      for (var round = 0; round < 2; round++) {
        final study = CategoryLearningStore(prefs);
        final byId = {for (final c in study.cards('cafe')) c.id: c};
        expect(study.saveFailed, false);
        expect(study.completed('cafe'), contains('sign/sign:cafe'));
        expect(study.partsDone('cafe', byId['sign/sign:cafe']!), hasLength(4));
        expect(study.partsDone('cafe', byId['sign/sign:order-counter']!), {
          'sign',
          'words',
        });
        // Three saved steps are three of four, not a finished card.
        expect(study.completed('cafe'), isNot(contains('sign/sign:pickup')));
        expect(
          study.partsDone('cafe', byId['sign/sign:pickup']!),
          hasLength(3),
        );
        study.dispose();
      }
      final study = CategoryLearningStore(prefs);
      expect(
        await study.completePart('cafe', 'sign/sign:pickup', 'quiz'),
        true,
      );
      expect(study.completed('cafe'), contains('sign/sign:pickup'));
      study.dispose();
    },
  );

  testWidgets(
    'answering: choose, check, retry after wrong, reveal, then Next completes',
    (t) async {
      t.view.physicalSize = const Size(360, 780);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({});
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('flutter_tts'),
            (c) async => c.method == 'getVoices' ? [] : 1,
          );
      final prefs = await SharedPreferences.getInstance();
      final store = LearningStore(prefs);
      final reading = ReadingPositionStore(prefs);
      addTearDown(reading.dispose);
      final study = reading.integrated;
      final card = study.cards('cafe').first;
      for (final part in ['sign', 'words', 'dialogue']) {
        expect(await study.completePart('cafe', card.id, part), true);
      }
      await t.pumpWidget(
        MaterialApp(
          locale: const Locale('ko', 'KR'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ReferenceLesson(
            category: catalog.category('cafe')!,
            store: store,
            voice: _Voice(),
            reading: reading,
            initialCardId: card.id,
            study: study,
          ),
        ),
      );
      await t.pumpAndSettle();
      Finder key(String k) => find.byKey(ValueKey(k));
      Future<void> tap(Finder f) async {
        await t.ensureVisible(f);
        await t.pumpAndSettle();
        await t.tap(f);
        await t.pumpAndSettle();
      }

      // Resumes at step 4; Next and Check stay disabled until answered.
      expect(key('lesson-step-quiz'), findsOneWidget);
      expect(find.text('4/4단계 · 확인 문제'), findsOneWidget);
      expect(find.text("'디카페인'의 뜻은 무엇일까요?"), findsOneWidget);
      await tap(key('lesson-step-next'));
      expect(study.completed('cafe'), isEmpty);
      await tap(key('quiz-check'));
      expect(key('quiz-feedback-wrong'), findsNothing);

      final quiz = card.quiz!;
      final wrong = quiz.choices.where((c) => !quiz.correct(c.id)).toList();
      // Wrong twice: hint, then the answer is marked; nothing is saved.
      for (final w in wrong) {
        await tap(key('quiz-choice-${w.id}'));
        await tap(key('quiz-check'));
        await tap(key('quiz-check')); // repeated tap: no second evaluation
        expect(key('quiz-feedback-wrong'), findsOneWidget);
        expect(study.completed('cafe'), isEmpty);
      }
      expect(find.textContaining('정답을 표시했어요'), findsOneWidget);
      await tap(key('lesson-step-next'));
      expect(study.completed('cafe'), isEmpty);

      await tap(key('quiz-choice-${quiz.answerId}'));
      await tap(key('quiz-check'));
      expect(key('quiz-feedback-correct'), findsOneWidget);
      expect(find.text('정답이에요!'), findsOneWidget);
      // Choices are locked once solved.
      await tap(key('quiz-choice-${wrong.first.id}'));
      expect(key('quiz-feedback-correct'), findsOneWidget);
      expect(study.completed('cafe'), isEmpty);
      await tap(key('lesson-step-next'));
      expect(key('lesson-complete'), findsOneWidget);
      expect(study.completed('cafe'), {card.id});
      expect(study.partsDone('cafe', card), hasLength(4));
      expect(t.takeException(), isNull);

      // Restart restores the completed card; the category test is unchanged.
      final again = CategoryLearningStore(prefs);
      expect(again.completed('cafe'), {card.id});
      expect(
        again.questions('cafe'),
        hasLength(study.questions('cafe').length),
      );
      again.dispose();
    },
  );
}
