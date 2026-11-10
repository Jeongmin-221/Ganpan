import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every test runs like a development (sideloaded) install: Google Play AI
/// pack delivery reports itself unavailable, as the native bridge does
/// outside Play. Without a reply an unmocked channel would never answer in
/// tests. Tests of the Play flow use fake providers instead.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('traversation/hy_ai_pack'),
          (call) async => call.method == 'state'
              ? {'available': false, 'error': 'APP_UNAVAILABLE'}
              : null,
        );
  });
  await testMain();
}
