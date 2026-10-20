import '../content.dart';
import 'signs.dart';

class SignDeck {
  final String id, name, subtitle, description;
  final List<String> categories;
  const SignDeck(
    this.id,
    this.name,
    this.subtitle,
    this.description,
    this.categories,
  );
  List<Word> get cards => categories.isEmpty
      ? signCards
      : signCards.where((c) => categories.contains(c.category)).toList();
}

const signDecks = [
  SignDeck(
    'city',
    'Your first day in Korea',
    'Small signs. Big discoveries.',
    'From morning coffee to the subway exit. Ten words you will see around Korea.',
    [],
  ),
  SignDeck(
    'cafe',
    'Coffee, to go',
    'Cafe essentials',
    'Find your coffee and ask for your order to go.',
    ['Cafe'],
  ),
  SignDeck(
    'food',
    'A taste of Korea',
    'Food & restaurants',
    'Recognize a gimbap shop and find the menu.',
    ['Food'],
  ),
  SignDeck(
    'shopping',
    'Neighborhood essentials',
    'Shopping & pharmacies',
    'Spot a pharmacy and know whether a shop is open.',
    ['Shopping'],
  ),
  SignDeck(
    'convenience',
    'Everyday essentials',
    'Convenience stores',
    'Find a convenience store and recognize where to pay.',
    ['Convenience'],
  ),
  SignDeck(
    'transport',
    'Find your way',
    'Transport & street',
    'Recognize exits and parking signs.',
    ['Transport', 'Street'],
  ),
];
