import '../content.dart';
import '../data/travel_catalog.dart';
import 'lesson_collection.dart';

/// A view over existing IDs, never a second copy of authored learning content.
class IntegratedCard {
  final String categoryId, id;
  final Word? sign;
  final List<Word> words, expressions;
  final TravelDialogue? dialogue;
  const IntegratedCard(
    this.categoryId,
    this.id, {
    this.sign,
    this.words = const [],
    this.expressions = const [],
    this.dialogue,
  });
  String get key => '$categoryId/$id';
}

/// Learning parts a card really contains, in the order the card shows them.
/// Only parts with content count, so a card may have one to three parts.
List<String> cardParts(IntegratedCard card) => [
  if (card.sign != null) 'sign',
  if (card.words.any((w) => w.ko != card.sign?.ko)) 'words',
  if (card.expressions.isNotEmpty) 'expressions',
  if (card.dialogue != null) 'dialogue',
];

List<IntegratedCard> integratedCards(TravelCatalog catalog, String category) {
  final words = catalog.wordsFor(category);
  final covered = <String>{};
  final result = <IntegratedCard>[];
  for (final sign in catalog.signsFor(category)) {
    final related = catalog
        .relatedWordsForSign(sign.id)
        .where((w) => catalog.contains(category, w.id))
        .toList();
    // Exact Korean matches cover older catalogs without an explicit link table.
    for (final word in words.where((w) => w.ko == sign.ko)) {
      if (!related.any((w) => w.id == word.id)) related.add(word);
    }
    covered.addAll(related.map((w) => w.id));
    final seen = <String>{};
    final expressions = <Word>[];
    for (final word in [sign, ...related]) {
      if (word.example.trim().isNotEmpty && seen.add(word.example.trim())) {
        expressions.add(word);
      }
    }
    result.add(
      IntegratedCard(
        category,
        'sign/${sign.id}',
        sign: sign,
        words: List.unmodifiable(related),
        expressions: List.unmodifiable(expressions),
      ),
    );
  }
  // Unlinked expressions remain available, without inventing a relationship.
  for (final word in words.where((w) => !covered.contains(w.id))) {
    result.add(
      IntegratedCard(
        category,
        'expression/${word.id}',
        words: [word],
        expressions: word.example.trim().isEmpty ? [] : [word],
      ),
    );
  }
  for (final dialogue in catalog.dialoguesFor(category)) {
    result.add(
      IntegratedCard(category, 'dialogue/${dialogue.id}', dialogue: dialogue),
    );
  }
  return List.unmodifiable(result);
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

/// Each integrated card contributes an assessable source. A vocabulary and a
/// phrase check supplement image/situation cards so all three skills are used.
List<IntegratedQuestion> integratedQuestions(
  TravelCatalog catalog,
  String category,
) {
  final cards = integratedCards(catalog, category);
  final result = <IntegratedQuestion>[];
  List<LessonCard> pool(int phase, {String section = 'expressions'}) => [
    ...lessonCards(catalog, category, phase, section: section),
    for (final c in catalog.categories.where((c) => c.id != category))
      ...lessonCards(catalog, c.id, phase, section: section),
  ];
  String? primaryLink(Word? word) => word == null || !word.isSign
      ? null
      : catalog.relatedWordsForSign(word.id).firstOrNull?.id;
  // Distractors start at a different point in the category for each target,
  // so the same two cards are not the wrong answers to every question. Signs
  // whose main linked word is the same (for example 포장 and 테이크아웃) mean
  // nearly the same thing and are never offered as each other's distractor.
  List<LessonCard> varied(LessonCard target, List<LessonCard> options) {
    final link = primaryLink(target.word);
    final usable = [
      for (final c in options)
        if (link == null || primaryLink(c.word) != link) c,
    ];
    final own = [
      for (final c in usable)
        if (c.categoryId == category) c,
    ];
    final rest = [
      for (final c in usable)
        if (c.categoryId != category) c,
    ];
    if (own.isEmpty) return rest;
    final shift = target.key.codeUnits.fold(0, (a, b) => a + b) % own.length;
    return [...own.skip(shift), ...own.take(shift), ...rest];
  }

  void add(
    String id,
    IntegratedCard card,
    IntegratedQuestionKind kind,
    LessonCard target,
    List<LessonCard> options, {
    TravelDialogue? situation,
  }) {
    final q = IntegratedQuestion(
      '$category/$id',
      card.id,
      kind,
      target,
      varied(target, options),
      situation: situation,
    );
    if (q.localized(q.english) != null) result.add(q);
  }

  for (final card in cards) {
    if (card.sign != null) {
      add(
        'sign/${card.sign!.id}',
        card,
        IntegratedQuestionKind.sign,
        LessonCard(category, 0, 'signs', word: card.sign),
        pool(0),
      );
    } else if (card.dialogue != null) {
      add(
        'situation/${card.dialogue!.id}',
        card,
        IntegratedQuestionKind.situation,
        LessonCard(category, 2, 'dialogues', dialogue: card.dialogue),
        pool(2, section: 'dialogues'),
      );
    } else if (card.words.isNotEmpty) {
      add(
        'word/${card.words.first.id}',
        card,
        IntegratedQuestionKind.word,
        LessonCard(category, 1, 'words', word: card.words.first),
        pool(1),
      );
    }
  }
  final word = catalog.wordsFor(category).firstOrNull;
  if (word != null &&
      !result.any((q) => q.kind == IntegratedQuestionKind.word)) {
    final card = cards.firstWhere((c) => c.words.any((w) => w.id == word.id));
    add(
      'word/${word.id}',
      card,
      IntegratedQuestionKind.word,
      LessonCard(category, 1, 'words', word: word),
      pool(1),
    );
  }
  final phrase = catalog.sentencesFor(category).firstOrNull;
  if (phrase != null) {
    final card = cards.firstWhere(
      (c) => c.expressions.any((w) => w.example == phrase.example),
    );
    add(
      'phrase/${phrase.id}',
      card,
      IntegratedQuestionKind.phrase,
      LessonCard(category, 2, 'expressions', word: phrase),
      pool(2),
    );
  }
  // Only dialogues with an actual authored traveler expression can ask this.
  for (final card in cards.where((c) => c.dialogue != null)) {
    final line = card.dialogue!.lines
        .where((l) => l.speaker == 'Traveler' && l.wordId != null)
        .firstOrNull;
    final expression = catalog.word(line?.wordId ?? '');
    if (expression == null || expression.example.isEmpty) continue;
    add(
      'expression/${card.dialogue!.id}',
      card,
      IntegratedQuestionKind.expressionForSituation,
      LessonCard(category, 2, 'expressions', word: expression),
      pool(2),
      situation: card.dialogue,
    );
    break;
  }
  return List.unmodifiable(result);
}
