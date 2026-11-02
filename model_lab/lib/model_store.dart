import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;

import 'lab_types.dart';

/// App-private, single-artifact installer. No auto-download and no ZIP extraction.
class ModelStore {
  final Directory root;
  final Future<int> Function() freeBytes;
  HttpClient? _client;
  bool _cancelled = false;
  bool _installing = false;
  ModelStore(this.root, this.freeBytes);
  File file(Artifact artifact) {
    artifact.validate();
    return File('${root.path}/${artifact.name}');
  }

  Future<bool> exists(Artifact artifact) async {
    final target = file(artifact);
    return await target.exists() && await target.length() == artifact.bytes;
  }

  Future<void> verify(Artifact artifact, [File? candidate]) async {
    final target = candidate ?? file(artifact);
    artifact.validate();
    if (!await target.exists() || await target.length() != artifact.bytes) {
      throw StateError('Model size does not match the pinned manifest.');
    }
    final digest = await crypto.sha256.bind(target.openRead()).first;
    if (digest.toString() != artifact.sha256) {
      throw StateError('Model SHA-256 mismatch. Loading is blocked.');
    }
  }

  void cancel() {
    _cancelled = true;
    _client?.close(force: true);
  }

  Future<void> download(
    Artifact artifact,
    void Function(double) progress,
  ) async {
    artifact.validate();
    if (_installing) {
      throw StateError('Another model installation is in progress.');
    }
    _installing = true;
    _cancelled = false;
    final target = file(artifact),
        partial = File('${file(artifact).path}.part');
    IOSink? sink;
    try {
      await root.create(recursive: true);
      if (await target.exists()) {
        throw StateError(
          'A model file already exists. Verify or delete it first.',
        );
      }
      if (await freeBytes() < artifact.bytes + 256 * 1024 * 1024) {
        throw StateError(
          'Not enough free space: model bytes + 256 MiB reserve required.',
        );
      }
      _client = HttpClient()..connectionTimeout = const Duration(seconds: 30);
      var uri = artifact.url;
      HttpClientResponse? response;
      for (var redirects = 0; redirects <= 6; redirects++) {
        if (_cancelled) throw StateError('Download cancelled');
        if (uri.scheme != 'https') {
          throw StateError('Non-HTTPS redirect rejected');
        }
        final request = await _client!.getUrl(uri);
        request.followRedirects = false;
        response = await request.close().timeout(const Duration(seconds: 60));
        if (response.isRedirect) {
          final location = response.headers.value(HttpHeaders.locationHeader);
          if (location == null) {
            throw StateError('Missing redirect destination');
          }
          uri = uri.resolve(location);
          // Do not drain an unexpected redirect body into the UI or memory.
          await response.listen((_) {}).cancel();
          response = null;
        } else {
          break;
        }
      }
      if (response == null || response.statusCode != 200) {
        throw StateError(
          'Official model download failed; retry on a stable connection.',
        );
      }
      if (response.contentLength >= 0 &&
          response.contentLength != artifact.bytes) {
        throw StateError(
          'Server content length differs from the pinned artifact.',
        );
      }
      sink = partial.openWrite();
      var received = 0;
      final progressWatch = Stopwatch()..start();
      await for (final chunk in response.timeout(const Duration(seconds: 60))) {
        if (_cancelled) throw StateError('Download cancelled');
        received += chunk.length;
        if (received > artifact.bytes) {
          throw StateError('Download exceeded approved size.');
        }
        sink.add(chunk);
        await sink
            .flush(); // Backpressure: a 1 GB model is never buffered in RAM.
        if (progressWatch.elapsedMilliseconds >= 100 ||
            received == artifact.bytes) {
          progress(received / artifact.bytes);
          progressWatch.reset();
        }
      }
      await sink.close();
      sink = null;
      if (_cancelled) throw StateError('Download cancelled');
      await verify(artifact, partial);
      if (_cancelled) throw StateError('Download cancelled');
      await partial.rename(target.path);
      await File('${target.path}.receipt.json').writeAsString(
        jsonEncode({
          ...artifact.data,
          'verifiedAtUtc': DateTime.now().toUtc().toIso8601String(),
          'licenseAccepted':
              artifact.data['licenseNotice'] ??
              'Apache 2.0 + supplied MIT runtime notices',
        }),
        flush: true,
      );
    } finally {
      await sink?.close();
      _client?.close(force: true);
      _client = null;
      _installing = false;
      if (await partial.exists()) await partial.delete();
    }
  }

  Future<void> delete(Artifact artifact) async {
    if (_installing) {
      throw StateError('Cancel and wait for the download before deleting.');
    }
    final target = file(artifact);
    for (final path in [
      target.path,
      '${target.path}.receipt.json',
      '${target.path}.part',
    ]) {
      final managed = File(path);
      if (await managed.exists()) await managed.delete();
    }
  }
}
