import '../content.dart';
import '../travel/travel_store.dart';
import 'sign_curriculum.dart';
import 'signs.dart';
import 'expanded_content.dart';
import 'expanded_dialogues.dart';

/// Stable IDs belong to navigation, never to translated labels or legacy fields.
/// The old datasets and their IDs remain unchanged for persisted learning records.
class TravelCategory {
  final String id, name, description;
  const TravelCategory(this.id, this.name, this.description);
}

const travelCategories = [
  TravelCategory(
    'restaurant',
    'Restaurant',
    'Order food and understand the menu.',
  ),
  TravelCategory('cafe', 'Cafe', 'Take a coffee break.'),
  TravelCategory(
    'transport',
    'Transport',
    'Use public transport and find an exit.',
  ),
  TravelCategory('shopping', 'Shopping', 'Find shops and pay for essentials.'),
  TravelCategory('stay', 'Stay', 'Check in and ask about your room.'),
  TravelCategory(
    'directions',
    'Directions',
    'Find entrances, exits and nearby places.',
  ),
  TravelCategory(
    'sightseeing',
    'Sightseeing',
    'Explore and ask before taking photos.',
  ),
  TravelCategory('everyday', 'Everyday', 'Greet people and ask for help.'),
];

// Many-to-many references; a shared expression is never copied into new Word data.
const legacyTravelMemberships = <String, List<String>>{
  'coffee': ['cafe'],
  'takeaway': ['restaurant', 'cafe'],
  'gimbap': ['restaurant'],
  'menu': ['restaurant', 'cafe'],
  'water': ['restaurant', 'cafe'],
  'exit': ['transport', 'directions'],
  'parking': ['transport', 'directions'],
  'subway': ['transport', 'directions'],
  'ticket': ['transport'],
  'reservation': ['stay'],
  'room': ['stay'],
  'luggage': ['stay'],
  'key': ['stay'],
  'pharmacy': ['shopping', 'directions'],
  'open': ['shopping', 'restaurant', 'cafe'],
  'store': ['shopping', 'directions'],
  'checkout': ['shopping', 'restaurant', 'cafe'],
  'price': ['shopping', 'restaurant', 'cafe'],
  'entrance': ['directions', 'sightseeing'],
  'photo': ['sightseeing'],
  'museum': ['sightseeing', 'directions'],
  'map': ['directions', 'sightseeing'],
  'hello': ['everyday'],
  'thanks': ['everyday'],
  'sorry': ['everyday'],
  'restroom': ['everyday', 'directions'],
  'travel:help': ['everyday'],
  'travel:slowly': ['everyday'],
  'travel:card': ['shopping'],
  'travel:airport': ['transport'],
  'sign:coffee': ['cafe'],
  'sign:takeaway': ['restaurant', 'cafe'],
  'sign:gimbap': ['restaurant'],
  'sign:menu': ['restaurant', 'cafe'],
  'sign:pharmacy': ['shopping', 'directions'],
  'sign:open': ['shopping', 'restaurant', 'cafe'],
  'sign:store': ['shopping', 'directions'],
  'sign:checkout': ['shopping', 'restaurant', 'cafe'],
  'sign:exit': ['transport', 'directions'],
  'sign:parking': ['transport', 'directions'],
};

class DialogueLine {
  final String speaker, ko, meaning;
  final String? id;
  // Existing example text can be referenced by ID instead of copied.
  final String? wordId;
  const DialogueLine(this.speaker, this.ko, this.meaning, {this.id})
    : wordId = null;
  const DialogueLine.example(this.speaker, String id)
    : wordId = id,
      id = null,
      ko = '',
      meaning = '';
}

class TravelDialogue {
  final String id, categoryId, title;
  final List<DialogueLine> lines;
  const TravelDialogue(this.id, this.categoryId, this.title, this.lines);
}

