import 'dart:math';

class Word {
  final String id, ko, en, roman, category, example, translation;
  final String? image;
  final String context, note;
  bool get isSign => image != null;
  const Word(
    this.id,
    this.ko,
    this.en,
    this.roman,
    this.category,
    this.example,
    this.translation, {
    this.image,
    this.context = '',
    this.note = '',
  });
}

const categories = [
  'Restaurant',
  'Transport',
  'Stay',
  'Shopping',
  'Sightseeing',
  'Everyday',
];
const words = <Word>[
  Word(
    'coffee',
    '커피',
    'Coffee',
    'keopi',
    'Restaurant',
    '커피 한 잔 주세요.',
    'One coffee, please.',
  ),
  Word(
    'takeaway',
    '포장',
    'Takeaway / to go',
    'pojang',
    'Restaurant',
    '포장해 주세요.',
    'To go, please.',
  ),
  Word(
    'gimbap',
    '김밥',
    'Gimbap',
    'gimbap',
    'Restaurant',
    '김밥 하나 주세요.',
    'One gimbap, please.',
  ),
  Word(
    'menu',
    '메뉴',
    'Menu',
    'menyu',
    'Restaurant',
    '메뉴 좀 볼 수 있을까요?',
    'Could I see the menu?',
  ),
  Word(
    'water',
    '물',
    'Water',
    'mul',
    'Restaurant',
    '물 좀 주세요.',
    'Some water, please.',
  ),
  Word(
    'exit',
    '출구',
    'Exit',
    'chulgu',
    'Transport',
    '출구가 어디예요?',
    'Where is the exit?',
  ),
  Word(
    'parking',
    '주차',
    'Parking',
    'jucha',
    'Transport',
    '여기에 주차해도 돼요?',
    'Can I park here?',
  ),
  Word(
    'subway',
    '지하철',
    'Subway',
    'jihacheol',
    'Transport',
    '지하철역이 어디예요?',
    'Where is the subway station?',
  ),
  Word(
    'ticket',
    '표',
    'Ticket',
    'pyo',
    'Transport',
    '표 한 장 주세요.',
    'One ticket, please.',
  ),
  Word(
    'reservation',
    '예약',
    'Reservation',
    'yeyak',
    'Stay',
    '예약했어요.',
    'I have a reservation.',
  ),
  Word(
    'room',
    '방',
    'Room',
    'bang',
    'Stay',
    '빈방이 있어요?',
    'Do you have a room available?',
  ),
  Word(
    'luggage',
    '짐',
    'Luggage',
    'jim',
    'Stay',
    '짐을 맡길 수 있을까요?',
    'Could I leave my luggage here?',
  ),
  Word('key', '열쇠', 'Key', 'yeolsoe', 'Stay', '열쇠를 잃어버렸어요.', 'I lost my key.'),
  Word(
    'pharmacy',
    '약국',
    'Pharmacy',
    'yakguk',
    'Shopping',
    '근처에 약국이 있어요?',
    'Is there a pharmacy nearby?',
  ),
  Word(
    'open',
    '영업중',
    'Open for business',
    'yeongeopjung',
    'Shopping',
    '지금 영업중이에요.',
    'We are open now.',
  ),
  Word(
    'store',
    '편의점',
    'Convenience store',
    'pyeonuijeom',
    'Shopping',
    '편의점에 가요.',
    'I am going to the convenience store.',
  ),
  Word(
    'checkout',
    '계산',
    'Payment / checkout',
    'gyesan',
    'Shopping',
    '계산해 주세요.',
    'I would like to pay, please.',
  ),
  Word(
    'price',
    '가격',
    'Price',
    'gagyeok',
    'Shopping',
    '얼마예요?',
    'How much is it?',
  ),
  Word(
    'entrance',
    '입구',
    'Entrance',
    'ipgu',
    'Sightseeing',
    '입구가 어디예요?',
    'Where is the entrance?',
  ),
  Word(
    'photo',
    '사진',
    'Photo',
    'sajin',
    'Sightseeing',
    '사진을 찍어도 돼요?',
    'May I take a photo?',
  ),
  Word(
    'museum',
    '박물관',
    'Museum',
    'bangmulgwan',
    'Sightseeing',
    '박물관에 가고 싶어요.',
    'I would like to go to the museum.',
  ),
  Word(
    'map',
    '지도',
    'Map',
    'jido',
    'Sightseeing',
    '지도 좀 볼 수 있을까요?',
    'Could I see a map?',
  ),
  Word(
    'hello',
    '안녕하세요',
    'Hello',
    'annyeonghaseyo',
    'Everyday',
    '안녕하세요.',
    'Hello.',
  ),
  Word(
    'thanks',
    '감사합니다',
    'Thank you',
    'gamsahamnida',
    'Everyday',
    '감사합니다.',
    'Thank you.',
  ),
  Word(
    'sorry',
    '죄송합니다',
    'I am sorry',
    'joesonghamnida',
    'Everyday',
    '죄송합니다.',
    'I am sorry.',
  ),
  Word(
    'restroom',
    '화장실',
    'Restroom',
    'hwajangsil',
    'Everyday',
    '화장실이 어디예요?',
    'Where is the restroom?',
  ),
];
Word wordById(String id) => words.firstWhere((w) => w.id == id);
String normalizeSpeech(String text) =>
    text.toLowerCase().replaceAll(RegExp(r'[\s.,!?。！？]'), '');

class Question {
  final Word word;
  final List<String> options;
  Question(this.word, Random random)
    : options =
          (words.where((w) => w.id != word.id).map((w) => w.en).toList()
                ..shuffle(random))
              .take(3)
              .toList() {
    options.add(word.en);
    options.shuffle(random);
  }
  String? optionId(String source) {
    if (source == word.id || source == word.en) return word.id;
    for (final item in words) {
      if (item.id == source || item.en == source) return item.id;
    }
    return null;
  }

  bool isCorrect(String answer) => optionId(answer) == word.id;
}
