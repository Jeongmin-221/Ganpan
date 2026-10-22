import '../models/learning.dart' show choiceId;
import '../models/learning_identity.dart';
import '../content.dart';
import '../data/signs.dart';

enum ExerciseType { sign, word, listening, sentence, mixed }

enum StageStatus { locked, available, inProgress, completed }

class LearningField {
  final String id, name, description;
  final List<String> cardIds;
  const LearningField(this.id, this.name, this.description, this.cardIds);
  List<Word> get cards =>
      cardIds.map((id) => allContent.firstWhere((w) => w.id == id)).toList();
}

final allContent = [...signCards, ...words];
const learningFields = [
  LearningField('food', 'Food & Cafe', 'Order a little Korean, every day.', [
    'sign:coffee',
    'sign:takeaway',
    'sign:gimbap',
    'sign:menu',
    'coffee',
    'takeaway',
    'gimbap',
    'menu',
    'water',
  ]),
  LearningField('transport', 'Transportation', 'Find your way around Korea.', [
    'sign:exit',
    'sign:parking',
    'exit',
    'parking',
    'subway',
    'ticket',
  ]),
  LearningField(
    'shopping',
    'Shopping',
    'Read the signs and pay with confidence.',
    ['sign:open', 'sign:checkout', 'open', 'checkout', 'price'],
  ),
  LearningField(
    'places',
    'Everyday Places',
    'Recognize useful places nearby.',
    ['sign:pharmacy', 'sign:store', 'pharmacy', 'store'],
  ),
  LearningField(
    'travel',
    'Travel & Accommodation',
    'Explore, check in and settle in.',
    [
      'reservation',
      'room',
      'luggage',
      'key',
      'entrance',
      'photo',
      'museum',
      'map',
    ],
  ),
  LearningField(
    'daily',
    'Daily Expressions',
    'Small phrases for everyday connections.',
    ['hello', 'thanks', 'sorry', 'restroom'],
  ),
];

class Exercise {
  final String id, cardId, prompt, answer;
  final ExerciseType type;
  final List<String> options;
  const Exercise({
    required this.id,
    required this.cardId,
    required this.type,
    required this.prompt,
    required this.answer,
    required this.options,
  });
  String get answerId => cardId;
  String optionId(String source) => choiceId(
    card,
    source,
    korean: type == ExerciseType.sentence,
    pool: allContent,
  );
  Word get card => allContent.firstWhere((w) => w.id == cardId);
}

class LearningStage {
  final String id, fieldId, name, description;
  final ExerciseType type;
  final int order;
  final String? prerequisite;
  final List<Exercise> questions;
  final int passPercent;
  const LearningStage({
    required this.id,
    required this.fieldId,
    required this.name,
    required this.description,
    required this.type,
    required this.order,
    required this.prerequisite,
    required this.questions,
    this.passPercent = 80,
  });
}

// Curated cloze prompts: the inserted expression reproduces an existing example.
// Only these unambiguous sentences are used; inflected stems are not guessed.
const cloze = <String, String>{
  'sign:coffee': '___ 한 잔 주세요.',
  'sign:gimbap': '___ 하나 주세요.',
  'sign:exit': '___가 어디예요?',
  'ticket': '___ 한 장 주세요.',
  'sign:open': '지금 ___이에요.',
  'sign:checkout': '___해 주세요.',
  'sign:pharmacy': '근처에 ___이 있어요?',
  'sign:store': '___에 가요.',
  'luggage': '___을 맡길 수 있을까요?',
  'key': '___를 잃어버렸어요.',
  'hello': '___.',
  'thanks': '___.',
  'sorry': '___.',
  'restroom': '___이 어디예요?',
};
List<Word> uniqueWords(Iterable<Word> source) {
  final seen = <String>{};
  return source.where((w) => seen.add(learningIdentity(w.id))).toList();
}

List<String> choices(Word word, {bool korean = false}) {
  String text(Word w) => korean ? w.ko : w.en;
  final answer = text(word);
  final pool = uniqueWords(allContent)
      .where((w) => w.ko != word.ko && text(w) != answer)
      .map(text)
      .toSet()
      .take(3)
      .toList();
  final result = [...pool, answer];
  // Stable rotation makes answer positions varied and survives app restarts.
  final shift = word.id.codeUnits.fold(0, (a, b) => a + b) % result.length;
  return [...result.skip(shift), ...result.take(shift)];
}

List<LearningStage> stagesFor(String fieldId) {
  final field = learningFields.firstWhere((f) => f.id == fieldId);
  final cards = uniqueWords(field.cards);
  final kinds = [
    if (cards.any((w) => w.isSign)) ExerciseType.sign,
    ExerciseType.word,
    ExerciseType.listening,
    ExerciseType.sentence,
    ExerciseType.mixed,
  ];
  final stages = <LearningStage>[];
  List<Exercise> make(ExerciseType type) {
    final pool = type == ExerciseType.sign
        ? cards.where((w) => w.isSign)
        : type == ExerciseType.sentence
        ? cards.where((w) => cloze.containsKey(w.id))
        : cards;
    return pool
        .map(
          (w) => Exercise(
            id: '${type.name}:${w.id}',
            cardId: w.id,
            type: type,
            prompt: switch (type) {
              ExerciseType.sign => 'What does this sign word mean? → ${w.ko}',
              ExerciseType.word => 'Learn this word, then check its meaning.',
              ExerciseType.listening =>
                'Listen. Which English meaning matches?',
              ExerciseType.sentence => '${w.translation}\n${cloze[w.id]}',
              ExerciseType.mixed => '',
            },
            answer: type == ExerciseType.sentence ? w.ko : w.en,
            options: choices(w, korean: type == ExerciseType.sentence),
          ),
        )
        .toList();
  }

  for (final type in kinds) {
    final q = type == ExerciseType.mixed
        ? [for (final previous in stages) ...previous.questions.take(2)]
        : make(type);
    if (q.isEmpty) continue;
    final name = switch (type) {
      ExerciseType.sign => 'Read the signs',
      ExerciseType.word => 'Build your words',
      ExerciseType.listening => 'Listen closely',
      ExerciseType.sentence => 'Complete the phrase',
      ExerciseType.mixed => 'Field checkpoint',
    };
    stages.add(
      LearningStage(
        id: '$fieldId:${type.name}',
        fieldId: fieldId,
        name: name,
        description: '${q.length} questions · 80% to pass',
        type: type,
        order: stages.length + 1,
        prerequisite: stages.isEmpty ? null : stages.last.id,
        questions: q,
      ),
    );
  }
  return stages;
}

final curriculum = [for (final field in learningFields) ...stagesFor(field.id)];
LearningStage stageById(String id) => curriculum.firstWhere((s) => s.id == id);
