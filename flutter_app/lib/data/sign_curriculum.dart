import 'card_photo.dart';

/// What a learning card's sign is: the name of a shop or facility (약국,
/// 호텔), or a notice inside or around a place (출구, 촬영 금지). Both are
/// learned in the same three steps; the kind is kept for content review.
enum SignKind { place, notice }

/// Review of the card's existing photo against the sign's Korean text.
/// - [verified]: the Korean is clearly readable in the photo.
/// - [improve]: present but small; usable in the lesson, not in the test.
/// - [replace]: the Korean is missing or unreadable. The lesson shows the
///   labelled practice illustration instead and the test asks without a
///   picture until a real photo replaces it. See docs/SIGN_CURRICULUM.md.
enum PhotoReview { verified, improve, replace }

/// The kind of a card's one-question check.
/// - [sign]: the card's readable photo, "What does this sign mean?"
/// - [word]: one word from step 2, choose its meaning.
/// - [reply]: a line the other person says in step 3, choose the reply.
enum QuizKind { sign, word, reply }

/// A card's single check question, written for that card. Every choice is
/// a stable content ID: a sign ID, a word ID or a dialogue line ID. The
/// answer is judged by ID, never by the order the choices are shown in.
class CardQuiz {
  final QuizKind kind;
  final String answer;
  final List<String> wrong;

  /// For [QuizKind.reply]: the line ID shown as the prompt.
  final String? prompt;
  const CardQuiz.sign(this.answer, this.wrong)
    : kind = QuizKind.sign,
      prompt = null;
  const CardQuiz.word(this.answer, this.wrong)
    : kind = QuizKind.word,
      prompt = null;
  const CardQuiz.reply(String this.prompt, this.answer, this.wrong)
    : kind = QuizKind.reply;
  List<String> get choices => [answer, ...wrong];
}

/// One card: sign → words used at that place → a short real conversation
/// → one check question ([cardQuizzes]).
class SignLesson {
  final String category, signId, dialogueId;
  final SignKind kind;

  /// Related words in learning order (two to four, never padded).
  final List<String> words;
  final PhotoReview photo;
  const SignLesson(
    this.category,
    this.signId,
    this.kind,
    this.words,
    this.dialogueId, {
    this.photo = PhotoReview.verified,
  });

  /// The card's one check question.
  CardQuiz? get quiz => cardQuizzes[signId];

  /// The same card ID the previous layout used, so progress carries over.
  String get cardId => 'sign/$signId';
  String get key => '$category/$cardId';
}

const _p = SignKind.place, _n = SignKind.notice;
const _improve = PhotoReview.improve, _replace = PhotoReview.replace;

