import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/l10n/localization.dart';
import 'package:ganpan/l10n/ui_messages.dart';
import 'package:ganpan/reference/reference_catalog.dart';
import 'package:ganpan/theme/category_theme.dart';
import 'package:ganpan/widgets/category_scenery.dart';
import 'package:ganpan/widgets/sign_photo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'every existing sign path is bundled with exact Android casing and decodes',
    (t) async {
      final bundled = (await AssetManifest.loadFromAssetBundle(rootBundle))
          .listAssets()
          .toSet();
      final paths = travelCatalog.signs.map((s) => s.image).toSet();
      expect(paths, isNot(contains(null)));
      await t.runAsync(() async {
        for (final path in paths.cast<String>()) {
          expect(bundled, contains(path), reason: path);
          expect(File(path).existsSync(), true, reason: path);
          if (path.endsWith('.svg')) {
            expect(
              (await SvgAssetLoader(path).loadBytes(null)).lengthInBytes,
              greaterThan(100),
            );
          } else {
            final bytes = await rootBundle.load(path);
            final codec = await ui.instantiateImageCodec(
              bytes.buffer.asUint8List(),
            );
            final frame = await codec.getNextFrame();
            expect(frame.image.width, 512);
            expect(frame.image.height, 512);
            frame.image.dispose();
            codec.dispose();
          }
        }
      });
    },
  );
  testWidgets(
    'photo pixels and transport landmarks actually paint; missing photos have a compact readable fallback',
    (t) async {
      t.view.physicalSize = const Size(390, 844);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      for (final sample in ['sign', 'transport']) {
        final key = GlobalKey();
        await t.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: RepaintBoundary(
                key: key,
                child: sample == 'sign'
                    ? ReferenceSignArt(
                        word: travelCatalog.sign('cafe', 'sign:coffee')!,
                        height: 240,
                      )
                    : WorldScenery(visual: CategoryVisuals.forId('transport')),
              ),
            ),
          ),
        );
        await t.runAsync(() async {
          await Future<void>.delayed(const Duration(milliseconds: 30));
        });
        await t.pumpAndSettle();
        await t.runAsync(() async {
          final picture =
              await (key.currentContext!.findRenderObject()
                      as RenderRepaintBoundary)
                  .toImage();
          final data = await picture.toByteData(
            format: ui.ImageByteFormat.rawRgba,
          );
          final pixels = data!.buffer.asUint32List();
          final colors = <int>{
            for (var i = 0; i < pixels.length; i += 17) pixels[i],
          };
          expect(colors.length, greaterThan(sample == 'sign' ? 100 : 20));
          picture.dispose();
        });
        expect(t.takeException(), isNull);
      }
      final missing = travelCatalog.wordsFor('cafe').first;
      await t.pumpWidget(
        MaterialApp(
          home: Scaffold(body: SignPhoto(card: missing)),
        ),
      );
      await t.pumpAndSettle();
      expect(t.getSize(find.byType(SignPhoto)).height, 80);
      expect(
        find.byWidgetPredicate((w) => w is LText && w.data == UiMessages.m563),
        findsOneWidget,
      );
      expect(t.takeException(), isNull);
    },
  );
  test('public app labels change without changing application ID, package or version', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest, contains('android:label="Traversation"'));
    final build = File('android/app/build.gradle.kts').readAsStringSync();
    expect(build, contains('com.ganpan.ganpan'));
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains('version: 1.0.0+1'),
    );
    expect(
      File('lib/screens/privacy_about_page.dart').readAsStringSync(),
      contains("Text('Traversation'"),
    );
  });
}
