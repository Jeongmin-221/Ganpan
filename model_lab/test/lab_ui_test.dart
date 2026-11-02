import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:traversation_model_lab/lab_controller.dart';
import 'package:traversation_model_lab/lab_types.dart';
import 'package:traversation_model_lab/lab_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  testWidgets(
    'narrow layout keeps unimplemented models disabled and displays no fabricated output',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 1.15;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final catalog =
          jsonDecode(File('assets/catalog.json').readAsStringSync()) as Map;
      final corpus =
          jsonDecode(File('assets/corpus.json').readAsStringSync()) as Map;
      final controller = LabController()
        ..candidates = (catalog['candidates'] as List)
            .map((v) => Candidate(Json.from(v as Map)))
            .toList()
        ..translationCorpus = (corpus['translations'] as List)
            .map((v) => Json.from(v as Map))
            .toList()
        ..speechCorpus = (corpus['speech'] as List)
            .map((v) => Json.from(v as Map))
            .toList()
        ..device = {'model': 'UI fixture · no device', 'android': 'NOT RUN'}
        ..selectedTranslation = 'hyperclova'
        ..initialized = true;
      await tester.runAsync(() async {
        final bytes = await File(
          '../flutter_app/assets/reference/NotoSansKR-400.ttf',
        ).readAsBytes();
        await (FontLoader(
          'LabPreviewFont',
        )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
      });
      addTearDown(controller.dispose);
      await tester.runAsync(() async {
        final icons = await File(
          'build/unit_test_assets/fonts/MaterialIcons-Regular.otf',
        ).readAsBytes();
        await (FontLoader(
          'MaterialIcons',
        )..addFont(Future.value(ByteData.sublistView(icons)))).load();
      });
      const boundaryKey = Key('lab-preview');
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundaryKey,
          child: MaterialApp(
            theme: ThemeData(
              useMaterial3: true,
              fontFamily: 'LabPreviewFont',
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xff245b55),
              ),
            ),
            home: ModelLabView(controller: controller),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.textContaining('실행 어댑터 미구현'), findsWidgets);
      final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(boundaryKey),
      );
      await tester.runAsync(() async {
        final image = await boundary.toImage();
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        final output = File('build/model-lab-ui-preview.png');
        await output.parent.create(recursive: true);
        await output.writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
      await tester.scrollUntilVisible(
        find.text('실제 번역 실행'),
        240,
        scrollable: find
            .descendant(
              of: find.byType(ListView).first,
              matching: find.byType(Scrollable),
            )
            .first,
      );
      final run = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, '실제 번역 실행'),
      );
      expect(run.onPressed, isNull);
      expect(controller.preview, isEmpty);
      expect(controller.history, isEmpty);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('기록·출처'));
      await tester.pumpAndSettle();
      expect(find.textContaining('아직 실제 결과가 없습니다'), findsOneWidget);
      expect(find.textContaining('p95 미측정'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  test('single-operation guard prevents a second inference while cleanup is pending', () async {
    final controller = LabController();
    final pending = Completer<void>();
    var started = 0;
    final first = controller.perform('first', () async {
      started++;
      await pending.future;
    });
    await controller.perform('second', () async {
      started++;
    });
    expect(started, 1);
    expect(controller.busy, true);
    pending.complete();
    await first;
    expect(controller.busy, false);
    controller.dispose();
  });
}
