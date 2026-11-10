import '../content.dart';
import '../data/card_photo.dart';
import '../data/sign_curriculum.dart';
import '../data/travel_catalog.dart';
import 'lesson_collection.dart';

/// A view over existing IDs, never a second copy of authored learning content.
/// Every learning card is a sign card: the sign, the words used at that place
/// and one short conversation there (see [signCurriculum]).
class IntegratedCard {
  final String categoryId, id;
  final Word? sign;
  final List<Word> words, expressions;
  final TravelDialogue? dialogue;
  final PhotoReview photoReview;
  final MiniQuiz? quiz;
  const IntegratedCard(
    this.categoryId,
    this.id, {
    this.sign,
    this.words = const [],
    this.expressions = const [],
    this.dialogue,
    this.photoReview = PhotoReview.verified,
    this.quiz,
  });
  String get key => '$categoryId/$id';
}

/// One choice of a card's check question: a sign or word (shown by its
/// meaning) or a dialogue line (shown in Korean). [id] decides the answer.
class QuizChoice {
  final String id;
  final Word? word;
  final DialogueLine? line;
  const QuizChoice(this.id, {this.word, this.line});
}

/// A card's check question with its content resolved from the catalog.
class MiniQuiz {
  final QuizKind kind;
  final String answerId;

  /// The word asked about ([QuizKind.word]) or the line the other person
  /// says ([QuizKind.reply]); the sign itself for [QuizKind.sign].
  final Word? subject;
  final DialogueLine? prompt;

  /// In display order: shuffled once per card, the same on every visit.
  final List<QuizChoice> choices;
  const MiniQuiz(
    this.kind,
    this.answerId,
    this.choices, {
    this.subject,
    this.prompt,
  });
  bool correct(String id) => id == answerId;
}

DialogueLine? _lineById(TravelCatalog catalog, String id) => catalog.dialogues
    .expand((d) => d.lines)
    .where((l) => l.id == id)
    .firstOrNull;

/// Resolves [quiz] for the card at [key]; null if any ID is unknown, so a
/// broken question can never block a card.
MiniQuiz? resolveQuiz(
  TravelCatalog catalog,
  String category,
  String key,
  CardQuiz? quiz,
) {
  if (quiz == null) return null;
  QuizChoice? choice(String id) => switch (quiz.kind) {
    QuizKind.sign => switch (catalog.signs
        .where((s) => s.id == id)
        .firstOrNull) {
      final Word w => QuizChoice(id, word: w),
      null => null,
    },
    QuizKind.word => switch (catalog.word(id)) {
      final Word w => QuizChoice(id, word: w),
      null => null,
    },
    QuizKind.reply => switch (_lineById(catalog, id)) {
      final DialogueLine l => QuizChoice(id, line: l),
      null => null,
    },
  };
  final choices = [for (final id in quiz.choices) choice(id)];
  if (choices.any((c) => c == null)) return null;
  final prompt = quiz.prompt == null ? null : _lineById(catalog, quiz.prompt!);
  if (quiz.kind == QuizKind.reply && prompt == null) return null;
  final shift = key.codeUnits.fold(0, (a, b) => a + b) % choices.length;
  final ordered = [...choices.skip(shift), ...choices.take(shift)];
  return MiniQuiz(
    quiz.kind,
    quiz.answer,
    List.unmodifiable(ordered.cast<QuizChoice>()),
    subject: choices.first!.word,
    prompt: prompt,
  );
}

/// The practice illustration of a card's sign, used when no readable photo
/// of the sign exists yet.
Word? cardImage(TravelCatalog catalog, IntegratedCard card) =>
    card.sign?.image == null ? null : card.sign;

/// The card's photo, only when the sign's Korean can be read in it.
/// Photos marked [PhotoReview.replace] are never shown as the sign.
CardPhoto? cardPhoto(IntegratedCard card) {
  if (card.photoReview == PhotoReview.replace) return null;
  final id = card.sign?.id;
  return signLessonPhotoOverrides[id] ?? cardPhotoFor([card.id, ?id]);
}

