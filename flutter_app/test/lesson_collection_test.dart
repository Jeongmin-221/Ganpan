import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/l10n/message_catalog.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/path/path_store.dart';
import 'package:ganpan/reading/lesson_collection.dart';
import 'package:ganpan/reading/reading_position.dart';
import 'package:ganpan/travel/travel_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_platform_interface.dart';

class RejectCollectionWrite extends InMemorySharedPreferencesStore {
  RejectCollectionWrite() : super.withData({'flutter.legacy': 'keep'});
  bool fail = false;
  int active = 0, maxActive = 0;
  @override
  Future<bool> setValue(String valueType, String key, Object value) async {
    active++;
    if (active > maxActive) maxActive = active;
    await Future<void>.delayed(const Duration(milliseconds: 1));
    active--;
    if (key.endsWith(LessonCollection.storageKey) && fail) return false;
    return super.setValue(valueType, key, value);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  final first = lessonCards(travelCatalog, 'cafe', 0).first;

  test('wrong answers cannot acquire; correct answers persist separately and never duplicate acquisition', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(TravelStore.key, 'manual saved phrases');
    await prefs.setString(LearningStore.currentKey, 'legacy marks');
    await prefs.setString(PathStore.key, 'legacy path');
    final book = LessonCollection(prefs, now: () => DateTime(2026, 11, 9, 12));
    addTearDown(book.dispose);
    expect(await book.answer(first, correct: false), true);
    expect(book.acquired, isEmpty);
    expect(book.result(first).wrong, 1);
    expect(await book.answer(first, correct: true), true);
    final date = book.result(first).acquiredAt;
    expect(await book.answer(first, correct: true), true);
    expect(book.acquired.map((c) => c.key), [first.key]);
    expect(book.result(first).acquiredAt, date);
    expect(book.todayCount, 1);
    await prefs.reload();
    final restored = LessonCollection(prefs, now: () => DateTime(2026, 11, 9));
    addTearDown(restored.dispose);
    expect(restored.result(first).correct, 2);
    expect(restored.result(first).wrong, 1);
    expect(restored.result(first).acquiredAt, date);
    expect(prefs.getString(TravelStore.key), 'manual saved phrases');
    expect(prefs.getString(LearningStore.currentKey), 'legacy marks');
    expect(prefs.getString(PathStore.key), 'legacy path');
  });

  test('native failure never publishes completion; retry and concurrent answers serialize safely', () async {
    final platform = RejectCollectionWrite();
    SharedPreferencesStorePlatform.instance = platform;
    final prefs = await SharedPreferences.getInstance();
    final book = LessonCollection(prefs);
    addTearDown(book.dispose);
    platform.fail = true;
    expect(await book.answer(first, correct: true), false);
    expect(book.saveFailed, true);
    expect(book.acquired, isEmpty);
    expect(prefs.getString(LessonCollection.storageKey), isNull);
    platform.fail = false;
    expect(
      await Future.wait(
        List.generate(5, (_) => book.answer(first, correct: true)),
      ),
      everyElement(true),
    );
    expect(platform.maxActive, 1);
    expect(book.acquired.length, 1);
    expect(book.result(first).correct, 5);
    expect(prefs.getString('legacy'), 'keep');
  });

  test(
    'future or malformed collection data stays intact and blocks overwrites',
    () async {
      final prefs = await SharedPreferences.getInstance();
      for (final raw in [
        '{bad',
        '{"version":99,"cards":{}}',
        '{"version":1,"cards":{"x":{"correct":1,"wrong":0}}}',
      ]) {
        await prefs.setString(LessonCollection.storageKey, raw);
        final book = LessonCollection(prefs);
        expect(await book.answer(first, correct: true), false);
        expect(book.acquired, isEmpty);
        expect(prefs.getString(LessonCollection.storageKey), raw);
        book.dispose();
      }
    },
  );

  test('phase completion requires every card, preserves old completion and stays category-specific', () async {
    final prefs = await SharedPreferences.getInstance();
    final legacy = jsonEncode({
      'version': 2,
      'categories': {
        'stay': [2],
      },
    });
    await prefs.setString(ReadingPositionStore.progressKey, legacy);
    final reading = ReadingPositionStore(prefs);
    addTearDown(reading.dispose);
    final cards = lessonCards(travelCatalog, 'cafe', 0);
    for (final card in cards.take(cards.length - 1)) {
      await reading.collection.answer(card, correct: true);
    }
    expect(reading.completedPhases('cafe'), isEmpty);
    await reading.collection.answer(cards.last, correct: true);
    expect(reading.completedPhases('cafe'), {0});
    expect(reading.completedPhases('stay'), {2});
    expect(reading.completedPhases('restaurant'), isEmpty);
    expect(prefs.getString(ReadingPositionStore.progressKey), legacy);
    final restored = ReadingPositionStore(prefs);
    addTearDown(restored.dispose);
    expect(restored.completedPhases('cafe'), {0});
  });

  test('bookmarks restore independent card, phase and conversation section after restart', () async {
    final prefs = await SharedPreferences.getInstance();
    final reading = ReadingPositionStore(prefs);
    await Future.wait([
      reading.record(
        const ReadingPosition(
          'cafe',
          2,
          item: 1,
          conversationSection: 'dialogues',
          offset: 80,
        ),
      ),
      reading.record(const ReadingPosition('restaurant', 1, item: 4)),
    ]);
    reading.dispose();
    await prefs.reload();
    final restored = ReadingPositionStore(prefs);
    addTearDown(restored.dispose);
    expect(restored.value!.categoryId, 'restaurant');
    expect(restored.forCategory('restaurant')!.item, 4);
    expect(restored.forCategory('cafe')!.item, 1);
    expect(restored.forCategory('cafe')!.conversationSection, 'dialogues');
    expect(restored.forCategory('cafe')!.offset, 80);
    expect(restored.collection.acquired, isEmpty);
  });

  test('all cards yield one source-backed answer and distinct choices in all six locales', () async {
    for (final locale in uiLocales) {
      final l = await AppLocalizations.delegate.load(locale);
      for (final phase in [0, 1, 2]) {
        for (final section
            in phase == 2 ? ['expressions', 'dialogues'] : ['expressions']) {
          final pool = [
            for (final c in travelCategories)
              ...lessonCards(travelCatalog, c.id, phase, section: section),
          ];
          String label(LessonCard c) {
            final field = c.dialogue != null
                ? 'title'
                : phase == 2
                ? 'exampleMeaning'
                : 'meaning';
            final key =
                'content_${c.contentId.replaceAll(RegExp('[^A-Za-z0-9_]'), '_')}_$field';
            expect(englishMessagesByKey, contains(key));
            return translateKey(l, key);
          }

          for (final card in pool) {
            final q = LessonQuestion.create(card, pool, label)!;
            expect(q.options.length, inInclusiveRange(2, 3));
            expect(q.options.where((c) => q.isCorrect(c.key)).length, 1);
            expect(q.options.map(label).toSet().length, q.options.length);
            expect(q.isCorrect(card.key), true);
          }
        }
      }
      for (final key in englishMessagesByKey.keys.where(
        (k) => k.startsWith('c') && !k.startsWith('content_'),
      )) {
        expect(translateKey(l, key, args: ['3']), isNot(contains('{p')));
      }
    }
  });
}
