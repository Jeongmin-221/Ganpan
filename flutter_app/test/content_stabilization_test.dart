import 'dart:io';
import 'dart:ui' as drawing;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/data/signs.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/l10n/generated/app_localizations.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/reading/reading_position.dart';
import 'package:ganpan/reference/reference_catalog.dart';
import 'package:ganpan/reference/reference_lesson.dart';
import 'package:ganpan/screens/card_preview.dart';
import 'package:ganpan/screens/category_pages.dart';
import 'package:ganpan/screens/collection_page.dart';
import 'package:ganpan/screens/quiz_page.dart';
import 'package:ganpan/theme/app_theme.dart';
import 'package:ganpan/voice_service.dart';
import 'package:ganpan/widgets/sign_photo.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Voice extends VoiceService {
  @override
  Future<void> stop() async {}
}

class _UnavailablePhotos extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) {
    if (key.endsWith('sign-0.jpg')) throw StateError('Test asset unavailable');
    return rootBundle.load(key);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const hk = Locale.fromSubtags(
    languageCode: 'zh',
    scriptCode: 'Hant',
    countryCode: 'HK',
  );
  final focus = [
    for (final id in ['coffee', 'takeaway', 'checkout'])
      signCards.firstWhere((w) => w.id == 'sign:$id'),
  ];
  const noteKey = 'content_sign_gimbap_note';
  const checkoutKeys = [
    'm039',
    'm143',
    'content_checkout_exampleMeaning',
    'content_sign_checkout_exampleMeaning',
  ];
  const expectedNotes = {
    'zh-CN': '紫菜包饭是用紫菜包裹米饭和馅料制成的韩国食物。写有「김밥」的招牌通常表示这是一家提供简餐的小店。',
    'zh-TW': '韓式海苔飯捲是用海苔包裹米飯和餡料製成的韓國食物。寫著「김밥」的招牌通常表示這是一家提供簡餐的小店。',
    'zh-HK': '紫菜包飯是用紫菜包裹米飯和餡料製成的韓國食物。寫着「김밥」的招牌通常表示這是一間供應簡餐的小店。',
  };
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (_) async => 1,
        );
  });
  Future<void> mount(
    WidgetTester t,
    Widget child, {
    Locale locale = const Locale('en'),
  }) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(
      MaterialApp(
        key: UniqueKey(),
        theme: ganpanTheme(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: uiLocales,
        home: child,
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> reveal(WidgetTester t, Finder target) async {
    if (target.evaluate().isEmpty) {
      await t.scrollUntilVisible(
        target,
        180,
        scrollable: find.byType(Scrollable).first,
      );
    }
    await Scrollable.ensureVisible(t.element(target), alignment: .5);
    await t.pumpAndSettle();
  }

  test(
    'D05/D12 exact regional resources, legacy bridges and Korean sources agree',
    () async {
      missingTranslationKeys.clear();
      for (final locale in uiLocales) {
        final l = await AppLocalizations.delegate.load(locale);
        final id = localeId(locale);
        if (expectedNotes.containsKey(id)) {
          expect(translateKey(l, noteKey), expectedNotes[id]);
          expect(translateKey(l, 'm133'), expectedNotes[id]);
          expect(
            expectedNotes[id]!.split('。').where((s) => s.isNotEmpty).length,
            2,
          );
        }
        if (['zh-CN', 'zh-TW', 'zh-HK'].contains(id)) {
          for (final key in checkoutKeys) {
            expect(translateKey(l, key), switch (id) {
              'zh-HK' => '麻煩結帳。',
              'zh-TW' => '麻煩幫我結帳。',
              _ => '我想结账。',
            });
          }
        }
      }
      expect(missingTranslationKeys, isEmpty);
      expect(travelCatalog.word('checkout')!.example, '계산해 주세요.');
      expect(focus.map((w) => w.ko), ['커피', '포장', '계산']);
      for (final category in ['restaurant', 'cafe', 'shopping']) {
        expect(
          travelCatalog
              .wordsFor(category)
              .where((w) => w.id == 'checkout')
              .length,
          1,
        );
        expect(
          travelCatalog
              .signsFor(category)
              .where((w) => w.id == 'sign:checkout')
              .length,
          1,
        );
      }
    },
  );

  testWidgets(
    'D05 notes and D12 requests reach new detail, lesson and preserved preview',
    (t) async {
      final store = LearningStore(await SharedPreferences.getInstance()),
          voice = _Voice();
      final reading = ReadingPositionStore(store.prefs);
      addTearDown(store.dispose);
      addTearDown(voice.dispose);
      addTearDown(reading.dispose);
      final gimbap = signCards.firstWhere((w) => w.id == 'sign:gimbap');
      for (final locale in uiLocales.where(
        (l) => expectedNotes.containsKey(localeId(l)),
      )) {
        await mount(
          t,
          ReferenceSignDetail(
            word: gimbap,
            store: store,
            voice: voice,
            onLearn: () {},
          ),
          locale: locale,
        );
        final text = find.text(expectedNotes[localeId(locale)]!);
        await reveal(t, text);
        expect(text, findsOneWidget);
        expect(find.text(gimbap.ko), findsWidgets);
      }
      final checkout = focus.last;
      await mount(
        t,
        ReferenceSignDetail(
          word: checkout,
          store: store,
          voice: voice,
          onLearn: () {},
        ),
        locale: hk,
      );
      await reveal(t, find.text('麻煩結帳。'));
      expect(find.text('계산해 주세요.'), findsOneWidget);
      await mount(
        t,
        ReferenceLesson(
          category: travelCatalog.category('shopping')!,
          store: store,
          voice: voice,
          reading: reading,
          initialStep: 2,
        ),
        locale: hk,
      );
      await reveal(t, find.text('麻煩結帳。'));
      expect(find.text('계산해 주세요.'), findsOneWidget);
      await mount(
        t,
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () =>
                  showCardPreview(context, checkout, voice, store: store),
              child: const Text('preview fixture'),
            ),
          ),
        ),
        locale: hk,
      );
      await t.tap(find.text('preview fixture'));
      await t.pumpAndSettle();
      await reveal(t, find.text('麻煩結帳。'));
      expect(find.text('계산해 주세요.'), findsOneWidget);
      expect(find.text('麻煩幫我付款。'), findsNothing);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'D15 existing asset focus is visible without a badge in card and quiz proportions',
    (t) async {
      // These text bounds were read directly from the existing 512px assets.
      const wordBounds = {
        'sign:coffee': Rect.fromLTRB(185, 95, 402, 205),
        'sign:takeaway': Rect.fromLTRB(177, 396, 233, 422),
        'sign:checkout': Rect.fromLTRB(332, 325, 382, 350),
      };
      for (final card in focus) {
        final region = signPhotoRegions[card.id];
        if (region != null) {
          expect(region.asset, card.image);
          expect(
            region.left + region.width,
            lessThanOrEqualTo(region.sourceWidth),
          );
          expect(
            region.top + region.height,
            lessThanOrEqualTo(region.sourceHeight),
          );
          expect(
            Rect.fromLTWH(
              region.left,
              region.top,
              region.width,
              region.height,
            ).contains(wordBounds[card.id]!.center),
            true,
          );
        }
        for (final thumbnail in [true, false]) {
          final boundary = GlobalKey();
          await mount(
            t,
            Scaffold(
              body: Center(
                child: SizedBox(
                  width: thumbnail ? 169 : 340,
                  child: RepaintBoundary(
                    key: boundary,
                    child: SignPhoto(
                      card: card,
                      height: thumbnail ? 118 : 200,
                      label: false,
                      fit: thumbnail ? BoxFit.cover : BoxFit.contain,
                      alignment: thumbnail
                          ? Alignment.topCenter
                          : Alignment.center,
                    ),
                  ),
                ),
              ),
            ),
          );
          await t.runAsync(
            () => precacheImage(
              AssetImage(card.image!),
              t.element(find.byType(SignPhoto)),
            ),
          );
          await t.pumpAndSettle();
          final raw = t.widget<RawImage>(find.byType(RawImage));
          expect(raw.image, isNotNull);
          final image = t.renderObject<RenderImage>(find.byType(RawImage));
          final pane =
              boundary.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final pixelSize = Size(
            raw.image!.width.toDouble(),
            raw.image!.height.toDouble(),
          );
          final fitted = applyBoxFit(raw.fit!, pixelSize, image.size);
          final alignment = raw.alignment.resolve(TextDirection.ltr);
          final source = alignment.inscribe(
            fitted.source,
            Offset.zero & pixelSize,
          );
          final destination = alignment.inscribe(
            fitted.destination,
            Offset.zero & image.size,
          );
          Rect project(Rect region512) {
            final sourceText = Rect.fromLTRB(
              region512.left * pixelSize.width / 512,
              region512.top * pixelSize.height / 512,
              region512.right * pixelSize.width / 512,
              region512.bottom * pixelSize.height / 512,
            );
            final sx = destination.width / source.width,
                sy = destination.height / source.height;
            final local = Rect.fromLTWH(
              destination.left + (sourceText.left - source.left) * sx,
              destination.top + (sourceText.top - source.top) * sy,
              sourceText.width * sx,
              sourceText.height * sy,
            );
            return MatrixUtils.transformRect(image.getTransformTo(pane), local);
          }

          final visible = (Offset.zero & pane.size).inflate(.1),
              text = project(wordBounds[card.id]!);
          expect(
            visible.contains(text.topLeft) &&
                visible.contains(text.bottomRight),
            true,
            reason: '${card.id}/$thumbnail $text in $visible',
          );
          if (region != null) {
            // Do not merely put the correct badge on an unrelated dominant sign.
            final unrelated = project(const Rect.fromLTRB(110, 70, 410, 200));
            expect((Offset.zero & pane.size).overlaps(unrelated), false);
          }
          final context = t.element(find.byType(SignPhoto));
          final semantics = find.bySemanticsLabel(
            ui(context, 'AI sign example. Korean text: ${card.ko}'),
          );
          expect(semantics, findsOneWidget);
          expect(
            t
                .getSemantics(semantics)
                .getSemanticsData()
                .flagsCollection
                .isImage,
            true,
          );
          // Optional three local widget previews, never device captures/assets.
          const previews = String.fromEnvironment('CONTENT_QA_PREVIEW');
          if (previews.isNotEmpty && thumbnail) {
            await t.runAsync(() async {
              final rendered = await pane.toImage();
              final png = await rendered.toByteData(
                format: drawing.ImageByteFormat.png,
              );
              await Directory(previews).create(recursive: true);
              await File('$previews/${card.id.split(':').last}.png')
                  .writeAsBytes(png!.buffer.asUint8List());
              rendered.dispose();
            });
          }
          expect(t.takeException(), isNull);
        }
      }
    },
  );

  testWidgets(
    'D15 collection, quiz, detail and learning keep the same three sign IDs',
    (t) async {
      final store = LearningStore(await SharedPreferences.getInstance()),
          voice = _Voice();
      addTearDown(store.dispose);
      addTearDown(voice.dispose);
      await mount(
        t,
        Scaffold(
          body: CollectionPage(store: store, voice: voice),
        ),
      );
      for (final card in focus) {
        final tile = find.byKey(ValueKey('collect-${card.id}'));
        await reveal(t, tile);
        expect(
          t
              .widget<SignPhoto>(
                find.descendant(of: tile, matching: find.byType(SignPhoto)),
              )
              .card,
          same(card),
        );
      }
      // Existing session fixture avoids changing generation/grading or stored data.
      final session = QuizSession(
        id: 'fixture',
        title: 'Fixture',
        ids: focus.map((w) => w.id).toList(),
        options: [for (final _ in focus) focus.map((w) => w.en).toList()],
      );
      store.quizSessions[session.id] = session;
      for (var i = 0; i < focus.length; i++) {
        session.index = i;
        await mount(
          t,
          QuizPage(store: store, items: focus, sessionId: session.id),
        );
        expect(
          t.widget<SignPhoto>(find.byType(SignPhoto)).card,
          same(focus[i]),
        );
        expect(session.optionId(i, focus[i].en), focus[i].id);
        expect(session.answers, everyElement(isNull));
        await mount(
          t,
          SignDetailPage(
            categoryId: i == 0 ? 'cafe' : 'restaurant',
            signId: focus[i].id,
            catalog: travelCatalog,
            store: store,
            voice: voice,
          ),
        );
        expect(
          t.widget<SignPhoto>(find.byType(SignPhoto)).card,
          same(focus[i]),
        );
        await mount(t, ReferenceSignArt(word: focus[i]));
        expect(t.widget<SignPhoto>(find.byType(SignPhoto)).card, same(focus[i]));
        expect(
          find.bySemanticsLabel(RegExp('Korean text: ${focus[i].ko}')),
          findsOneWidget,
        );
      }
      final reading = ReadingPositionStore(store.prefs);
      addTearDown(reading.dispose);
      await mount(
        t,
        ReferenceLesson(
          category: travelCatalog.category('restaurant')!,
          store: store,
          voice: voice,
          reading: reading,
          initialSignId: 'sign:takeaway',
        ),
      );
      expect(
        t.widget<ReferenceSignArt>(find.byType(ReferenceSignArt)).word.id,
        'sign:takeaway',
      );
      expect(find.text('포장'), findsWidgets);
      expect(store.prefs.getString(LearningStore.currentKey), isNull);
      expect(t.takeException(), isNull);
    },
  );

  testWidgets(
    'D15 unavailable cropped source retains the full readable fallback',
    (t) async {
      await mount(
        t,
        Scaffold(
          body: DefaultAssetBundle(
            bundle: _UnavailablePhotos(),
            child: SignPhoto(card: focus[1]),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Photo unavailable'), findsOneWidget);
      expect(find.text('포장'), findsOneWidget);
      expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
      expect(find.byType(FittedBox), findsNothing);
      expect(t.takeException(), isNull);
    },
  );
}