/// The whole learning curriculum. Every sign keeps a category it already
/// belonged to, so every card ID below existed before this curriculum.
const signCurriculum = <SignLesson>[
  // Restaurant
  SignLesson('restaurant', 'sign:restaurant', _p, [
    'vocab:seat',
    'menu',
    'vocab:order',
    'checkout',
  ], 'dialogue:card-restaurant'),
  SignLesson(
    'restaurant',
    'sign:snack-shop',
    _p,
    ['gimbap', 'vocab:tteokbokki', 'vocab:serving', 'takeaway'],
    'dialogue:card-snack-shop',
    photo: _replace,
  ),
  SignLesson(
    'restaurant',
    'sign:self-service',
    _n,
    ['water', 'vocab:side-dish', 'vocab:spoon', 'vocab:chopsticks'],
    'dialogue:card-self-service',
    photo: _replace,
  ),
  SignLesson('restaurant', 'sign:open', _n, [
    'vocab:business-hours',
    'vocab:break-time',
  ], 'dialogue:card-open'),
  // Cafe
  SignLesson(
    'cafe',
    'sign:cafe',
    _p,
    ['vocab:iced', 'vocab:decaf', 'takeaway'],
    'dialogue:card-cafe',
    photo: _replace,
  ),
  SignLesson('cafe', 'sign:order-counter', _n, [
    'vocab:latte',
    'vocab:cup-size',
    'vocab:ice',
    'vocab:milk',
  ], 'dialogue:cafe-iced-latte'),
  SignLesson('cafe', 'sign:pickup', _n, [
    'vocab:pager',
    'vocab:straw',
    'vocab:cup',
  ], 'dialogue:card-pickup'),
  // Transport
  SignLesson('transport', 'sign:exit', _n, [
    'vocab:station',
    'vocab:direction',
  ], 'dialogue:card-exit'),
  SignLesson(
    'transport',
    'sign:subway',
    _n,
    ['vocab:line', 'vocab:route'],
    'dialogue:card-subway',
    photo: _improve,
  ),
  SignLesson(
    'transport',
    'sign:transfer',
    _n,
    ['vocab:platform', 'vocab:floor'],
    'dialogue:transport-transfer',
    photo: _improve,
  ),
  SignLesson('transport', 'sign:boarding', _n, [
    'vocab:bound-for',
    'vocab:first-train',
    'vocab:last-train',
  ], 'dialogue:card-boarding'),
  SignLesson('transport', 'sign:card-top-up', _n, [
    'vocab:transport-card',
    'vocab:top-up',
  ], 'dialogue:transport-top-up'),
  SignLesson(
    'transport',
    'sign:bus-stop',
    _n,
    ['vocab:bus', 'vocab:airport'],
    'dialogue:card-bus-stop',
    photo: _replace,
  ),
  SignLesson('transport', 'sign:taxi-stand', _n, [
    'vocab:taxi',
    'vocab:destination',
    'vocab:fare',
  ], 'dialogue:card-taxi-stand'),
  // Shopping
  SignLesson('shopping', 'sign:pharmacy', _p, [
    'vocab:cold-medicine',
    'vocab:prescription',
    'vocab:cough',
    'vocab:dosage',
  ], 'dialogue:shopping-pharmacy'),
  SignLesson('shopping', 'sign:store', _p, [
    'vocab:shopping-bag',
    'vocab:receipt',
  ], 'dialogue:card-store'),
  SignLesson('shopping', 'sign:cashier', _n, [
    'checkout',
    'vocab:card',
    'vocab:cash',
  ], 'dialogue:shopping'),
  SignLesson('shopping', 'sign:discount', _n, [
    'vocab:sale',
    'vocab:clothing-size',
    'price',
  ], 'dialogue:card-discount'),
  SignLesson('shopping', 'sign:tax-free', _n, [
    'vocab:passport',
    'vocab:tax-refund',
  ], 'dialogue:card-tax-free'),
  // Stay
  SignLesson('stay', 'sign:hotel', _p, [
    'reservation',
    'vocab:check-in',
    'vocab:check-out',
    'vocab:breakfast',
  ], 'dialogue:card-hotel'),
  SignLesson('stay', 'sign:front-desk', _n, [
    'vocab:towel',
    'vocab:wifi',
    'vocab:password',
  ], 'dialogue:stay-wifi-towels'),
  SignLesson(
    'stay',
    'sign:elevator',
    _n,
    ['vocab:floor', 'vocab:go-up', 'vocab:go-down'],
    'dialogue:card-elevator',
    // The collected photo is a subway corridor sign, not a hotel elevator.
    photo: _replace,
  ),
  // Directions
  SignLesson('directions', 'sign:entrance', _n, [
    'vocab:straight',
    'vocab:right',
    'vocab:nearby',
  ], 'dialogue:card-entrance'),
  SignLesson('directions', 'sign:crosswalk', _n, [
    'vocab:intersection',
    'vocab:left',
    'vocab:traffic-light',
  ], 'dialogue:directions-crosswalk'),
  SignLesson('directions', 'sign:underpass', _n, [
    'vocab:across',
    'vocab:stairs',
  ], 'dialogue:card-underpass'),
  SignLesson('directions', 'sign:construction', _n, [
    'vocab:road',
    'vocab:detour',
  ], 'dialogue:directions-construction'),
  SignLesson('directions', 'sign:information', _n, [
    'map',
    'vocab:address',
    'vocab:english',
  ], 'dialogue:card-information'),
  // Sightseeing
  SignLesson(
    'sightseeing',
    'sign:ticket-office',
    _p,
    ['vocab:admission-ticket', 'vocab:admission', 'vocab:adult'],
    'dialogue:card-ticket-office',
    photo: _replace,
  ),
  SignLesson('sightseeing', 'sign:tourist-information', _p, [
    'vocab:tourist-spot',
    'vocab:recommend',
  ], 'dialogue:card-tourist-information'),
  SignLesson('sightseeing', 'sign:museum', _p, [
    'vocab:opening-hours',
    'vocab:closed-day',
    'vocab:exhibition',
  ], 'dialogue:card-museum'),
  SignLesson('sightseeing', 'sign:photos-allowed', _n, [
    'vocab:take-photo',
    'vocab:flash',
  ], 'dialogue:sightseeing-photos'),
  SignLesson('sightseeing', 'sign:no-photos', _n, [
    'photo',
    'vocab:video',
  ], 'dialogue:card-no-photos'),
  // Everyday
  SignLesson('everyday', 'sign:restroom', _n, [
    'vocab:men',
    'vocab:women',
    'vocab:in-use',
  ], 'dialogue:everyday-restroom'),
  SignLesson('everyday', 'sign:lost-property', _p, [
    'vocab:lost-item',
    'vocab:mobile-phone',
    'vocab:contact',
  ], 'dialogue:card-lost-property'),
  SignLesson('everyday', 'sign:police-station', _p, [
    'vocab:police',
    'vocab:wallet',
    'vocab:report',
  ], 'dialogue:card-police-station'),
  SignLesson('everyday', 'sign:hospital', _p, [
    'vocab:reception',
    'vocab:painful',
  ], 'dialogue:card-hospital'),
  SignLesson('everyday', 'sign:emergency-exit', _n, [
    'vocab:hallway',
    'vocab:fire',
    'vocab:stairs',
  ], 'dialogue:card-emergency-exit'),
  SignLesson('everyday', 'sign:no-smoking', _n, [
    'vocab:cigarette',
    'vocab:smoking-area',
  ], 'dialogue:card-no-smoking'),
];

