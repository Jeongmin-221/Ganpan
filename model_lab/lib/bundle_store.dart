import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;

import 'lab_types.dart';

/// Pinned multi-file bundle; model data stays in this app's private sandbox.
class BundleStore {
  final Directory root;
  final Json manifest;
  final Future<int> Function() freeBytes;
  HttpClient? _client;
  bool _cancelled = false;
  BundleStore(this.root, this.manifest, this.freeBytes);
  List<Json> get files => (manifest['files'] as List).cast<Json>();
  File file(Json entry) {
    final name = entry['name'] as String;
    if (!RegExp(r'^[A-Za-z0-9_.-]+(/[A-Za-z0-9_.-]+)*$').hasMatch(name) ||
        name.split('/').any((s) => s == '.' || s == '..')) {
      throw const FormatException('Unsafe bundle path');
    }
    return File('${root.path}/$name');
  }

  Future<void> verify() async {
    for (final entry in files) {
      final f = file(entry);
      if (!await f.exists() ||
          await f.length() != entry['installedBytes'] ||
          (await crypto.sha256.bind(f.openRead()).first).toString() !=
              entry['installedSha256']) {
        throw StateError('Bundle integrity mismatch: ${entry['name']}');
      }
    }
  }

  Future<bool> present() async {
    for (final entry in files) {
      if (!await file(entry).exists()) return false;
    }
    return true;
  }

  void cancel() {
    _cancelled = true;
    _client?.close(force: true);
  }

  Future<void> download(void Function(double) progress) async {
    _cancelled = false;
    final total = (manifest['downloadBytes'] as num).toDouble();
    final missing = <Json>[];
    var completed = 0;
    for (final entry in files) {
      final f = file(entry);
      if (await f.exists() &&
          await f.length() == entry['installedBytes'] &&
          (await crypto.sha256.bind(f.openRead()).first).toString() ==
              entry['installedSha256']) {
        completed += entry['bytes'] as int;
      } else {
        missing.add(entry);
      }
    }
    final required =
        missing.fold<int>(0, (n, e) => n + (e['installedBytes'] as int)) +
        missing.fold<int>(
          0,
          (n, e) => n > (e['bytes'] as int) ? n : e['bytes'] as int,
        ) +
        256 * 1024 * 1024;
    if (await freeBytes() < required) {
      throw StateError(
        'Insufficient space for expanded bundle + current download + reserve',
      );
    }
    _client = HttpClient()..connectionTimeout = const Duration(seconds: 30);
    try {
      for (final entry in missing) {
        if (_cancelled) throw StateError('Bundle download cancelled');
        final target = file(entry);
        await target.parent.create(recursive: true);
        final compressed = File('${target.path}.download');
        final partial = File('${target.path}.part');
        try {
          var uri = Uri.parse(entry['url'] as String);
          HttpClientResponse? response;
          for (var redirects = 0; redirects <= 6; redirects++) {
            if (uri.scheme != 'https') throw StateError('HTTPS required');
            final request = await _client!.getUrl(uri);
            request.followRedirects = false;
            response = await request.close().timeout(
              const Duration(seconds: 60),
            );
            if (!response.isRedirect) break;
            final location = response.headers.value(HttpHeaders.locationHeader);
            if (location == null) throw StateError('Missing redirect');
            uri = uri.resolve(location);
            await response.listen((_) {}).cancel();
            response = null;
          }
          if (response == null || response.statusCode != 200) {
            throw StateError('Official bundle download failed');
          }
          var received = 0;
          final sink = compressed.openWrite();
          final ui = Stopwatch()..start();
          try {
            await for (final chunk in response.timeout(
              const Duration(seconds: 60),
            )) {
              if (_cancelled) throw StateError('Bundle download cancelled');
              received += chunk.length;
              if (received > (entry['bytes'] as int)) {
                throw StateError('Bundle size exceeded');
              }
              sink.add(chunk);
              await sink.flush();
              if (ui.elapsedMilliseconds >= 100) {
                progress((completed + received) / total);
                ui.reset();
              }
            }
          } finally {
            await sink.close();
          }
          if (received != entry['bytes'] ||
              (await crypto.sha256.bind(compressed.openRead()).first)
                      .toString() !=
                  entry['sha256']) {
            throw StateError('Downloaded bundle SHA-256/size mismatch');
          }
          if (entry['compression'] == 'gzip') {
            await gzip.decoder
                .bind(compressed.openRead())
                .pipe(partial.openWrite());
          } else if (entry['compression'] == 'none') {
            await compressed.rename(partial.path);
          } else {
            throw StateError('Unsupported bundle compression');
          }
          if (await partial.length() != entry['installedBytes'] ||
              (await crypto.sha256.bind(partial.openRead()).first).toString() !=
                  entry['installedSha256']) {
            throw StateError('Expanded bundle SHA-256/size mismatch');
          }
          if (_cancelled) throw StateError('Bundle download cancelled');
          if (await target.exists()) await target.delete();
          await partial.rename(target.path);
          completed += entry['bytes'] as int;
          progress(completed / total);
        } finally {
          if (await compressed.exists()) await compressed.delete();
          if (await partial.exists()) await partial.delete();
        }
      }
      await File('${root.path}/receipt.json').writeAsString(
        jsonEncode({
          'id': manifest['id'],
          'verifiedAtUtc': DateTime.now().toUtc().toIso8601String(),
          'manifestSha256': crypto.sha256
              .convert(utf8.encode(jsonEncode(manifest)))
              .toString(),
          'licenseAccepted': manifest['license'],
        }),
        flush: true,
      );
    } finally {
      _client?.close(force: true);
      _client = null;
    }
  }

  Future<void> delete() async {
    for (final entry in files) {
      final target = file(entry);
      for (final path in [
        target.path,
        '${target.path}.download',
        '${target.path}.part',
      ]) {
        final f = File(path);
        if (await f.exists()) await f.delete();
      }
    }
    final receipt = File('${root.path}/receipt.json');
    if (await receipt.exists()) await receipt.delete();
  }
}
