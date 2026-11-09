import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/l10n/content_catalog.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/path/path_store.dart';
import 'package:ganpan/reading/category_learning_store.dart';
import 'package:ganpan/reading/integrated_cards.dart';
import 'package:ganpan/reading/lesson_collection.dart';
import 'package:ganpan/reading/reading_position.dart';
import 'package:ganpan/travel/travel_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

TravelCatalog smallIntegratedCatalog({int count = 3}) {
  final signs = travelCatalog.signs.take(count).toList();
  return TravelCatalog(
    vocabulary: const [],
    signs: signs,
    memberships: {
      for (final s in signs) s.id: ['cafe'],
    },
    dialogues: const [],
  );
}

class RejectIntegratedWrite extends InMemorySharedPreferencesStore {
  RejectIntegratedWrite() : super.withData({});
  bool fail = false;
  int active = 0, maxActive = 0;
  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    active++;
    if (active > maxActive) maxActive = active;
    await Future<void>.delayed(const Duration(milliseconds: 1));
    active--;
    if (fail && key.endsWith(CategoryLearningStore.key)) return false;
    return super.setValue(valueType, key, value);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  Future<CategoryLearningStore> create({TravelCatalog? catalog}) async =>
      CategoryLearningStore(
        await SharedPreferences.getInstance(),
        catalog: catalog,
      );
  Future<void> completeAll(CategoryLearningStore s, String c) async {
    for (final card in s.cards(c)) {
      expect(await s.complete(c, card.id), true);
    }
  }

  Future<void> finishRound(
    CategoryLearningStore s, {
    bool wrongFirst = false,
  }) async {
    while (!s.session('cafe')!.finished) {
      final session = s.session('cafe')!;
      final q = s
          .questions('cafe')
          .firstWhere((q) => q.id == session.queue[session.cursor]);
      final answer = wrongFirst && session.cursor == 0
          ? q.pool.firstWhere((c) => c.korean != q.target.korean).key
          : q.target.key;
      expect(await s.submit('cafe', answer), true);
      expect(await s.advance('cafe'), true);
    }
  }

  test('all category signs, words, expressions and dialogues are reachable via original references', () {
    for (final category in travelCategories) {
      final cards = integratedCards(travelCatalog, category.id);
      expect(cards.map((c) => c.id).toSet().length, cards.length);
      expect(
        cards.where((c) => c.sign != null).map((c) => c.sign!.id).toSet(),
        travelCatalog.signsFor(category.id).map((w) => w.id).toSet(),
      );
      expect(
        cards.expand((c) => c.words).map((w) => w.id).toSet(),
        travelCatalog.wordsFor(category.id).map((w) => w.id).toSet(),
      );
      final phrases = cards
          .expand((c) => c.expressions)
          .map((w) => w.example)
          .toSet();
      expect(
        phrases,
        containsAll(
          travelCatalog.sentencesFor(category.id).map((w) => w.example),
        ),
      );
      expect(
        cards
            .where((c) => c.dialogue != null)
            .map((c) => c.dialogue!.id)
            .toSet(),
        travelCatalog.dialoguesFor(category.id).map((d) => d.id).toSet(),
      );
      for (final card in cards) {
        for (final w in card.words) {
          expect(identical(w, travelCatalog.word(w.id)), true);
          expect(travelCatalog.contains(category.id, w.id), true);
        }
      }
    }
  });

  test('completion percentage counts unique explicit completions, not browsing, testing or awards', () async {
    final s = await create(catalog: smallIntegratedCatalog(count: 10));
    addTearDown(s.dispose);
    expect(s.cards('cafe').length, 10);
    expect(await s.remember('cafe', s.cards('cafe')[5].id, 42), true);
    expect(s.progress('cafe'), 0);
    expect(await s.startTest('cafe'), false);
    for (final card in s.cards('cafe').take(3)) {
      await s.complete('cafe', card.id);
    }
    expect(s.progress('cafe'), .3);
    await s.complete('cafe', s.cards('cafe').first.id);
    expect(s.completed('cafe').length, 3);
    expect(s.earned('cafe'), isEmpty);
    await completeAll(s, 'cafe');
    expect(s.progress('cafe'), 1);
    expect(s.session('cafe'), isNull);
  });

  test('native failure leaves completion unchanged; queued operations serialize and restart restores exact bookmark', () async {
    final platform = RejectIntegratedWrite();
    SharedPreferencesStorePlatform.instance = platform;
    final s = await create();
    addTearDown(s.dispose);
    final cards = s.cards('cafe');
    platform.fail = true;
    expect(await s.complete('cafe', cards.first.id), false);
    expect(s.completed('cafe'), isEmpty);
    expect(s.saveFailed, true);
    platform.fail = false;
    expect(
      await Future.wait([
        for (final c in cards.take(3)) s.complete('cafe', c.id),
      ]),
      everyElement(true),
    );
    expect(platform.maxActive, 1);
    await s.remember('cafe', cards[2].id, 82);
    await s.prefs.reload();
    final restored = CategoryLearningStore(s.prefs);
    addTearDown(restored.dispose);
    expect(restored.completed('cafe').length, 3);
    expect(restored.state('cafe').position, cards[2].id);
    expect(restored.state('cafe').offset, 82);
    expect(restored.lastCategory, 'cafe');
    expect(restored.completed('stay'), isEmpty);
  });

