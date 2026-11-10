import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/data/signs.dart';
import 'package:ganpan/travel/travel_store.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';

void main() {
  test(
    'every existing word and sign is referenced without replacing its source',
    () {
      final categoryIds = travelCatalog.categories.map((c) => c.id).toSet();
      expect(categoryIds.length, travelCategories.length);
      // 113 earlier words plus 43 place words of the sign curriculum.
    expect(travelCatalog.vocabulary, hasLength(156));
      expect(travelCatalog.signs, hasLength(68));
      for (final item in [...travelBasics, ...signCards]) {
        final memberships = travelMemberships[item.id]!;
        expect(memberships, isNotEmpty, reason: item.id);
        expect(categoryIds, containsAll(memberships));
        for (final id in memberships) {
          final result = item.isSign
              ? travelCatalog.signsFor(id)
              : travelCatalog.wordsFor(id);
          expect(
            identical(result.singleWhere((w) => w.id == item.id), item),
            isTrue,
          );
          expect(result.map((w) => w.id).toSet(), hasLength(result.length));
        }
      }
      expect(
        travelCatalog.wordsFor('restaurant'),
        contains(travelCatalog.word('takeaway')),
      );
      expect(
        travelCatalog.wordsFor('cafe'),
        contains(travelCatalog.word('takeaway')),
      );
    },
  );

  test('each category has existing sentences and a small valid sample conversation', () {
    for (final category in travelCategories) {
      expect(travelCatalog.sentencesFor(category.id), isNotEmpty);
      final dialogs = travelCatalog.dialoguesFor(category.id);
      expect(dialogs, isNotEmpty);
      for (final dialogue in dialogs) {
        expect(dialogue.lines.length, greaterThanOrEqualTo(2));
        for (final line in dialogue.lines) {
          if (line.wordId != null) {
            expect(travelCatalog.word(line.wordId!), isNotNull);
          }
          expect(travelCatalog.lineText(line), isNotEmpty);
          expect(travelCatalog.lineMeaning(line), isNotEmpty);
        }
      }
    }
  });

  test('unknown and cross-category IDs return safe empty results', () {
    expect(travelCatalog.category('unknown'), isNull);
    expect(travelCatalog.wordsFor('unknown'), isEmpty);
    expect(travelCatalog.signsFor('unknown'), isEmpty);
    expect(travelCatalog.sentencesFor('unknown'), isEmpty);
    expect(travelCatalog.dialoguesFor('unknown'), isEmpty);
    expect(travelCatalog.sign('stay', 'sign:coffee'), isNull);
    expect(travelCatalog.sign('cafe', 'unknown'), isNull);
    expect(travelCatalog.signsFor('stay'), hasLength(10));
  });

  test(
    'new category, dialogue and navigation text works in all six UI languages',
    () async {
      for (final locale in uiLocales) {
        final l = await AppLocalizations.delegate.load(locale);
        for (final text in [
          'Vocabulary',
          'Directions',
          'Sentences',
          'Conversation',
          'Learn this sign',
          'Camera · coming soon',
          'Ready to explore Korea?',
          ...travelCategories.expand((c) => [c.name, c.description]),
          ...legacyTravelDialogues.expand(
            (d) => [
              d.title,
              ...d.lines.expand(
                (line) => [line.speaker, travelCatalog.lineMeaning(line)],
              ),
            ],
          ),
        ]) {
          expect(translate(l, text), isNotEmpty);
          if (locale.languageCode != 'en') {
            expect(translate(l, text), isNot(text), reason: text);
          }
        }
      }
    },
  );
}
