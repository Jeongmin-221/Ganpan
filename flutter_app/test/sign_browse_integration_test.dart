import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/data/refreshed_sign_photos.dart';
import 'package:ganpan/data/sign_curriculum.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/l10n/content_catalog.dart';
import 'package:ganpan/l10n/content_localization.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/reading/category_learning_store.dart';
import 'package:ganpan/reading/integrated_cards.dart';
import 'package:ganpan/reading/reading_position.dart';
import 'package:ganpan/reference/reference_catalog.dart';
import 'package:ganpan/reference/reference_integrated_card.dart';
import 'package:ganpan/reference/reference_lesson.dart';
import 'package:ganpan/voice_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/travel_navigation.dart';

class _Voice extends VoiceService {
  final spoken = <String>[];
  int stops = 0;
  @override
  Future<void> say(String text) async => spoken.add(text);
  @override
  Future<void> stop() async {
    stops++;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final catalog = travelCatalog;
  final cards = [
    for (final c in catalog.categories) ...integratedCards(catalog, c.id),
  ];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('flutter_tts'),
      (c) async => c.method == 'getVoices' ? [] : 1,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugin.csdcorp.com/speech_to_text'),
      (_) async => false,
    );
  });

  test('the browser has exactly the38current cards and identical curriculum content', () {
    expect(cards, hasLength(38));
    expect(
      catalog.lessonSigns().map((w) => w.id).toSet(),
      cards.map((c) => c.sign!.id).toSet(),
    );
    const counts = {
      'restaurant': 4,
      'cafe': 3,
      'transport': 7,
      'shopping': 5,
      'stay': 3,
      'directions': 5,
      'sightseeing': 5,
      'everyday': 6,
    };
    for (final category in counts.entries) {
      expect(catalog.lessonSigns(category.key), hasLength(category.value));
    }
    for (final learning in cards) {
      final browse = integratedSignCard(catalog, learning.sign!.id)!;
      final source = signCurriculum.firstWhere((s) => s.key == learning.key);
      expect(browse.key, learning.key);
      expect(cardPhoto(browse)?.asset, cardPhoto(learning)?.asset);
      expect(cardPhoto(browse), isNotNull, reason: source.key);
      expect(browse.sign!.ko, learning.sign!.ko);
      expect(cardLesson(browse).words.map((w) => w.id), source.words);
      expect(browse.dialogue?.id, source.dialogueId);
      expect(
        browse.dialogue!.lines.map(catalog.lineText),
        learning.dialogue!.lines.map(catalog.lineText),
      );
      expect(cardParts(browse), ['sign', 'words', 'dialogue', 'quiz']);
      expect(browse.quiz, isNotNull);
    }
    for (final id in [
      'sign:coffee',
      'sign:gimbap',
      'sign:takeaway',
      'sign:breakfast',
    ]) {
      expect(integratedSignCard(catalog, id), isNull, reason: id);
    }
  });

  test('all8reviewed replacements are decodable bundled4:3photos with preserved sources', () async {
    expect(refreshedSignPhotos, hasLength(8));
    final ledger = jsonDecode(
      File('docs/SIGN_PHOTO_REFRESH_2026-11-11.json').readAsStringSync(),
    );
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('- assets/photos/'));
    for (final row in ledger['images']) {
      final photo = refreshedSignPhotos[row['signId']]!;
      final bytes = File(photo.asset).readAsBytesSync();
      expect(sha256.convert(bytes).toString(), row['sha256']);
      expect(bytes.length, lessThan(200 * 1024));
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      expect([frame.image.width, frame.image.height], [800, 600]);
      frame.image.dispose();
      codec.dispose();
      expect(File(row['previousAsset']).existsSync(), true);
      expect(photo.aiGenerated, true);
      expect(photo.license, 'AI-generated');
      expect(
        (row['review'] as Map).values.whereType<bool>(),
        everyElement(true),
      );
      final card = integratedSignCard(catalog, row['signId'])!;
      expect(cardPhoto(card), photo);
      expect(signLessonPhoto(row['signId']), photo);
      expect(testPhoto(card), photo);
      expect(card.photoReview, PhotoReview.verified);
    }
  });

  test('six locales contain every sign,place,word,dialogue and speaker resource used in detail', () async {
    for (final locale in uiLocales) {
      final suffix = switch (localeId(locale)) {
        'en' => 'en',
        'ko-KR' => 'ko_KR',
        'ja-JP' => 'ja_JP',
        'zh-CN' => 'zh_Hans_CN',
        'zh-TW' => 'zh_Hant_TW',
        _ => 'zh_Hant_HK',
      };
      final arb = jsonDecode(
        File('lib/l10n/app_$suffix.arb').readAsStringSync(),
      ) as Map;
      void field(String id, String name) {
        final key = contentMessageKeys[id]?[name];
        expect(key, isNotNull, reason: '${localeId(locale)} $id/$name');
        expect(arb[key], isA<String>());
        expect((arb[key] as String).trim(), isNotEmpty);
      }

      for (final card in cards) {
        field(card.sign!.id, 'meaning');
        if (card.sign!.context.isNotEmpty) field(card.sign!.id, 'context');
        if (card.sign!.note.isNotEmpty) field(card.sign!.id, 'note');
        for (final word in card.words) {
          field(word.id, 'meaning');
        }
        final dialogue = card.dialogue!;
        field(dialogue.id, 'title');
        for (final line in dialogue.lines) {
          if (line.wordId case final id?) {
            field(id, 'exampleMeaning');
          } else {
            field(line.id!, 'meaning');
          }
        }
      }
      for (final key in [
        'uStepWords',
        'sPhaseConversation',
        'uStartLearning',
        'rSignPhotoCaption',
        'rWordListen',
      ]) {
        expect((arb[key] as String).trim(), isNotEmpty);
      }
    }
  });

  Future<void> mount(
    WidgetTester t,
    Widget child,
    Locale locale, {
    double scale = 1,
  }) async {
    await t.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: uiLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: child,
      ),
    );
    await t.pumpAndSettle();
  }

  for (final locale in uiLocales) {
    testWidgets(
      'cafe detail reuses selected-language words and conversation:${localeId(locale)}',
      (t) async {
        t.view.physicalSize = const Size(384, 832);
        t.view.devicePixelRatio = 1;
        addTearDown(t.view.resetPhysicalSize);
        addTearDown(t.view.resetDevicePixelRatio);
        final prefs = await SharedPreferences.getInstance();
        final store = LearningStore(prefs);
        final voice = _Voice();
        final reading = ReadingPositionStore(prefs);
        addTearDown(store.dispose);
        addTearDown(voice.dispose);
        addTearDown(reading.dispose);
        final card = integratedSignCard(catalog, 'sign:cafe')!;
        await reading.integrated.completePart('cafe', card.id, 'sign');
        final original = {for (final k in prefs.getKeys()) k: prefs.get(k)};
        await mount(
          t,
          ReferenceSignDetail(
            word: card.sign!,
            store: store,
            voice: voice,
            onLearn: () {},
          ),
          locale,
        );
        expect(find.byType(CardPicture), findsOneWidget);
        final context = t.element(find.byType(ReferenceSignDetail));
        expect(find.text(uiKey(context, 'rSignPhotoCaption')), findsOneWidget);
        for (final word in card.words) {
          expect(
            find.byKey(ValueKey('sign-detail-word-${word.id}')),
            findsOneWidget,
          );
          expect(find.text(wordMeaning(context, word)), findsWidgets);
        }
        for (final line in card.dialogue!.lines) {
          expect(
            find.byKey(ValueKey('sign-detail-line-${line.id}')),
            findsOneWidget,
          );
          expect(find.text(catalog.lineText(line)), findsWidgets);
          expect(
            find.text(dialogueMeaning(context, line, catalog)),
            findsWidgets,
          );
        }
        expect(
          {for (final k in prefs.getKeys()) k: prefs.get(k)},
          original,
          reason: 'Browsing must not change completed parts, bookmarks, settings or rewards',
        );
        expect(t.takeException(), isNull);
      },
    );
  }

  testWidgets('narrow large-text detail keeps TTS and study controls usable', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 694);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    final prefs = await SharedPreferences.getInstance();
    final store = LearningStore(prefs);
    final voice = _Voice();
    addTearDown(store.dispose);
    addTearDown(voice.dispose);
    final card = integratedSignCard(catalog, 'sign:elevator')!;
    var learns = 0;
    await mount(
      t,
      ReferenceSignDetail(
        word: card.sign!,
        store: store,
        voice: voice,
        onLearn: () => learns++,
      ),
      const Locale('ko', 'KR'),
      scale: 2,
    );
    for (final key in [
      'sign-detail-audio',
      'sign-detail-word-audio-${card.words.first.id}',
      'sign-detail-line-audio-${card.dialogue!.lines.first.id}',
    ]) {
      final target = find.byKey(ValueKey(key));
      await t.ensureVisible(target);
      await t.pumpAndSettle();
      for (var i = 0; i < 3; i++) {
        await t.tap(target);
        await t.pump();
      }
      expect(t.getSize(target).shortestSide, greaterThanOrEqualTo(48));
    }
    expect(voice.spoken.toSet(), {
      card.sign!.ko,
      card.words.first.ko,
      catalog.lineText(card.dialogue!.lines.first),
    });
    await t.tap(find.byKey(const ValueKey('learn-this-sign')));
    await t.pumpAndSettle();
    expect(learns, 1);
    expect(voice.stops, greaterThanOrEqualTo(1));
    expect(t.takeException(), isNull);
  });

  for (final sample in [('cafe', 'sign:cafe'), ('stay', 'sign:elevator')]) {
    testWidgets('browser opens the exact four-step lesson:${sample.$2}', (
      t,
    ) async {
      t.view.physicalSize = const Size(384, 832);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      final prefs = await SharedPreferences.getInstance();
      final store = LearningStore(prefs);
      addTearDown(store.dispose);
      final prior = CategoryLearningStore(prefs);
      final earlier = integratedCards(catalog, 'restaurant').first;
      for (final part in cardParts(earlier)) {
        await prior.completePart('restaurant', earlier.id, part);
      }
      prior.dispose();
      await t.pumpWidget(GanpanApp(store: store));
      await t.pumpAndSettle();
      await tapVisible(t, mainTab(3));
      await tapVisible(t, find.byKey(ValueKey('sign-filter-${sample.$1}')));
      await tapVisible(t, find.byKey(ValueKey('browse-${sample.$2}')));
      final detail = t.widget<ReferenceSignDetail>(
        find.byType(ReferenceSignDetail),
      );
      final photo = cardPhoto(detail.card!)!;
      expect(find.byKey(ValueKey('card-photo-${photo.asset}')), findsOneWidget);
      final before = prefs.getString(CategoryLearningStore.key);
      await tapVisible(t, find.byKey(const ValueKey('learn-this-sign')));
      final lesson = t.widget<ReferenceLesson>(find.byType(ReferenceLesson));
      expect(lesson.category.id, sample.$1);
      expect(lesson.initialSignId, sample.$2);
      expect(find.byKey(const ValueKey('lesson-step-sign')), findsOneWidget);
      expect(cardParts(detail.card!), ['sign', 'words', 'dialogue', 'quiz']);
      expect(find.byKey(ValueKey('card-photo-${photo.asset}')), findsOneWidget);
      final study = lesson.reading.integrated;
      expect(study.completed('restaurant'), {earlier.id});
      expect(study.completed(sample.$1), isEmpty);
      expect(study.partsDone(sample.$1, detail.card!), isEmpty);
      expect(before, isNotNull);
      for (var i = 0; i < 3; i++) {
        await tapVisible(t, find.byKey(const ValueKey('lesson-step-next')));
      }
      expect(find.byKey(const ValueKey('lesson-step-quiz')), findsOneWidget);
      expect(study.partsDone(sample.$1, detail.card!), hasLength(3));
      expect(study.completed(sample.$1), isEmpty);
      expect(study.completed('restaurant'), {earlier.id});
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
      await t.pumpAndSettle();
    });
  }
}