// Small, explicitly labelled learning examples. These are not recorded dialogues.
// Responses reuse existing sentences; only short contextual prompts are added.
const legacyTravelDialogues = [
  TravelDialogue('dialogue:takeaway', 'restaurant', 'Ordering to go', [
    DialogueLine(
      'Staff',
      '드시고 가세요?',
      'Will you eat here?',
      id: 'dialogue:takeaway:prompt',
    ),
    DialogueLine.example('Traveler', 'takeaway'),
  ]),
  TravelDialogue('dialogue:coffee', 'cafe', 'Ordering a coffee', [
    DialogueLine(
      'Staff',
      '무엇을 드릴까요?',
      'What would you like?',
      id: 'dialogue:coffee:prompt',
    ),
    DialogueLine.example('Traveler', 'coffee'),
  ]),
  TravelDialogue('dialogue:transport', 'transport', 'Finding an exit', [
    DialogueLine.example('Traveler', 'exit'),
    DialogueLine(
      'Staff',
      '저쪽이에요.',
      'It is over there.',
      id: 'dialogue:transport:reply',
    ),
  ]),
  TravelDialogue('dialogue:shopping', 'shopping', 'Paying in a shop', [
    DialogueLine.example('Traveler', 'checkout'),
    DialogueLine(
      'Staff',
      '카드로 결제하시겠어요?',
      'Would you like to pay by card?',
      id: 'dialogue:shopping:prompt',
    ),
    DialogueLine.example('Traveler', 'travel:card'),
  ]),
  TravelDialogue('dialogue:stay', 'stay', 'Checking in', [
    DialogueLine(
      'Staff',
      '예약하셨어요?',
      'Do you have a reservation?',
      id: 'dialogue:stay:prompt',
    ),
    DialogueLine.example('Traveler', 'reservation'),
  ]),
  TravelDialogue('dialogue:directions', 'directions', 'Asking for directions', [
    DialogueLine.example('Traveler', 'entrance'),
    DialogueLine(
      'Staff',
      '저쪽이에요.',
      'It is over there.',
      id: 'dialogue:directions:reply',
    ),
  ]),
  TravelDialogue('dialogue:photo', 'sightseeing', 'Asking to take a photo', [
    DialogueLine.example('Traveler', 'photo'),
    DialogueLine(
      'Staff',
      '네, 괜찮아요.',
      'Yes, that is fine.',
      id: 'dialogue:photo:reply',
    ),
  ]),
  TravelDialogue('dialogue:greeting', 'everyday', 'A simple greeting', [
    DialogueLine.example('Traveler', 'hello'),
    DialogueLine.example('Local', 'hello'),
    DialogueLine.example('Traveler', 'travel:slowly'),
  ]),
];

class TravelCatalog {
  final List<TravelCategory> categories;
  final List<Word> vocabulary, signs;
  final Map<String, List<String>> memberships;
  final List<TravelDialogue> dialogues;

  /// The sign-centred learning cards (sign → words → conversation).
  final List<SignLesson> curriculum;
  const TravelCatalog({
    this.categories = travelCategories,
    required this.vocabulary,
    this.signs = signCards,
    this.memberships = legacyTravelMemberships,
    this.dialogues = legacyTravelDialogues,
    this.curriculum = signCurriculum,
  });
  TravelCategory? category(String id) =>
      categories.where((c) => c.id == id).firstOrNull;
  bool contains(String categoryId, String contentId) =>
      category(categoryId) != null &&
      (memberships[contentId]?.contains(categoryId) ?? false);
  List<Word> wordsFor(String id) =>
      vocabulary.where((w) => contains(id, w.id)).toList();
  List<Word> signsFor(String id) =>
      signs.where((w) => contains(id, w.id)).toList();
  Word? word(String id) => vocabulary.where((w) => w.id == id).firstOrNull;
  List<Word> relatedWordsForSign(String signId) => [
    for (final id in signVocabularyLinks[signId] ?? const <String>[])
      if (word(id) case final Word value) value,
  ];
  Word? sign(String categoryId, String signId) =>
      signsFor(categoryId).where((w) => w.id == signId).firstOrNull;
  List<Word> sentencesFor(String id) {
    final seen = <String>{};
    return wordsFor(id)
        .where((w) => w.example.trim().isNotEmpty && seen.add(w.example.trim()))
        .toList();
  }

  TravelDialogue? dialogue(String id) =>
      dialogues.where((d) => d.id == id).firstOrNull;
  List<SignLesson> lessonsFor(String category) =>
      curriculum.where((l) => l.category == category).toList();

  /// Sign IDs that are learning cards in [category] (all categories if null).
  List<Word> lessonSigns([String? category]) {
    final seen = <String>{};
    return [
      for (final l in curriculum)
        if ((category == null || l.category == category) && seen.add(l.signId))
          ?sign(l.category, l.signId),
    ];
  }

  List<TravelDialogue> dialoguesFor(String id) => category(id) == null
      ? []
      : dialogues.where((d) => d.categoryId == id).toList();
  String lineText(DialogueLine line) =>
      word(line.wordId ?? '')?.example ?? line.ko;
  String lineMeaning(DialogueLine line) =>
      word(line.wordId ?? '')?.translation ?? line.meaning;
}

final travelMemberships = <String, List<String>>{
  ...legacyTravelMemberships,
  for (final entry in expandedTravelMemberships.entries)
    entry.key: {
      ...?legacyTravelMemberships[entry.key],
      ...entry.value,
    }.toList(),
};
final travelDialogues = [...legacyTravelDialogues, ...expandedDialogues];
final travelCatalog = TravelCatalog(
  vocabulary: travelBasics,
  signs: [...signCards, ...expandedSigns],
  memberships: travelMemberships,
  dialogues: travelDialogues,
);
