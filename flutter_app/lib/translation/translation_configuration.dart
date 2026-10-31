import 'package:flutter/foundation.dart';

import 'server_translation_service.dart';
import 'translation_service.dart';
import 'tester_translation_token_provider.dart';

abstract final class TranslationConfiguration {
  // The prototype is a development-only opt-in. Release keeps ML Kit.
  static const serverEnabled =
      kDebugMode && bool.fromEnvironment('TRANSLATION_SERVER_ENABLED');
  static const baseUrl = String.fromEnvironment('TRANSLATION_API_BASE_URL');
  static TesterTranslationTokenProvider? _testerTokens;
  static TesterTranslationTokenProvider? get testerTokens {
    if (!serverEnabled || !testerTokenPlatformAvailable) return null;
    final audience = TraversationServerTranslationService.validBaseUrl(baseUrl);
    if (audience == null) return null;
    return _testerTokens ??= TesterTranslationTokenProvider(audience: audience);
  }

  static TranslationEngine create({bool? online}) =>
      (serverEnabled && (online ?? true))
      ? TraversationServerTranslationService(
          baseUrl: baseUrl,
          tokenProvider:
              testerTokens ?? const RequiredTesterTranslationTokenProvider(),
        )
      : DeviceTranslationEngine();
}
