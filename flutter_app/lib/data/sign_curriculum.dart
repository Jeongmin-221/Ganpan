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

/// One card: sign → words used at that place → a short real conversation.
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
