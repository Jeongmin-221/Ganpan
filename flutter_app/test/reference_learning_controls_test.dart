import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/l10n/message_catalog.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/reading/integrated_cards.dart';
import 'package:ganpan/reading/lesson_collection.dart';
import 'package:ganpan/reading/reading_position.dart';
import 'package:ganpan/reference/reference_lesson.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/travel_navigation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (c) async => c.method == 'getVoices' ? [] : 1,
        );
  });
  test('new integrated copy and existing step resources resolve in all six locales', () async {
    missingTranslationKeys.clear();
    for (final locale in uiLocales) {
      final l = await AppLocalizations.delegate.load(locale);
      for (final key in englishMessagesByKey.keys.where(
        (k) => k.startsWith('u') || k.startsWith('rLesson'),
      )) {
        expect(
          translateKey(l, key, args: ['3', '10', '30']),
          isNot(contains('{p')),
        );
      }
    }
    expect(missingTranslationKeys, isEmpty);
  });
  test('valid previous reading phases and earned cards survive integrated learning without reinterpretation', () async {
    final prefs = await SharedPreferences.getInstance();
    final position = jsonEncode({
      'version': 1,
      'categoryId': 'cafe',
      'step': 0,
      'item': 1,
      'offset': 0,
    });
    final phases = jsonEncode({
      'version': 2,
      'categories': {
        'cafe': [0],
      },
    });
    final collection = jsonEncode({
      'version': 1,
      'cards': {
        'cafe/0/signs/sign:coffee': {
          'correct': 1,
          'wrong': 0,
          'acquiredAt': '2026-11-09T12:00:00',
        },
      },
    });
    await prefs.setString(ReadingPositionStore.key, position);
    await prefs.setString(ReadingPositionStore.progressKey, phases);
    await prefs.setString(LessonCollection.storageKey, collection);
    final reading = ReadingPositionStore(prefs);
    addTearDown(reading.dispose);
    expect(reading.value!.step, 1);
    expect(reading.completedPhases('cafe'), {0});
    expect(reading.collection.acquired.length, 1);
    expect(reading.integrated.progress('cafe'), 0);
    expect(reading.integrated.earned('cafe'), isEmpty);
    await reading.integrated.complete(
      'cafe',
      reading.integrated.cards('cafe').first.id,
    );
    expect(prefs.getString(ReadingPositionStore.key), position);
    expect(prefs.getString(ReadingPositionStore.progressKey), phases);
    expect(prefs.getString(LessonCollection.storageKey), collection);
  });
  testWidgets(
    'old word bookmarks map to an integrated card, then new card bookmarks take precedence on restart',
    (t) async {
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final prefs = await SharedPreferences.getInstance();
      final old = ReadingPositionStore(prefs);
      await old.record(
        const ReadingPosition('cafe', 1, item: 2, sourceSignId: 'sign:coffee'),
      );
      old.dispose();
      final raw = prefs.getString(ReadingPositionStore.key);
      final store = LearningStore(prefs);
      addTearDown(store.dispose);
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      await tapVisible(t, find.byKey(const ValueKey('home-continue')));
      final cards = integratedCards(travelCatalog, 'cafe');
      final word = travelCatalog.relatedWordsForSign('sign:coffee')[2];
      final expected = cards.indexWhere(
        (c) => c.words.any((w) => w.id == word.id),
      );
      Finder shown(int i) => find.byKey(ValueKey('lesson-card-${cards[i].id}'));
      expect(shown(expected), findsOneWidget);
      // Back to the card grid, then study the last card instead.
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      await openGridCard(t, cards.length - 1);
      expect(shown(cards.length - 1), findsOneWidget);
      expect(prefs.getString(ReadingPositionStore.key), raw);
      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      await tapVisible(t, find.byKey(const ValueKey('home-continue')));
      expect(find.byType(ReferenceLesson), findsOneWidget);
      expect(shown(cards.length - 1), findsOneWidget);
      expect(prefs.getString(ReadingPositionStore.key), raw);
      expect(t.takeException(), isNull);
    },
  );
}
