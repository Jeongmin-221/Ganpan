import 'dart:math';

import '../content.dart';

enum TravelExerciseType { meaning, listening, expression }

class TravelExercise {
  final Word word;
  final TravelExerciseType type;
  late final String answer = type == TravelExerciseType.expression
      ? word.example
      : word.en;
  late final List<String> options;
  late final List<Word> choices;
  String get answerId => word.id;
  String optionId(String source) {
    if (source == answer || source == word.id) return word.id;
    return choices
        .firstWhere(
          (w) =>
              (type == TravelExerciseType.expression ? w.example : w.en) ==
                  source ||
              w.id == source,
        )
        .id;
  }

  TravelExercise(this.word, this.type, List<Word> pool) {
    choices = [...pool, ...words];
    // Reuse the existing meaning-question generator, deduplicating translated
    // expressions which may share a meaning with a built-in travel word.
    final random = Random(word.id.codeUnits.fold<int>(0, (a, b) => a + b));
    final source = type == TravelExerciseType.expression
        ? pool.map((w) => w.example).where((s) => s.isNotEmpty).toList()
        : Question(word, random).options;
    options = [answer, ...source.where((s) => s != answer).toSet().take(3)]
      ..shuffle(random);
  }
}
