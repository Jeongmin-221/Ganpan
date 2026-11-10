// Card images: files, real-photo licences, AI provenance and display paths.
import 'dart:io';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crypto/crypto.dart';
import 'package:ganpan/data/card_photo.dart';
import 'package:ganpan/data/card_photos.dart';
import 'package:ganpan/data/sign_curriculum.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/reading/integrated_cards.dart';
import 'package:ganpan/reading/reading_position.dart';
import 'package:ganpan/reference/reference_lesson_grid.dart';
import 'package:ganpan/voice_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Voice extends VoiceService {
  @override
  Future<void> say(String text) async {}
  @override
  Future<void> stop() async {}
}

void main() {
  final allCards = [
    for (final c in travelCategories) ...integratedCards(travelCatalog, c.id),
  ];

  test('every photo is bundled, decodable and 4:3', () async {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('- assets/photos/'));
    for (final photo in cardPhotos.values) {
      final file = File(photo.asset);
      expect(file.existsSync(), isTrue, reason: photo.asset);
      final codec = await ui.instantiateImageCodec(file.readAsBytesSync());
      final frame = await codec.getNextFrame();
      expect(
        frame.image.width * 3,
        frame.image.height * 4,
        reason: photo.asset,
      );
      expect(file.lengthSync(), lessThan(200 * 1024), reason: photo.asset);
    }
  });

  test('real photo licences and AI provenance stay distinct', () {
    final allowed = RegExp(r'^(CC0 1\.0|Public domain|CC BY(-SA)? [0-9.]+)$');
    for (final photo in cardPhotos.values) {
      if (photo.aiGenerated) {
        expect(photo.credit, 'AI 생성 학습 이미지');
        expect(photo.license, 'AI-generated');
        expect(photo.author, 'OpenAI image generation');
        expect(
          photo.licenseUrl,
          'https://openai.com/policies/row-terms-of-use/',
        );
        expect(photo.source, photo.licenseUrl);
        continue;
      }
      expect(photo.license, matches(allowed), reason: photo.asset);
      expect(photo.license, isNot(contains('NC')));
      expect(photo.license, isNot(contains('ND')));
      expect(photo.licenseUrl, startsWith('https://creativecommons.org/'));
      expect(photo.source, startsWith('https://'));
      expect(photo.author.trim(), isNotEmpty);
    }
  });

  test(
    'status matches authored cards, reviewed files and preserved real photos',
    () {
      final status = jsonDecode(
        File('docs/CARD_PHOTO_STATUS.json').readAsStringSync(),
      ) as Map;
      final ledger = jsonDecode(
        File('docs/AI_CARD_PHOTO_BATCHES.json').readAsStringSync(),
      ) as Map;
      final authored = {for (final card in allCards) card.key: card};
      final rows = status['cards'] as List;
      // The ledger keeps every image row of the earlier 115-card layout.
      expect(rows.length, 115);
      final keys = rows
          .map((row) => '${row['category']}/${row['cardId']}')
          .toSet();
      expect(keys, containsAll(authored.keys));
      expect(keys.difference(authored.keys.toSet()), retiredCards.keys.toSet());
      for (final row in rows) {
        final card = authored['${row['category']}/${row['cardId']}'];
        if (card == null) continue;
        final korean =
            card.sign?.ko ??
            (card.dialogue == null
                ? card.words.first.ko
                : travelCatalog.lineText(card.dialogue!.lines.first));
        expect(row['korean'], korean, reason: card.key);
        if (row['photo'] != null &&
            card.photoReview != PhotoReview.replace &&
            !signLessonPhotoOverrides.containsKey(card.sign?.id)) {
          expect(
            cardPhoto(card)?.asset,
            row['photo']['asset'],
            reason: card.key,
          );
        }
      }
      for (final entry in (ledger['baselineRealPhotos'] as Map).entries) {
        expect(
          sha256
              .convert(File(entry.key as String).readAsBytesSync())
              .toString(),
          entry.value,
        );
      }
      final images = ledger['images'] as Map;
      expect(
        images.values.map((image) => image['sha256']).toSet().length,
        images.length,
      );
      for (final image in images.values) {
        final photo = cardPhotos[image['manifestKey']]!;
        expect(photo.aiGenerated, isTrue);
        expect(
          sha256.convert(File(photo.asset).readAsBytesSync()).toString(),
          image['sha256'],
        );
        expect(image['review']['koreanExact'], isTrue);
        expect(image['review']['optimizedVisualChecked'], isTrue);
        expect(image['review']['thumbnailRecognizable'], isTrue);
        final codecSize = image['size'] as List;
        expect(codecSize, [800, 600]);
      }
      expect(status['summary']['uniqueAiGeneratedImages'], images.length);
      expect(images.length, 80);
      expect(rows.where((row) => row['status'] == 'ai_generated').length, 88);
      expect(
        rows.where((row) => row['status'].startsWith('real_photo')).length,
        27,
      );
      expect(rows.every((row) => row['photo'] != null), isTrue);
      expect(cardPhotos.values.where((p) => !p.aiGenerated).length, 18);
    },
  );

  test('photos belong to real cards or signs, and cards find them', () {
    // Photos of retired cards stay bundled and registered, unused.
    final ids = {
      for (final card in allCards) ...[card.id, ?card.sign?.id],
      for (final key in retiredCards.keys) key.split('/').skip(1).join('/'),
      for (final key in retiredCards.keys) key.split('/').last,
    };
    for (final id in cardPhotos.keys) {
      expect(ids, contains(id), reason: id);
    }
    for (final card in allCards) {
      expect(
        cardPhoto(card),
        card.photoReview == PhotoReview.replace
            ? null
            : signLessonPhotoOverrides[card.sign!.id] ??
                  cardPhotos[card.sign!.id],
        reason: card.key,
      );
    }
  });

  testWidgets('the credit list is registered for the licence page', (t) async {
    registerCardPhotoLicenses();
    final entries = await LicenseRegistry.licenses.toList();
    final photos = entries.where((e) => e.packages.contains('Card photos'));
    expect(
      photos.length,
      {
        ...cardPhotos.values.map((p) => p.asset),
        ...signLessonPhotoOverrides.values.map((p) => p.asset),
      }.length,
    );
  });

  for (final sample in [
    ('transport', 'sign/sign:exit'),
    ('sightseeing', 'sign/sign:museum'),
    ('restaurant', 'sign/sign:restaurant'),
    ('everyday', 'sign/sign:no-smoking'),
  ]) {
    testWidgets(
      'grid and lesson share the image and correct credit: ${sample.$2}',
      (t) async {
        SharedPreferences.setMockInitialValues({});
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              const MethodChannel('flutter_tts'),
              (c) async => c.method == 'getVoices' ? [] : 1,
            );
        t.view.physicalSize = const Size(390, 844);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        final prefs = await SharedPreferences.getInstance();
        final reading = ReadingPositionStore(prefs);
        addTearDown(reading.dispose);
        final cards = integratedCards(travelCatalog, sample.$1);
        final index = cards.indexWhere((card) => card.id == sample.$2);
        expect(index, greaterThanOrEqualTo(0));
        final picture = cardPhoto(cards[index])!;
        await t.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: ReferenceLessonGrid(
              category: travelCatalog.category(sample.$1)!,
              store: LearningStore(prefs),
              reading: reading,
              voice: _Voice(),
            ),
          ),
        );
        await t.pumpAndSettle();
        final gridFinder = find.byKey(const ValueKey('lesson-card-grid'));
        final grid = t.widget<GridView>(gridFinder);
        expect(
          (grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount)
              .crossAxisCount,
          3,
        );
        final tile = find.byKey(ValueKey('grid-card-$index'));
        await t.scrollUntilVisible(
          tile,
          200,
          scrollable: find.descendant(
            of: gridFinder,
            matching: find.byType(Scrollable),
          ),
        );
        await t.pumpAndSettle();
        final photo = find.byKey(ValueKey('card-photo-${picture.asset}'));
        expect(find.descendant(of: tile, matching: photo), findsOneWidget);
        expect(
          find.descendant(
            of: tile,
            matching: find.byKey(const ValueKey('grid-card-ai')),
          ),
          picture.aiGenerated ? findsOneWidget : findsNothing,
        );
        expect(find.byKey(const ValueKey('card-photo-credit')), findsNothing);
        await t.tap(tile);
        await t.pumpAndSettle();
        expect(photo, findsOneWidget);
        expect(
          find.text(
            picture.aiGenerated
                ? uiKey(t.element(photo), 'rSignPhotoCaption')
                : picture.credit,
          ),
          findsOneWidget,
        );
        expect(t.takeException(), isNull);
      },
    );
  }
}
