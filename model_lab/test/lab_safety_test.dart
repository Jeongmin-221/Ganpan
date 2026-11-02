import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter_test/flutter_test.dart';
import 'package:traversation_model_lab/lab_types.dart';
import 'package:traversation_model_lab/model_store.dart';

void main() {
  late Directory root;
  setUp(() async {
    root = await Directory.systemTemp.createTemp('traversation-lab-test-');
  });
  tearDown(() async {
    await root.delete(recursive: true);
  });
  Artifact artifact(String content) => Artifact({
    'name': 'fixture.gguf',
    'revision': 'a' * 40,
    'bytes': utf8.encode(content).length,
    'sha256': crypto.sha256.convert(utf8.encode(content)).toString(),
    'url': 'https://huggingface.co/test/model/resolve/${'a' * 40}/fixture.gguf',
  });
  test('corrupt, truncated and missing artifacts cannot be loaded', () async {
    final store = ModelStore(root, () async => 0);
    final manifest = artifact('abcd');
    await expectLater(store.verify(manifest), throwsStateError);
    await store.file(manifest).writeAsString('abc');
    await expectLater(store.verify(manifest), throwsStateError);
    await store.file(manifest).writeAsString('abce');
    await expectLater(store.verify(manifest), throwsStateError);
    await store.file(manifest).writeAsString('abcd');
    await store.verify(manifest);
  });
  test('storage refusal happens before any network/model download', () async {
    final store = ModelStore(root, () async => 0);
    await expectLater(
      store.download(artifact('tiny-fixture'), (_) {}),
      throwsStateError,
    );
    expect(root.listSync(), isEmpty);
  });
  test('manifest rejects path traversal and unpinned source', () {
    final valid = artifact('abcd');
    expect(
      () => Artifact({...valid.data, 'name': '../escape.gguf'}).validate(),
      throwsFormatException,
    );
    expect(
      () =>
          Artifact({...valid.data, 'url': 'http://huggingface.co/model'})
              .validate(),
      throwsFormatException,
    );
    expect(
      () => Artifact({...valid.data, 'sha256': 'unknown'}).validate(),
      throwsFormatException,
    );
  });
  test(
    'journal serializes concurrent writes; assessments survive reopening',
    () async {
      final journal = ResultJournal(root);
      await journal.open();
      await Future.wait([
        for (var i = 0; i < 5; i++)
          journal.add({
            'id': '$i',
            'kind': 'translation',
            'output': 'fixture-$i',
          }),
      ]);
      await journal.assess('2', {'quality': 4, 'criticalError': null});
      final reopened = ResultJournal(root);
      await reopened.open();
      expect(reopened.rows, hasLength(5));
      expect(reopened.rows[2]['assessment']['quality'], 4);
      expect(reopened.rows[2]['output'], 'fixture-2');
      expect(await journal.file.readAsLines(), hasLength(6));
    },
  );
  test('malformed existing results are preserved', () async {
    final journal = ResultJournal(root);
    await journal.file.writeAsString('do not replace this existing file');
    await expectLater(journal.open(), throwsFormatException);
    expect(
      await journal.file.readAsString(),
      'do not replace this existing file',
    );
  });
  test('unmeasured/failed/cold calls never become invented latency values', () {
    expect(latencySummary([])['p95Ms'], isNull);
    final result = latencySummary([
      {'status': 'failed', 'warm': true, 'inferenceMs': 1},
      {'status': 'ok', 'warm': false, 'inferenceMs': 999},
      {'status': 'ok', 'warm': true, 'inferenceMs': 10},
      {'status': 'ok', 'warm': true, 'inferenceMs': 30},
    ]);
    expect(result, {'count': 2, 'meanMs': 20.0, 'p95Ms': 30.0});
  });
  test(
    'catalog blocks unapproved candidates and keeps the official GGUF pin',
    () {
      final data =
          jsonDecode(File('assets/catalog.json').readAsStringSync()) as Map;
      final candidates = (data['candidates'] as List)
          .map((v) => Candidate(Json.from(v as Map)))
          .toList();
      expect(candidates.where((c) => c.domain == 'translation'), hasLength(11));
      expect(candidates.where((c) => c.domain == 'tts'), hasLength(12));
      for (final candidate in candidates.where(
        (c) => c.licenseStatus != 'PASS' && c.data['researchOnly'] != true,
      )) {
        expect(candidate.enabled, isFalse, reason: candidate.id);
      }
      final downloadable = candidates.where((c) => c.artifact != null).toList();
      expect(downloadable.map((c) => c.id).toSet(), {
        'hy-mt2-q4',
        'translategemma',
      });
      for (final candidate in downloadable) {
        candidate.artifact!.validate();
      }
      expect(
        candidates
            .firstWhere((c) => c.id == 'translategemma')
            .data['researchOnly'],
        true,
      );
    },
  );
}
