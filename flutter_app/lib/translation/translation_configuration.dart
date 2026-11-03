import 'hy_c_translation_engine.dart';
import 'translation_service.dart';

abstract final class TranslationConfiguration {
  /// The same local HY-C implementation in debug and release. No server flags,
  /// credentials, backend preference or network fallback are consulted.
  static TranslationEngine create() => HyCTranslationEngine();
}