  test('comprehensive session restores, teaches missed answers, retries only mistakes and requires every answer', () async {
    final catalog = smallIntegratedCatalog();
    var s = await create(catalog: catalog);
    await completeAll(s, 'cafe');
    expect(await s.startTest('cafe'), true);
    final first = s.questions('cafe').first;
    expect(await s.submit('cafe', first.target.key), true);
    expect(await s.submit('cafe', first.target.key), false);
    expect(await s.collect('cafe'), false);
    final prefs = s.prefs;
    s.dispose();
    await prefs.reload();
    s = CategoryLearningStore(prefs, catalog: catalog);
    addTearDown(() => s.dispose());
    expect(s.session('cafe')!.choice, first.target.key);
    expect(s.session('cafe')!.cursor, 0);
    await s.advance('cafe');
    final q = s.questions('cafe')[1];
    await s.submit(
      'cafe',
      q.pool.firstWhere((c) => c.korean != q.target.korean).key,
    );
    await s.advance('cafe');
    await finishRound(s);
    expect(s.session('cafe')!.correct.length, s.questions('cafe').length - 1);
    expect(await s.collect('cafe'), false);
    expect(s.earned('cafe'), isEmpty);
    expect(s.progress('cafe'), 1);
    await s.retry('cafe');
    expect(s.session('cafe')!.queue, [q.id]);
    await finishRound(s);
    expect(await s.collect('cafe'), true);
    expect(s.earned('cafe').length, s.cards('cafe').length);
    await s.collect('cafe');
    expect(s.earned('cafe').length, s.cards('cafe').length);
    final restored = CategoryLearningStore(prefs, catalog: catalog);
    addTearDown(restored.dispose);
    expect(restored.session('cafe')!.passed, true);
    expect(restored.earned('cafe'), s.earned('cafe'));
  });

  test('failed award save does not publish a passed result or collection, and is retryable', () async {
    final platform = RejectIntegratedWrite();
    SharedPreferencesStorePlatform.instance = platform;
    final s = await create(catalog: smallIntegratedCatalog());
    addTearDown(s.dispose);
    await completeAll(s, 'cafe');
    await s.startTest('cafe');
    await finishRound(s);
    platform.fail = true;
    expect(await s.collect('cafe'), false);
    expect(s.earned('cafe'), isEmpty);
    expect(s.session('cafe')!.passed, false);
    platform.fail = false;
    expect(await s.collect('cafe'), true);
    expect(s.session('cafe')!.passed, true);
  });

  test('legacy reading, quiz, collection and manual saves remain byte-for-byte unchanged', () async {
    final prefs = await SharedPreferences.getInstance();
    final oldKeys = [
      LearningStore.currentKey,
      PathStore.key,
      LessonCollection.storageKey,
      ReadingPositionStore.key,
      ReadingPositionStore.progressKey,
      TravelStore.key,
    ];
    for (final key in oldKeys) {
      await prefs.setString(key, 'legacy:$key');
    }
    final s = CategoryLearningStore(prefs, catalog: smallIntegratedCatalog());
    addTearDown(s.dispose);
    expect(s.completed('cafe'), isEmpty);
    expect(s.earned('cafe'), isEmpty);
    await completeAll(s, 'cafe');
    await s.startTest('cafe');
    await finishRound(s);
    await s.collect('cafe');
    for (final key in oldKeys) {
      expect(prefs.getString(key), 'legacy:$key');
    }
  });

  test('unknown versions and malformed states never overwrite stored records; insufficient sources block tests', () async {
    final prefs = await SharedPreferences.getInstance();
    for (final raw in [
      'broken',
      jsonEncode({'version': 99}),
      jsonEncode({
        'version': 1,
        'categories': {'cafe': {}},
      }),
    ]) {
      await prefs.setString(CategoryLearningStore.key, raw);
      final s = CategoryLearningStore(prefs);
      expect(await s.complete('cafe', s.cards('cafe').first.id), false);
      expect(prefs.getString(CategoryLearningStore.key), raw);
      s.dispose();
    }
    SharedPreferences.setMockInitialValues({});
    final s = await create(catalog: smallIntegratedCatalog(count: 1));
    addTearDown(s.dispose);
    await completeAll(s, 'cafe');
    expect(s.ready('cafe'), true);
    expect(s.testAvailable('cafe'), false);
    expect(await s.startTest('cafe'), false);
  });

  test('all cards are assessed with source-backed, distinct choices across existing six locales', () async {
    for (final category in travelCategories) {
      final cards = integratedCards(travelCatalog, category.id),
          questions = integratedQuestions(travelCatalog, category.id);
      expect(
        questions.map((q) => q.cardId).toSet(),
        containsAll(cards.map((c) => c.id)),
      );
      expect(
        questions.map((q) => q.kind).toSet(),
        containsAll([
          IntegratedQuestionKind.sign,
          IntegratedQuestionKind.word,
          IntegratedQuestionKind.situation,
        ]),
      );
      for (final locale in uiLocales) {
        final l = await AppLocalizations.delegate.load(locale);
        for (final q in questions) {
          String label(LessonCard c) {
            if (q.kind == IntegratedQuestionKind.expressionForSituation) {
              return c.word!.example;
            }
            final field = c.dialogue != null
                ? 'title'
                : c.phase == 2
                ? 'exampleMeaning'
                : 'meaning';
            return translateKey(l, contentMessageKeys[c.contentId]![field]!);
          }

          final choices = q.localized(label)!;
          expect(choices.options.length, inInclusiveRange(2, 3));
          expect(
            choices.options.map(label).toSet().length,
            choices.options.length,
          );
          expect(choices.options.where((c) => q.correct(c.key)).length, 1);
        }
      }
    }
  });
}
