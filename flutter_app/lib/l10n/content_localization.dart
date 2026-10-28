import 'package:flutter/widgets.dart';

import '../content.dart';
import '../data/travel_catalog.dart';
import 'content_catalog.dart';
import 'localization.dart';

/// Only meanings and explanations use ARB. Korean text always comes from Word /
/// DialogueLine, and saved user translations are displayed exactly as saved.
String contentText(
  BuildContext context,
  String id,
  String field,
  String english,
) {
  if (id.startsWith('saved:')) return english;
  final key = contentMessageKeys[id]?[field];
  return key == null ? english : uiKey(context, key, fallback: english);
}

String wordMeaning(BuildContext context, Word word) =>
    contentText(context, word.id, 'meaning', word.en);
String exampleMeaning(BuildContext context, Word word) =>
    contentText(context, word.id, 'exampleMeaning', word.translation);
String categoryName(BuildContext context, TravelCategory category) =>
    contentText(context, 'category:${category.id}', 'name', category.name);
String categoryDescription(BuildContext context, TravelCategory category) =>
    contentText(
      context,
      'category:${category.id}',
      'description',
      category.description,
    );
String dialogueMeaning(
  BuildContext context,
  DialogueLine line,
  TravelCatalog catalog,
) {
  final word = catalog.word(line.wordId ?? '');
  if (word != null) return exampleMeaning(context, word);
  return contentText(context, line.id ?? '', 'meaning', line.meaning);
}