/// The lesson photo of a sign that is a learning card, if readable.
CardPhoto? signLessonPhoto(String signId) {
  final lesson = signLessonFor(signId);
  if (lesson == null || lesson.photo == PhotoReview.replace) return null;
  return signLessonPhotoOverrides[signId] ??
      cardPhotoFor([lesson.cardId, signId]);
}

/// The photo a test question may show: clearly readable photos only.
CardPhoto? testPhoto(IntegratedCard card) =>
    card.photoReview == PhotoReview.verified ? cardPhoto(card) : null;

String _plain(String text) => text.replaceAll(RegExp(r'[\s.,!?。？！]'), '');

/// One card's mini lesson: the sign, its related words, a conversation.
class CardLesson {
  final Word? core;
  final List<Word> words, sentences;
  final TravelDialogue? dialogue;
  final MiniQuiz? quiz;
  const CardLesson({
    this.core,
    this.words = const [],
    this.sentences = const [],
    this.dialogue,
    this.quiz,
  });

  /// Steps in order: sign → words → conversation → check question. Only
  /// steps with content exist. Names match the stored learning parts; the
  /// 'quiz' part is saved only after a correct answer and completes the card.
  List<String> get parts {
    final sign = core?.isSign ?? false;
    return [
      if (sign) 'sign',
      if ((!sign && core != null) || (sign && words.isNotEmpty)) 'words',
      if (sentences.isNotEmpty) 'expressions',
      if (dialogue != null) 'dialogue',
      if (quiz != null) 'quiz',
    ];
  }
}

CardLesson cardLesson(IntegratedCard card) {
  final core = card.sign ?? card.words.firstOrNull;
  if (core == null) return CardLesson(dialogue: card.dialogue, quiz: card.quiz);
  final words = [
    for (final w in card.words)
      if (w.id != core.id && _plain(w.ko) != _plain(core.ko)) w,
  ].take(4).toList();
  return CardLesson(
    core: core,
    words: words,
    dialogue: card.dialogue,
    quiz: card.quiz,
  );
}

/// Learning parts (mini lesson steps) a card really contains.
List<String> cardParts(IntegratedCard card) => cardLesson(card).parts;

List<IntegratedCard> integratedCards(TravelCatalog catalog, String category) =>
    List.unmodifiable([
      for (final lesson in catalog.lessonsFor(category))
        if (catalog.sign(category, lesson.signId) case final Word sign)
          IntegratedCard(
            category,
            lesson.cardId,
            sign: sign,
            words: List.unmodifiable([
              for (final id in lesson.words) ?catalog.word(id),
            ]),
            dialogue: catalog.dialogue(lesson.dialogueId),
            photoReview: lesson.photo,
            quiz: resolveQuiz(catalog, category, lesson.key, lesson.quiz),
          ),
    ]);

/// Browsing a sign resolves the very same curriculum card as its lesson.
/// A retired sign is deliberately not substituted with another card.
IntegratedCard? integratedSignCard(TravelCatalog catalog, String signId) {
  final lesson = catalog.curriculum
      .where((lesson) => lesson.signId == signId)
      .firstOrNull;
  if (lesson == null) return null;
  return integratedCards(
    catalog,
    lesson.category,
  ).where((card) => card.id == lesson.cardId).firstOrNull;
}

enum IntegratedQuestionKind {
  sign,
  word,
  phrase,
  situation,
  expressionForSituation,
}

