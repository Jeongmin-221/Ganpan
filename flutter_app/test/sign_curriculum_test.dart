import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/data/sign_curriculum.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/l10n/content_catalog.dart';
import 'package:ganpan/reading/category_learning_store.dart';
import 'package:ganpan/reading/integrated_cards.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Photos the 2026-11-10 content audit found without readable sign text.
const unreadablePhotos = {
  'assets/photos/sign-gimbap.jpg',
  'assets/photos/sign-menu.jpg',
  'assets/photos/sign-breakfast.jpg',
  'assets/photos/sign-check-in.jpg',
  'assets/photos/sign-cafe.jpg',
  'assets/photos/sign-snack-shop.jpg',
  'assets/photos/sign-self-service.jpg',
  'assets/photos/sign-bus-stop.jpg',
  'assets/photos/sign-platform.jpg',
  'assets/photos/sign-exit.jpg',
  'assets/photos/sign-ticket-office.jpg',
};

/// AI scenes that turned plain words or spoken lines into fake signs.
const fakeSignImages = {
  'assets/photos/expression-vocab-side-dish.jpg',
  'assets/photos/expression-hello.jpg',
  'assets/photos/expression-vocab-english.jpg',
  'assets/photos/expression-travel-airport.jpg',
  'assets/photos/dialogue-dialogue-takeaway.jpg',
};

