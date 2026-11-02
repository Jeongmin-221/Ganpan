import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:traversation_model_lab/lab_controller.dart';
import 'package:traversation_model_lab/optimization_view.dart';
import 'package:traversation_model_lab/lab_types.dart';
import 'package:traversation_model_lab/optimization_suite.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late OptimizationSuite suite;
  setUp(() async {
    suite = await OptimizationSuite.load();
  });
  testWidgets(
    'experiment screen fits narrow phone, requires explicit model load and starts no inference',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final c = LabController()..optimizationSuite = suite;
      addTearDown(c.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: OptimizationView(controller: c)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('HY-A 실제 번역 · 1회 호출'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'HY-A 실제 번역 · 1회 호출'),
      );
      expect(button.onPressed, isNull);
      expect(c.optimizationResults, isEmpty);
      expect(tester.takeException(), isNull);
    },
  );
  test('A retains both prior prompts and never injects references', () {
    for (final c in suite.cases) {
      final tg = suite.plan('TG-A', c['id'] as String),
          hy = suite.plan('HY-A', c['id'] as String);
      expect(tg.modelInput, c['source']);
      expect(
        hy.modelInput,
        hyMt2Prompt(c['source'] as String, c['fromKorean'] as bool),
      );
      expect(tg.terms, isEmpty);
      expect(tg.preparedSource, c['source']);
    }
  });
  test(
    'explicit senses prevent takeaway/spatial/software/legal false matches',
    () {
      for (final id in [
        'MT04-en-ko',
        'MT05-en-ko',
        'NEW03',
        'NEW13',
        'NEW25',
        'NEW27',
      ]) {
        final plan = suite.plan('HY-C', id);
        expect(plan.terms, isEmpty, reason: id);
        expect(
          suite.plan('HY-D', id).preparedSource,
          plan.input['source'],
          reason: id,
        );
      }
      expect(
        suite.plan('HY-C', 'MT03-en-ko').modelInput,
        startsWith('Reference the following translations:'),
      );
      final tg = suite.plan('TG-C', 'MT03-en-ko');
      expect(tg.modelInput, tg.input['source']);
      expect(
        tg.validate(
          'UNIT FIXTURE: not a quality result',
        )['automaticCorrection'],
        false,
      );
    },
  );
  test('D only clarifies reviewed contexts and preserves names, risky data and unknown contexts', () {
    expect(
      suite.plan('HY-D', 'D13-TR02').preparedSource,
      'I have a reservation in the name of Kim.',
    );
    expect(
      suite.plan('HY-D', 'MT13-en-ko').preparedSource,
      contains('subway platform'),
    );
    for (final id in [
      'MT08-en-ko',
      'SUP01-en-ko',
      'SUP02-ko-en',
      'MT15-ko-en',
    ]) {
      final p = suite.plan('HY-D', id);
      expect(p.preparedSource, p.input['source']);
    }
    final row = Json.from(suite.plan('HY-D', 'MT13-en-ko').input);
    expect(
      OptimizationSuite.clarify({...row, 'source': 'Do not use platform 2.'})
          .$1,
      'Do not use platform 2.',
    );
    expect(OptimizationSuite.clarify({...row, 'context': null}).$2, isNull);
  });
  test('context leakage is a task failure; no answer extraction or semantic repair', () {
    final p = suite.plan('TG-B', 'D13-TR02');
    expect(p.contextApplied, true);
    expect(
      p.validate(
        '[LAB_CONTEXT_NOT_FOR_TRANSLATION] translated fixture',
      )['contextLeakDetected'],
      true,
    );
    expect(suite.plan('TG-B', 'MT04-en-ko').contextApplied, false);
    final result = suite
        .plan('TG-D', 'SUP01-en-ko')
        .validate('TEST FIXTURE 999 won');
    expect(result['status'], 'needs-human-review');
    expect(result['qualityScore'], isNull);
    expect(result['automaticCorrection'], false);
  });
  test('CSV retains raw/final and escapes quotes/newlines without inventing scores', () {
    final text = OptimizationSuite.csv([
      {
        'kind': 'optimization',
        'rawModelOutput': 'raw, "quote"\nnext',
        'finalOutput': 'separate final',
        'assessment': null,
      },
    ]);
    expect(text, contains('"raw, ""quote""\nnext"'));
    expect(text, contains('"separate final"'));
    expect(text, contains('rawModelOutput'));
  });
  test(
    'locked development10 and independent holdout28 are balanced and disjoint',
    () {
      final dev = suite.cases
          .where((r) => r['split'] == 'development')
          .toList();
      final hold = suite.cases.where((r) => r['split'] == 'holdout').toList();
      expect(dev, hasLength(10));
      expect(hold, hasLength(28));
      expect(hold.where((r) => r['fromKorean'] == true), hasLength(14));
      final old =
          (jsonDecode(
                    File('assets/corpus.json').readAsStringSync(),
                  )['translations']
                  as List)
              .map((r) => r['source'])
              .toSet();
      expect(hold.where((r) => old.contains(r['source'])), isEmpty);
      expect(suite.datasetLock['frozenBeforeDeviceRuns'], true);
    },
  );
}
