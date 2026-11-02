import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:flutter_test/flutter_test.dart';
import 'package:traversation_model_lab/bundle_store.dart';
import 'package:traversation_model_lab/lab_types.dart';

void main() {
  late Directory directory;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('lab-bundle-fixture-');
  });
  tearDown(() async {
    await directory.delete(recursive: true);
  });
  Json fixture() {
    final digest = crypto.sha256.convert(utf8.encode('fixture')).toString();
    return {
      'id': 'fixture-only',
      'downloadBytes': 7,
      'files': <Json>[
        {
          'name': 'models/en-ko/data.bin',
          'url': 'https://example.invalid/never-requested',
          'bytes': 7,
          'sha256': digest,
          'installedBytes': 7,
          'installedSha256': digest,
          'compression': 'none',
        },
      ],
    };
  }

  test(
    'missing, truncated and modified expanded model files are rejected',
    () async {
      final manifest = fixture(),
          store = BundleStore(directory, fixture(), () async => 0);
      await expectLater(store.verify(), throwsStateError);
      final file = store.file((manifest['files'] as List).first as Json);
      await file.parent.create(recursive: true);
      for (final content in ['short', 'changed']) {
        await file.writeAsString(content);
        await expectLater(store.verify(), throwsStateError);
      }
      await file.writeAsString('fixture');
      await store.verify();
    },
  );
  test('manifest paths cannot escape the managed bundle', () {
    final store = BundleStore(directory, fixture(), () async => 0);
    for (final name in [
      '../results.jsonl',
      '/outside.bin',
      r'..\outside.bin',
      'models/../data.bin',
    ]) {
      expect(() => store.file({'name': name}), throwsFormatException);
    }
  });
  test('insufficient space stops before any model network request', () async {
    final store = BundleStore(directory, fixture(), () async => 0);
    await expectLater(
      store.download((_) {
        fail('No bytes should arrive');
      }),
      throwsStateError,
    );
    expect(await directory.list(recursive: true).toList(), isEmpty);
  });
}
