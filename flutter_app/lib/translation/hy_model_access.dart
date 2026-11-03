import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Only an existing local file can enter this repository. There is no URL or
/// download operation, and Android always checks the pinned size and SHA-256.
abstract interface class HyModelAccess {
  bool get supported;
  Future<bool> exists();
  Future<String> verifiedPath();
  Future<bool> importExisting();
}

class AndroidHyModelAccess implements HyModelAccess {
  static const channel = MethodChannel('traversation/hy_model');
  static const fileName = 'Hy-MT2-1.8B-Q4_K_M.gguf';
  static const modelBytes = 1133080448;
  static const modelSha256 =
      'dc5f44fcf1fa496ee7ad725982c0c8c553a4de00259b53af84c4b89fb0c06699';
  static const revision = 'a0c709d9fac510f2c807aa3af52872340dc37a4a';

  @override
  bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  @override
  Future<bool> exists() async =>
      supported && await channel.invokeMethod<bool>('modelExists') == true;
  @override
  Future<String> verifiedPath() async {
    if (!supported) throw PlatformException(code: 'unsupported');
    final path = await channel.invokeMethod<String>('verifyModel');
    if (path == null || path.isEmpty) {
      throw PlatformException(code: 'modelMissing');
    }
    return path;
  }

  @override
  Future<bool> importExisting() async =>
      supported && await channel.invokeMethod<bool>('importModel') == true;
}