/// The curriculum entry for a sign, if the sign is still a learning card.
SignLesson? signLessonFor(String signId) =>
    signCurriculum.where((l) => l.signId == signId).firstOrNull;

/// A clearer existing image for a card whose collected photo does not show
/// the sign's Korean. The original AI subway exit image reads "↑ 출구".
const signLessonPhotoOverrides = <String, CardPhoto>{
  'sign:exit': CardPhoto(
    asset: 'assets/signs/sign-4.jpg',
    title: '출구',
    author: 'Existing Ganpan AI sign example',
    license: 'AI-generated',
    licenseUrl: 'https://openai.com/policies/row-terms-of-use/',
    source: 'assets/signs/sign-4.jpg (bundled AI sign example)',
    aiGenerated: true,
  ),
};

/// Every card of the previous 115-card layout that is not a card any more,
/// mapped to the card that now teaches its content ('' = left out). Stored
/// progress for these IDs is kept untouched and is never re-credited to the
/// target card: the learner did not study the new card's steps.
const retiredCards = <String, String>{
  'restaurant/sign/sign:takeaway': 'restaurant/sign/sign:snack-shop',
  'restaurant/sign/sign:gimbap': 'restaurant/sign/sign:snack-shop',
  'restaurant/sign/sign:menu': 'restaurant/sign/sign:restaurant',
  'restaurant/sign/sign:checkout': 'restaurant/sign/sign:restaurant',
  'restaurant/sign/sign:dine-in': 'restaurant/sign/sign:snack-shop',
  'restaurant/sign/sign:order': 'restaurant/sign/sign:restaurant',
  'restaurant/expression/vocab:side-dish': 'restaurant/sign/sign:self-service',
  'restaurant/dialogue/dialogue:takeaway': 'restaurant/sign/sign:snack-shop',
  'restaurant/dialogue/dialogue:restaurant-dine-in':
      'restaurant/sign/sign:restaurant',
  'restaurant/dialogue/dialogue:restaurant-allergy': '',
  'cafe/sign/sign:coffee': 'cafe/sign/sign:cafe',
  'cafe/sign/sign:takeaway': 'cafe/sign/sign:cafe',
  'cafe/sign/sign:menu': 'cafe/sign/sign:order-counter',
  'cafe/sign/sign:open': 'restaurant/sign/sign:open',
  'cafe/sign/sign:checkout': 'shopping/sign/sign:cashier',
  'cafe/sign/sign:decaf': 'cafe/sign/sign:cafe',
  'cafe/sign/sign:takeout': 'cafe/sign/sign:cafe',
  'cafe/expression/water': 'restaurant/sign/sign:self-service',
  'cafe/expression/vocab:ice': 'cafe/sign/sign:order-counter',
  'cafe/expression/vocab:hot': '',
  'cafe/dialogue/dialogue:coffee': 'cafe/sign/sign:cafe',
  'cafe/dialogue/dialogue:cafe-iced-latte': 'cafe/sign/sign:order-counter',
  'cafe/dialogue/dialogue:cafe-milk': 'cafe/sign/sign:order-counter',
  'transport/sign/sign:parking': '',
  'transport/sign/sign:platform': 'transport/sign/sign:boarding',
  'transport/sign/sign:ticket-office': 'sightseeing/sign/sign:ticket-office',
  'transport/expression/travel:airport': 'transport/sign/sign:bus-stop',
  'transport/dialogue/dialogue:transport': 'transport/sign/sign:exit',
  'transport/dialogue/dialogue:transport-top-up':
      'transport/sign/sign:card-top-up',
  'transport/dialogue/dialogue:transport-transfer':
      'transport/sign/sign:transfer',
  'shopping/sign/sign:open': 'restaurant/sign/sign:open',
  'shopping/sign/sign:checkout': 'shopping/sign/sign:cashier',
  'shopping/sign/sign:exchange': '',
  'shopping/sign/sign:refund': '',
  'shopping/sign/sign:card-payment': 'shopping/sign/sign:cashier',
  'shopping/dialogue/dialogue:shopping': 'shopping/sign/sign:cashier',
  'shopping/dialogue/dialogue:shopping-exchange': '',
  'shopping/dialogue/dialogue:shopping-pharmacy': 'shopping/sign/sign:pharmacy',
  'stay/sign/sign:check-in': 'stay/sign/sign:hotel',
  'stay/sign/sign:check-out': 'stay/sign/sign:hotel',
  'stay/sign/sign:guest-room': 'stay/sign/sign:hotel',
  'stay/sign/sign:breakfast': 'stay/sign/sign:elevator',
  'stay/sign/sign:emergency-stairs': 'everyday/sign/sign:emergency-exit',
  'stay/sign/sign:wifi': 'stay/sign/sign:front-desk',
  'stay/sign/sign:non-smoking-room': 'everyday/sign/sign:no-smoking',
  'stay/dialogue/dialogue:stay': 'stay/sign/sign:hotel',
  'stay/dialogue/dialogue:stay-check-in': 'stay/sign/sign:hotel',
  'stay/dialogue/dialogue:stay-wifi-towels': 'stay/sign/sign:front-desk',
  'directions/sign/sign:pharmacy': 'shopping/sign/sign:pharmacy',
  'directions/sign/sign:store': 'shopping/sign/sign:store',
  'directions/sign/sign:exit': 'transport/sign/sign:exit',
  'directions/sign/sign:parking': '',
  'directions/sign/sign:this-way': '',
  'directions/expression/subway': 'transport/sign/sign:subway',
  'directions/expression/museum': 'sightseeing/sign/sign:museum',
  'directions/expression/restroom': 'everyday/sign/sign:restroom',
  'directions/dialogue/dialogue:directions': 'directions/sign/sign:entrance',
  'directions/dialogue/dialogue:directions-crosswalk':
      'directions/sign/sign:crosswalk',
  'directions/dialogue/dialogue:directions-construction':
      'directions/sign/sign:construction',
  'sightseeing/sign/sign:admission-ticket':
      'sightseeing/sign/sign:ticket-office',
  'sightseeing/sign/sign:opening-hours': 'sightseeing/sign/sign:museum',
  'sightseeing/sign/sign:closed': 'sightseeing/sign/sign:museum',
  'sightseeing/sign/sign:exhibition': 'sightseeing/sign/sign:museum',
  'sightseeing/sign/sign:park': '',
  'sightseeing/dialogue/dialogue:photo': 'sightseeing/sign/sign:no-photos',
  'sightseeing/dialogue/dialogue:sightseeing-tickets':
      'sightseeing/sign/sign:ticket-office',
  'sightseeing/dialogue/dialogue:sightseeing-photos':
      'sightseeing/sign/sign:photos-allowed',
  'everyday/sign/sign:information': 'directions/sign/sign:information',
  'everyday/sign/sign:men': 'everyday/sign/sign:restroom',
  'everyday/sign/sign:women': 'everyday/sign/sign:restroom',
  'everyday/sign/sign:occupied': 'everyday/sign/sign:restroom',
  'everyday/expression/hello': 'stay/sign/sign:hotel',
  'everyday/expression/travel:slowly':
      'sightseeing/sign/sign:tourist-information',
  'everyday/expression/vocab:english': 'directions/sign/sign:information',
  'everyday/dialogue/dialogue:greeting': 'stay/sign/sign:hotel',
  'everyday/dialogue/dialogue:everyday-lost-phone':
      'everyday/sign/sign:lost-property',
  'everyday/dialogue/dialogue:everyday-restroom': 'everyday/sign/sign:restroom',
};

