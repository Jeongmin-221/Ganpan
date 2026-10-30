import 'package:flutter/foundation.dart';

import 'server_translation_service.dart';
import 'translation_service.dart';

abstract final class TranslationConfiguration {
  // The prototype is a development-only opt-in. Release keeps ML Kit.
  static const serverEnabled =
      !kReleaseMode && bool.fromEnvironment('TRANSLATION_SERVER_ENABLED');
  static const baseUrl = String.fromEnvironment('TRANSLATION_API_BASE_URL');

  static TranslationEngine create({bool? online}) =>
      (serverEnabled && (online ?? true))
      ? TraversationServerTranslationService(baseUrl: baseUrl)
      : DeviceTranslationEngine();
}