/// Signs the audit classified as plain words, not signs or notices.
const plainWords = {
  'sign:coffee', 'sign:takeaway', 'sign:gimbap', 'sign:menu', //
  'sign:checkout', 'sign:dine-in', 'sign:order', 'sign:decaf',
  'sign:exchange', 'sign:refund', 'sign:card-payment', 'sign:check-in',
  'sign:check-out', 'sign:guest-room', 'sign:breakfast', 'sign:wifi',
  'sign:admission-ticket',
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final catalog = travelCatalog;
  final all = [
    for (final c in catalog.categories) ...integratedCards(catalog, c.id),
  ];

  test('every card is sign → 2–4 place words → a 2–4 line conversation', () {
    expect(all, hasLength(signCurriculum.length));
    expect(all.map((c) => c.key).toSet(), hasLength(all.length));
    for (final card in all) {
      final lesson = signCurriculum.firstWhere((l) => l.key == card.key);
      expect(card.sign, isNotNull, reason: card.key);
      expect(card.sign!.image, isNotNull, reason: card.key);
      expect(card.words.map((w) => w.id), lesson.words, reason: card.key);
      expect(card.words.length, inInclusiveRange(2, 4), reason: card.key);
      expect(card.dialogue?.id, lesson.dialogueId, reason: card.key);
      expect(card.dialogue!.lines.length, inInclusiveRange(2, 4));
      expect(cardParts(card), ['sign', 'words', 'dialogue'], reason: card.key);
      expect(cardLesson(card).words, card.words, reason: card.key);
      for (final line in card.dialogue!.lines) {
        expect(catalog.lineText(line).trim(), isNotEmpty);
      }
      // The words belong to the category, so the vocabulary tab lists them.
      for (final w in card.words) {
        expect(catalog.contains(card.categoryId, w.id), true, reason: w.id);
      }
    }
  });

  test('no plain word is a sign card and every category teaches cards', () {
    for (final c in catalog.categories) {
      expect(integratedCards(catalog, c.id), isNotEmpty, reason: c.id);
    }
    for (final card in all) {
      expect(plainWords, isNot(contains(card.sign!.id)), reason: card.key);
    }
    expect(
      catalog.lessonSigns().map((w) => w.id).toSet(),
      all.map((c) => c.sign!.id).toSet(),
    );
  });

  test('every previous card is either kept with its ID or mapped', () {
    final kept = signCurriculum.map((l) => l.key).toSet();
    expect(kept.intersection(retiredCards.keys.toSet()), isEmpty);
    expect(kept.length + retiredCards.length, 115);
    for (final target in retiredCards.values.where((t) => t.isNotEmpty)) {
      expect(kept, contains(target));
    }
  });

  test('new words, titles and lines have six-language content keys', () {
    for (final card in all) {
      for (final w in card.words) {
        expect(contentMessageKeys[w.id]?['meaning'], isNotNull, reason: w.id);
      }
      final d = card.dialogue!;
      if (d.id.startsWith('dialogue:card-')) {
        expect(contentMessageKeys[d.id]?['title'], isNotNull, reason: d.id);
        for (final line in d.lines) {
          expect(contentMessageKeys[line.id]?['meaning'], isNotNull);
        }
      }
    }
  });

  test('only readable photos are shown as signs; tests never use graphics', () {
    for (final card in all) {
      final photo = cardPhoto(card);
      if (photo != null) {
        expect(
          unreadablePhotos,
          isNot(contains(photo.asset)),
          reason: card.key,
        );
        expect(fakeSignImages, isNot(contains(photo.asset)));
      }
      final lesson = signLessonFor(card.sign!.id)!;
      if (lesson.photo == PhotoReview.replace) expect(photo, isNull);
      final test = testPhoto(card);
      if (test != null) {
        expect(lesson.photo, PhotoReview.verified);
        expect(test.asset.endsWith('.svg'), false);
      }
    }
    expect(
      cardPhoto(all.firstWhere((c) => c.sign!.id == 'sign:exit'))!.asset,
      'assets/signs/sign-4.jpg',
    );
  });

  test('tests ask only taught content with distinct, unambiguous choices', () {
    final signIds = all.map((c) => c.sign!.id).toSet();
    for (final c in catalog.categories) {
      final cards = integratedCards(catalog, c.id);
      final questions = integratedQuestions(catalog, c.id);
      final kinds = questions.map((q) => q.kind).toList();
      expect(
        kinds.where((k) => k == IntegratedQuestionKind.sign),
        hasLength(cards.length),
      );
      expect(
        kinds.where((k) => k == IntegratedQuestionKind.situation),
        hasLength(cards.length),
      );
      expect(
        kinds.where((k) => k == IntegratedQuestionKind.word).length,
        inInclusiveRange(1, 3),
      );
      expect(questions.map((q) => q.id).toSet(), hasLength(questions.length));
      for (final q in questions) {
        final localized = q.localized(q.english)!;
        final labels = localized.options.map(q.english).toList();
        expect(labels.toSet(), hasLength(labels.length), reason: q.id);
        expect(localized.options.length, inInclusiveRange(2, 3));
        if (q.kind == IntegratedQuestionKind.sign) {
          for (final o in localized.options) {
            expect(signIds, contains(o.word!.id), reason: q.id);
          }
        }
        if (q.kind == IntegratedQuestionKind.word) {
          final taught = all.expand((card) => card.words).map((w) => w.id);
          for (final o in localized.options) {
            expect(taught, contains(o.word!.id), reason: q.id);
          }
        }
      }
    }
  });

  test(
    'stored progress survives: kept IDs count, retired IDs are kept',
    () async {
      final retired = retiredCards.keys
          .where((k) => k.startsWith('restaurant/'))
          .map((k) => k.substring('restaurant/'.length))
          .toList();
      final kept = integratedCards(
        catalog,
        'restaurant',
      ).map((c) => c.id).toList();
      final stored = jsonEncode({
        'version': 1,
        'lastCategory': 'restaurant',
        'categories': {
          'restaurant': {
            'completed': [...retired, kept.first],
            'earned': [...retired, ...kept],
            'completedOn': {
              kept.first: '2026-11-01',
              retired.first: '2026-11-01',
            },
            'parts': {
              kept[1]: ['sign', 'expressions'],
            },
            'position': retired.first,
            'offset': 0,
          },
        },
      });
      SharedPreferences.setMockInitialValues({
        CategoryLearningStore.key: stored,
      });
      final prefs = await SharedPreferences.getInstance();
      for (var round = 0; round < 2; round++) {
        final store = CategoryLearningStore(prefs);
        expect(store.saveFailed, false);
        // Re-reading the saved data changes nothing (the second round reads
        // the first round's write).
        expect(store.completed('restaurant'), {
          kept.first,
          if (round > 0) kept[2],
        });
        expect(store.earned('restaurant'), kept.toSet());
        final second = store.cards('restaurant')[1];
        // Old 'expressions' checks no longer count; the sign step still does.
        expect(store.partsDone('restaurant', second), {'sign'});
        expect(await store.complete('restaurant', kept[2]), true);
        final saved = jsonDecode(prefs.getString(CategoryLearningStore.key)!);
        final raw = saved['categories']['restaurant'];
        // Retired records are never deleted or moved to other cards.
        expect((raw['completed'] as List).toSet().containsAll(retired), true);
        expect((raw['earned'] as List).toSet().containsAll(retired), true);
        expect(raw['completedOn'][retired.first], '2026-11-01');
        store.dispose();
      }
    },
  );
}
