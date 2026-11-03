import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

void registerHyLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final entry in const {
      'Hy-MT2 1.8B': 'Hy-MT2-Apache-2.0.txt',
      'llamadart': 'llamadart-MIT.txt',
      'llama.cpp': 'llama-cpp-MIT.txt',
      'llamadart native vendors': 'NATIVE_VENDOR_LICENSES.txt',
    }.entries) {
      yield LicenseEntryWithLineBreaks([
        entry.key,
      ], await rootBundle.loadString('assets/licenses/hy-c/${entry.value}'));
    }
  });
}
