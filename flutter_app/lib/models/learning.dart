import '../content.dart';
import '../data/signs.dart';

List<Word> get allCards => [...signCards, ...words];
Word? cardFor(String id) {
  for (final c in allCards) {
    if (c.id == id) return c;
  }
  return null;
}

enum LearningStatus {
  unlearned,
  known,
  reviewNeeded,
  scheduled,
  reviewCompleted,
}

class CardProgress {
  final LearningStatus status;
  final int stage;
  final DateTime? due;
  final DateTime updated;
  final int reviewCount;
  const CardProgress({
    required this.status,
    this.stage = -1,
    this.due,
    required this.updated,
    this.reviewCount = 0,
  });
  Map<String, dynamic> toJson() => {
    'status': status.name,
    'stage': stage,
    'due': due?.toIso8601String(),
    'updated': updated.toIso8601String(),
    'reviewCount': reviewCount,
  };
  factory CardProgress.fromJson(Map<String, dynamic> j) {
    final stage = j['stage'] as int;
    if (stage < -1 || stage > 4) throw const FormatException('Invalid stage');
    return CardProgress(
      status: LearningStatus.values.byName(j['status'] as String),
      stage: stage,
      due: j['due'] == null ? null : DateTime.parse(j['due'] as String),
      updated: DateTime.parse(j['updated'] as String),
      reviewCount: j['reviewCount'] as int? ?? 0,
    );
  }
}

class StudySession {
  final String id, title, mode;
  final List<String> ids;
  int index;
  final List<Map<String, dynamic>> results;
  bool get completed => index >= ids.length;
  StudySession({
    required this.id,
    required this.title,
    required this.ids,
    this.mode = 'learn',
    this.index = 0,
    List<Map<String, dynamic>>? results,
  }) : results = results ?? [];
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'ids': ids,
    'mode': mode,
    'index': index,
    'results': results,
  };
  factory StudySession.fromJson(Map<String, dynamic> j) {
    final ids = List<String>.from(j['ids'] as List);
    final index = j['index'] as int;
    if (ids.isEmpty ||
        ids.toSet().length != ids.length ||
        ids.any((id) => cardFor(id) == null) ||
        index < 0 ||
        index > ids.length) {
      throw const FormatException('Invalid session');
    }
    final results = (j['results'] as List)
        .map((r) => Map<String, dynamic>.from(r as Map))
        .toList();
    if (results.length != index) {
      throw const FormatException('Session result mismatch');
    }
    return StudySession(
      id: j['id'] as String,
      title: j['title'] as String,
      ids: ids,
      mode: j['mode'] as String,
      index: index,
      results: results,
    );
  }
}

class QuizSession {
  final String id, title;
  final List<String> ids;
  final List<List<String>> options;
  final List<String?> answers;
  final List<String?> answerDates;
  int index;
  bool completed;
  QuizSession({
    required this.id,
    required this.title,
    required this.ids,
    required this.options,
    List<String?>? answers,
    List<String?>? answerDates,
    this.index = 0,
    this.completed = false,
  }) : answers = answers ?? List.filled(ids.length, null),
       answerDates = answerDates ?? List.filled(ids.length, null);
  String optionId(int i, String source) => choiceId(cardFor(ids[i])!, source);
  bool isCorrectAt(int i) =>
      answers[i] != null && optionId(i, answers[i]!) == ids[i];
  List<String?> get answerIds => List.generate(
    ids.length,
    (i) => answers[i] == null ? null : optionId(i, answers[i]!),
  );
  int get correct => List.generate(
    ids.length,
    (i) => isCorrectAt(i) ? 1 : 0,
  ).fold(0, (a, b) => a + b);
  List<String> get missed => List.generate(ids.length, (i) => i)
      .where((i) => answers[i] != null && !isCorrectAt(i))
      .map((i) => ids[i])
      .toList();
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'ids': ids,
    'options': options,
    'answers': answers,
    'answerDates': answerDates,
    'answerIds': answerIds,
    'index': index,
    'completed': completed,
  };
  factory QuizSession.fromJson(Map<String, dynamic> j) {
    final ids = List<String>.from(j['ids'] as List);
    final options = (j['options'] as List)
        .map((o) => List<String>.from(o as List))
        .toList();
    final answers = List<String?>.from(j['answers'] as List);
    final dates = j['answerDates'] == null
        ? List<String?>.filled(ids.length, null)
        : List<String?>.from(j['answerDates'] as List);
    if (dates.length != ids.length) {
      throw const FormatException('Invalid answer dates');
    }
    for (final date in dates.whereType<String>()) {
      DateTime.parse(date);
    }
    final index = j['index'] as int;
    if (ids.isEmpty ||
        ids.toSet().length != ids.length ||
        ids.any((id) => cardFor(id) == null) ||
        options.length != ids.length ||
        answers.length != ids.length ||
        index < 0 ||
        index >= ids.length) {
      throw const FormatException('Invalid quiz');
    }
    for (var i = 0; i < ids.length; i++) {
      if (options[i].length < 2 ||
          options[i].toSet().length != options[i].length ||
          !options[i].contains(cardFor(ids[i])!.en) ||
          (answers[i] != null && !options[i].contains(answers[i]))) {
        throw const FormatException('Invalid choices');
      }
    }
    final result = QuizSession(
      id: j['id'] as String,
      title: j['title'] as String,
      ids: ids,
      options: options,
      answers: answers,
      answerDates: dates,
      index: index,
      completed: j['completed'] as bool,
    );
    if (j['answerIds'] != null) {
      final stored = List<String?>.from(j['answerIds'] as List);
      final derived = result.answerIds;
      if (stored.length != derived.length ||
          List.generate(
            derived.length,
            (i) => i,
          ).any((i) => stored[i] != derived[i])) {
        throw const FormatException('Invalid answer IDs');
      }
    }
    return result;
  }
}

// Canonical legacy labels are decoded only at the storage boundary. Judgments use
// stable content IDs; localized labels are never accepted as answer identifiers.
String choiceId(
  Word target,
  String source, {
  bool korean = false,
  List<Word>? pool,
}) {
  if (source == (korean ? target.ko : target.en) || source == target.id) {
    return target.id;
  }
  for (final word in pool ?? allCards) {
    if ((korean ? word.ko : word.en) == source || word.id == source) {
      return word.id;
    }
  }
  throw ArgumentError.value(source, 'source', 'Unknown content choice');
}
