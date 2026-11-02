import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

typedef Json = Map<String, dynamic>;

/// Same call shape as flutter_app's TranslationEngine, with independent type
/// identity. A future production wrapper must explicitly forward to this port.
/// Keeping the companion separate avoids bundling all production assets/plugins.
abstract interface class LabTranslationEngine {
  bool get supported;
  Future<String> translate(
    String text, {
    required bool fromKorean,
    required void Function(String) progress,
  });
}

class Candidate {
  final Json data;
  const Candidate(this.data);
  String get id => data['id'] as String;
  String get name => data['name'] as String;
  String get domain => data['domain'] as String;
  String get kind => data['kind'] as String;
  String get licenseStatus => data['licenseStatus'] as String;
  String get implementation => data['implementation'] as String;
  bool get enabled =>
      (licenseStatus == 'PASS' ||
          (licenseStatus == 'CONDITIONAL' && data['researchOnly'] == true)) &&
      const [
        'sdk',
        'llama',
        'system',
        'wasm',
        'supertonic',
      ].contains(implementation);
  Artifact? get artifact =>
      data['file'] == null ? null : Artifact(Json.from(data['file'] as Map));
}

class Artifact {
  final Json data;
  const Artifact(this.data);
  String get name => data['name'] as String;
  String get revision => data['revision'] as String;
  int get bytes => data['bytes'] as int;
  String get sha256 => data['sha256'] as String;
  Uri get url => Uri.parse(data['url'] as String);
  void validate() {
    if (!RegExp(r'^[A-Za-z0-9_.-]+\.gguf$').hasMatch(name) ||
        !RegExp(r'^[0-9a-f]{64}$').hasMatch(sha256) ||
        !RegExp(r'^[0-9a-f]{40}$').hasMatch(revision) ||
        bytes <= 0 ||
        url.scheme != 'https' ||
        url.host != 'huggingface.co' ||
        !url.pathSegments.contains(revision) ||
        url.pathSegments.last != name) {
      throw const FormatException('Invalid approved artifact manifest');
    }
  }
}

abstract final class LabNative {
  static const channel = MethodChannel('traversation/model_lab');
  static Future<Json> call(String method, [Json? args]) async =>
      Json.from(await channel.invokeMethod<Map>(method, args) ?? {});
}

String hyMt2Prompt(String text, bool fromKorean) =>
    'Translate the following text into ${fromKorean ? 'English' : 'Korean'}. '
    'Note that you should only output the translated result without any additional explanation:\n\n$text';

/// Missing measurements remain missing; no imputation or cross-model ranking.
Json latencySummary(Iterable<Json> rows) {
  final values =
      rows
          .where((r) => r['status'] == 'ok' && r['warm'] == true)
          .map((r) => r['inferenceMs'])
          .whereType<num>()
          .map((n) => n.toDouble())
          .toList()
        ..sort();
  if (values.isEmpty) return {'count': 0, 'meanMs': null, 'p95Ms': null};
  return {
    'count': values.length,
    'meanMs': values.reduce((a, b) => a + b) / values.length,
    'p95Ms':
        values[((values.length * .95).ceil() - 1).clamp(0, values.length - 1)],
  };
}

class ResultJournal {
  final Directory root;
  final List<Json> rows = [];
  Future<void> _tail = Future.value();
  ResultJournal(this.root);
  File get file => File('${root.path}/results.jsonl');
  Future<void> open() async {
    await root.create(recursive: true);
    if (!await file.exists()) return;
    // The lab is deliberately bounded; preserve the original on malformed data.
    if (await file.length() > 16 * 1024 * 1024) {
      throw StateError('Journal exceeds 16 MiB. Export it before continuing.');
    }
    final loaded = <Json>[];
    for (final line in await file.readAsLines()) {
      if (line.trim().isNotEmpty) {
        final row = Json.from(jsonDecode(line) as Map);
        if (row['kind'] == 'assessment') {
          final i = loaded.indexWhere((r) => r['id'] == row['id']);
          if (i >= 0) loaded[i] = {...loaded[i], 'assessment': row};
        } else {
          loaded.add(row);
        }
      }
    }
    rows.addAll(loaded);
  }

  Future<void> add(Json row) => _serialize(() async {
    if (rows.length >= 2000) {
      throw StateError('2000 records reached. Export before a new experiment.');
    }
    await file.writeAsString(
      '${jsonEncode(row)}\n',
      mode: FileMode.append,
      flush: true,
    );
    rows.add(row);
  });
  Future<void> assess(String id, Json assessment) => _serialize(() async {
    final index = rows.indexWhere((r) => r['id'] == id);
    if (index < 0) throw StateError('Unknown result');
    // Assessments append; original inference evidence is never rewritten.
    await file.writeAsString(
      '${jsonEncode({'id': id, 'kind': 'assessment', ...assessment})}\n',
      mode: FileMode.append,
      flush: true,
    );
    rows[index] = {...rows[index], 'assessment': assessment};
  });
  Future<void> _serialize(Future<void> Function() action) {
    final result = _tail.then((_) => action());
    _tail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}
