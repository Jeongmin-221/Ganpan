// Real photos on learning cards: files, licences and where they are shown.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/data/card_photo.dart';
import 'package:ganpan/data/card_photos.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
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

  test('only commercially reusable licences, with source and author', () {
    final allowed = RegExp(r'^(CC0 1\.0|Public domain|CC BY(-SA)? [0-9.]+)$');
    for (final photo in cardPhotos.values) {
      expect(photo.license, matches(allowed), reason: photo.asset);
      expect(photo.license, isNot(contains('NC')));
      expect(photo.license, isNot(contains('ND')));
      expect(photo.licenseUrl, startsWith('https://creativecommons.org/'));
      expect(photo.source, startsWith('https://'));
      expect(photo.author.trim(), isNotEmpty);
    }
  });

  test('photos belong to real cards or signs, and cards find them', () {
    final ids = {
      for (final card in allCards) ...[card.id, ?card.sign?.id],
    };
    for (final id in cardPhotos.keys) {
      expect(ids, contains(id), reason: id);
    }
    for (final card in allCards.where((c) => c.sign != null)) {
      expect(cardPhoto(card), cardPhotos[card.sign!.id]);
    }
  });

  testWidgets('the credit list is registered for the licence page', (t) async {
    registerCardPhotoLicenses();
    final entries = await LicenseRegistry.licenses.toList();
    final photos = entries.where((e) => e.packages.contains('Card photos'));
    expect(photos.length, cardPhotos.values.map((p) => p.asset).toSet().length);
  });

  testWidgets('grid thumbnails and the lesson picture use the real photo', (
    t,
  ) async {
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
    await t.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ReferenceLessonGrid(
          category: travelCatalog.category('transport')!,
          store: LearningStore(prefs),
          reading: reading,
          voice: _Voice(),
        ),
      ),
    );
    await t.pumpAndSettle();
    final exit = cardPhotos['sign:exit']!;
    final photo = find.byKey(ValueKey('card-photo-${exit.asset}'));
    // Thumbnail: the photo, without the credit caption.
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('grid-card-0')),
        matching: photo,
      ),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('card-photo-credit')), findsNothing);
    await t.tap(find.byKey(const ValueKey('grid-card-0')));
    await t.pumpAndSettle();
    // Lesson: the same photo, large, with its author and licence.
    expect(photo, findsOneWidget);
    expect(find.text(exit.credit), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}