class IntegratedQuestion {
  final String id, cardId;
  final IntegratedQuestionKind kind;
  final LessonCard target;
  final List<LessonCard> pool;
  final TravelDialogue? situation;
  const IntegratedQuestion(
    this.id,
    this.cardId,
    this.kind,
    this.target,
    this.pool, {
    this.situation,
  });
  bool correct(String answer) => target.key == answer;
  bool accepts(String answer) =>
      target.key == answer || pool.any((c) => c.key == answer);
  String english(LessonCard c) =>
      kind == IntegratedQuestionKind.expressionForSituation
      ? c.word!.example
      : c.dialogue?.title ?? (c.phase == 2 ? c.word!.translation : c.word!.en);
  LessonQuestion? localized(String Function(LessonCard) label) =>
      LessonQuestion.create(target, pool, label);
}

/// Words taught in each card's second step, at most one card per word.
const _wordQuestionsPerCategory = 3;

/// The category test only asks what its cards teach: what each sign means,
/// which conversation is which, and a few of the category's words.
/// Choices come from other cards' learned content in the same category
/// first, so every wrong answer is a real, different expression.
List<IntegratedQuestion> integratedQuestions(
  TravelCatalog catalog,
  String category,
) {
  final cards = integratedCards(catalog, category);
  final others = [
    for (final c in catalog.categories)
      if (c.id != category) ...integratedCards(catalog, c.id),
  ];
  final result = <IntegratedQuestion>[];

  List<LessonCard> rotate(LessonCard target, List<LessonCard> own) {
    if (own.isEmpty) return own;
    final shift = target.key.codeUnits.fold(0, (a, b) => a + b) % own.length;
    return [...own.skip(shift), ...own.take(shift)];
  }

  List<LessonCard> signs(Iterable<IntegratedCard> list, String cat) => [
    for (final c in list) LessonCard(cat, 0, 'signs', word: c.sign),
  ];
  List<LessonCard> dialogues(Iterable<IntegratedCard> list, String cat) => [
    for (final c in list)
      if (c.dialogue != null)
        LessonCard(cat, 2, 'dialogues', dialogue: c.dialogue),
  ];
  List<LessonCard> words(Iterable<IntegratedCard> list, String cat) => [
    for (final c in list)
      for (final w in cardLesson(c).words) LessonCard(cat, 1, 'words', word: w),
  ];
  List<LessonCard> pool(
    LessonCard target,
    List<LessonCard> Function(Iterable<IntegratedCard>, String) of,
  ) => [
    ...rotate(target, of(cards, category)),
    for (final c in others) ...of([c], c.categoryId),
  ];

  void add(
    String id,
    IntegratedCard card,
    IntegratedQuestionKind kind,
    LessonCard target,
    List<LessonCard> options,
  ) {
    final q = IntegratedQuestion(
      '$category/$id',
      card.id,
      kind,
      target,
      options,
      situation: null,
    );
    if (q.localized(q.english) != null) result.add(q);
  }

  for (final card in cards) {
    final target = LessonCard(category, 0, 'signs', word: card.sign);
    add(
      'sign/${card.sign!.id}',
      card,
      IntegratedQuestionKind.sign,
      target,
      pool(target, signs),
    );
  }
  for (final card in cards) {
    if (card.dialogue == null) continue;
    final target = LessonCard(
      category,
      2,
      'dialogues',
      dialogue: card.dialogue,
    );
    add(
      'situation/${card.dialogue!.id}',
      card,
      IntegratedQuestionKind.situation,
      target,
      pool(target, dialogues),
    );
  }
  // A few taught words: the first word of different cards, so no card
  // dominates and no word is asked twice.
  final asked = <String>{};
  for (final card in cards) {
    if (asked.length >= _wordQuestionsPerCategory) break;
    final word = cardLesson(card).words
        .where((w) => !asked.contains(w.id))
        .firstOrNull;
    if (word == null) continue;
    asked.add(word.id);
    final target = LessonCard(category, 1, 'words', word: word);
    add(
      'word/${word.id}',
      card,
      IntegratedQuestionKind.word,
      target,
      pool(target, words),
    );
  }
  return List.unmodifiable(result);
}