String _line(String dialogue, int n) => 'dialogue:$dialogue:line-$n';

/// The one check question of each card, by sign ID. Questions only ask
/// what that card taught; wrong answers are other taught content, chosen
/// so no two choices can both be right in any of the six languages.
final cardQuizzes = <String, CardQuiz>{
  // Restaurant
  'sign:restaurant': const CardQuiz.sign('sign:restaurant', [
    'sign:cafe',
    'sign:hotel',
  ]),
  'sign:snack-shop': CardQuiz.reply(
    _line('card-snack-shop', 2),
    _line('card-snack-shop', 3),
    [_line('card-open', 1), _line('card-self-service', 1)],
  ),
  'sign:self-service': const CardQuiz.word('vocab:side-dish', [
    'vocab:spoon',
    'water',
  ]),
  'sign:open': const CardQuiz.sign('sign:open', [
    'sign:discount',
    'sign:tax-free',
  ]),
  // Cafe
  'sign:cafe': const CardQuiz.word('vocab:decaf', ['vocab:iced', 'takeaway']),
  'sign:order-counter': const CardQuiz.reply(
    'dialogue:cafe-iced-latte:line-2',
    'dialogue:cafe-iced-latte:line-3',
    ['dialogue:card-cafe:line-3', 'dialogue:card-pickup:line-2'],
  ),
  'sign:pickup': const CardQuiz.sign('sign:pickup', [
    'sign:order-counter',
    'sign:cashier',
  ]),
  // Transport
  'sign:exit': const CardQuiz.sign('sign:exit', [
    'sign:entrance',
    'sign:transfer',
  ]),
  'sign:subway': const CardQuiz.word('vocab:line', [
    'vocab:route',
    'vocab:bound-for',
  ]),
  'sign:transfer': const CardQuiz.word('vocab:platform', [
    'vocab:floor',
    'vocab:direction',
  ]),
  'sign:boarding': const CardQuiz.word('vocab:last-train', [
    'vocab:first-train',
    'vocab:bound-for',
  ]),
  'sign:card-top-up': const CardQuiz.reply(
    'dialogue:transport-top-up:line-2',
    'dialogue:transport-top-up:line-3',
    ['dialogue:card-taxi-stand:line-1', 'dialogue:card-boarding:line-3'],
  ),
  'sign:bus-stop': const CardQuiz.word('vocab:airport', [
    'vocab:bus',
    'vocab:taxi',
  ]),
  'sign:taxi-stand': const CardQuiz.sign('sign:taxi-stand', [
    'sign:bus-stop',
    'sign:card-top-up',
  ]),
  // Shopping
  'sign:pharmacy': const CardQuiz.word('vocab:prescription', [
    'vocab:receipt',
    'vocab:cold-medicine',
  ]),
  'sign:store': const CardQuiz.sign('sign:store', [
    'sign:pharmacy',
    'sign:cashier',
  ]),
  'sign:cashier': const CardQuiz.sign('sign:cashier', [
    'sign:discount',
    'sign:tax-free',
  ]),
  'sign:discount': const CardQuiz.word('vocab:sale', [
    'price',
    'vocab:clothing-size',
  ]),
  'sign:tax-free': CardQuiz.reply(
    _line('card-tax-free', 2),
    _line('card-tax-free', 3),
    [_line('card-discount', 3), _line('card-store', 2)],
  ),
  // Stay
  'sign:hotel': CardQuiz.reply(_line('card-hotel', 2), _line('card-hotel', 3), [
    _line('card-elevator', 1),
    'dialogue:stay-wifi-towels:line-1',
  ]),
  'sign:front-desk': const CardQuiz.word('vocab:password', [
    'vocab:wifi',
    'vocab:towel',
  ]),
  'sign:elevator': const CardQuiz.word('vocab:go-up', [
    'vocab:go-down',
    'vocab:floor',
  ]),
  // Directions
  'sign:entrance': const CardQuiz.sign('sign:entrance', [
    'sign:exit',
    'sign:underpass',
  ]),
  'sign:crosswalk': const CardQuiz.sign('sign:crosswalk', [
    'sign:underpass',
    'sign:construction',
  ]),
  'sign:underpass': const CardQuiz.word('vocab:across', [
    'vocab:stairs',
    'vocab:nearby',
  ]),
  'sign:construction': const CardQuiz.word('vocab:detour', [
    'vocab:road',
    'vocab:across',
  ]),
  'sign:information': const CardQuiz.sign('sign:information', [
    'sign:entrance',
    'sign:crosswalk',
  ]),
  // Sightseeing
  'sign:ticket-office': CardQuiz.reply(
    _line('card-ticket-office', 2),
    _line('card-ticket-office', 3),
    [_line('card-no-photos', 3), _line('card-museum', 3)],
  ),
  'sign:tourist-information': const CardQuiz.word('vocab:recommend', [
    'vocab:tourist-spot',
    'vocab:exhibition',
  ]),
  'sign:museum': const CardQuiz.sign('sign:museum', [
    'sign:tourist-information',
    'sign:ticket-office',
  ]),
  // Opposite notices are a deliberate meaning contrast.
  'sign:photos-allowed': const CardQuiz.sign('sign:photos-allowed', [
    'sign:no-photos',
    'sign:no-smoking',
  ]),
  'sign:no-photos': const CardQuiz.word('vocab:video', [
    'photo',
    'vocab:flash',
  ]),
  // Everyday. 남자/여자 are never choices for 화장실: both would be right.
  'sign:restroom': const CardQuiz.sign('sign:restroom', [
    'sign:emergency-exit',
    'sign:lost-property',
  ]),
  'sign:lost-property': CardQuiz.reply(
    _line('card-lost-property', 2),
    _line('card-lost-property', 3),
    [_line('card-no-smoking', 3), _line('card-emergency-exit', 1)],
  ),
  'sign:police-station': const CardQuiz.word('vocab:report', [
    'vocab:wallet',
    'vocab:police',
  ]),
  'sign:hospital': CardQuiz.reply(
    _line('card-hospital', 2),
    _line('card-hospital', 3),
    ['dialogue:everyday-restroom:line-1', _line('card-no-smoking', 1)],
  ),
  'sign:emergency-exit': const CardQuiz.sign('sign:emergency-exit', [
    'sign:restroom',
    'sign:no-smoking',
  ]),
  'sign:no-smoking': const CardQuiz.word('vocab:smoking-area', [
    'vocab:cigarette',
    'vocab:fire',
  ]),
};
