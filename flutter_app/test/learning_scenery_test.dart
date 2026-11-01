import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ganpan/data/travel_catalog.dart';
import 'package:ganpan/learning_store.dart';
import 'package:ganpan/main.dart';
import 'package:ganpan/theme/category_theme.dart';
import 'package:ganpan/widgets/category_scenery.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    for (final (family, file) in [
      ('Plus Jakarta Sans', 'PlusJakartaSans'),
      ('Noto Sans KR', 'NotoSansKR'),
    ]) {
      final loader = FontLoader(family);
      for (final weight in [400, 600, 700, 800]) {
        loader.addFont(rootBundle.load('assets/reference/$file-$weight.ttf'));
      }
      await loader.load();
    }
  });

  test(
    'all eight category layer sets compile through the Flutter SVG loader',
    () async {
      expect(travelCategories, hasLength(8));
      for (final category in travelCategories) {
        for (final layer in WorldScenery.layers) {
          final bytes = await SvgAssetLoader(
            CategoryVisuals.forId(category.id).layerAsset(layer),
          ).loadBytes(null);
          expect(
            bytes.lengthInBytes,
            greaterThan(0),
            reason: '${category.id}/$layer',
          );
        }
      }
    },
  );

  testWidgets('category art and controls remain reachable with enlarged text', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (_) async => 1,
        );
    for (final sample in [(390.0, 1.0, 'en'), (320.0, 2.0, 'ko-KR')]) {
      SharedPreferences.setMockInitialValues({
        'ganpan.ui.locale.v1': sample.$3,
      });
      final prefs = await SharedPreferences.getInstance();
      final original = {for (final key in prefs.getKeys()) key: prefs.get(key)};
      final store = LearningStore(prefs);
      t.view.physicalSize = Size(sample.$1, 844);
      t.platformDispatcher.textScaleFactorTestValue = sample.$2;
      await t.pumpWidget(GanpanApp(key: UniqueKey(), store: store));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('reference-tab-0')));
      await t.pumpAndSettle();
      for (var i = 0; i < travelCategories.length; i++) {
        final id = travelCategories[i].id;
        expect(find.byKey(ValueKey('learning-category-$id')), findsOneWidget);
        final start = find.byKey(ValueKey('learn-category-$id'));
        await t.ensureVisible(start);
        await t.pumpAndSettle();
        expect(t.getRect(start).height, greaterThanOrEqualTo(48));
        expect(t.takeException(), isNull, reason: '$id / $sample');
        if (i + 1 < travelCategories.length) {
          final next = find.byKey(const ValueKey('category-next'));
          await t.ensureVisible(next);
          await t.pumpAndSettle();
          await t.tap(next);
          await t.pumpAndSettle();
        }
      }
      expect({
        for (final key in prefs.getKeys())
          if (key != CategoryThemeController.key) key: prefs.get(key),
      }, original);
      expect(prefs.getString(CategoryThemeController.key), 'everyday');
      await t.pumpWidget(const SizedBox.shrink());
      await t.pumpAndSettle();
      store.dispose();
    }
  });
}
