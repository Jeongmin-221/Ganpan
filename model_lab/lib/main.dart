import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'lab_controller.dart';
import 'lab_view.dart';
import 'debug_driver.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kDebugMode || !Platform.isAndroid) {
    runApp(
      const MaterialApp(
        home: Scaffold(
          body: SafeArea(
            child: Center(
              child: Text(
                'Model Lab은 Android debug 전용입니다.\n정식 Traversation은 flutter_app에서 실행하세요.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
    return;
  }
  LicenseRegistry.addLicense(() async* {
    for (final entry in {
      'Hy-MT2 1.8B official GGUF': 'Hy-MT2-Apache-2.0.txt',
      'llamadart': 'llamadart-MIT.txt',
      'llama.cpp / ggml': 'llama-cpp-MIT.txt',
      'Model Lab runtime dependencies': 'THIRD_PARTY_NOTICES.txt',
      'Native vendor dependencies': 'NATIVE_VENDOR_LICENSES.txt',
      'Mozilla Bergamot and official language models': 'Mozilla-MPL-2.0.txt',
      'Supertonic 3 model use restrictions': 'Supertonic-OpenRAIL-M.txt',
      'TranslateGemma required Notice': 'Gemma-Notice.txt',
      'TranslateGemma / Gemma Terms of Use': 'Gemma-Terms.txt',
      'TranslateGemma / Gemma Prohibited Use Policy':
          'Gemma-Prohibited-Use-Policy.txt',
    }.entries) {
      yield LicenseEntryWithLineBreaks([
        entry.key,
      ], await rootBundle.loadString('assets/licenses/${entry.value}'));
    }
  });
  final controller = LabController();
  registerLabDriver(controller);
  runApp(ModelLabApp(controller: controller));
  unawaited(controller.initialize());
}
