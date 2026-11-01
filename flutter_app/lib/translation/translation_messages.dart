import '../l10n/ui_messages.dart';
import 'translation_service.dart';

String translationFailureMessage(TranslationFailureCode code) => switch (code) {
  TranslationFailureCode.notConfigured => UiMessages.serverNotConfigured,
  TranslationFailureCode.unsupportedLanguage =>
    UiMessages.serverUnsupportedLanguage,
  TranslationFailureCode.connection => UiMessages.serverConnectionFailed,
  TranslationFailureCode.timeout => UiMessages.serverTimeout,
  TranslationFailureCode.busy => UiMessages.serverBusy,
  TranslationFailureCode.invalidResponse => UiMessages.serverInvalidResponse,
  TranslationFailureCode.rejected => UiMessages.serverRejected,
  TranslationFailureCode.authentication => UiMessages.serverAuthentication,
  TranslationFailureCode.authenticationExpired => UiMessages.pairExpired,
  TranslationFailureCode.authenticationRefreshFailed => UiMessages.pairRequired,
  TranslationFailureCode.cancelled => UiMessages.serverCancelled,
  TranslationFailureCode.authenticationRequired => UiMessages.pairRequired,
  TranslationFailureCode.authenticationRevoked => UiMessages.pairExpired,
  TranslationFailureCode.credentialStorage => UiMessages.pairStorageError,
  TranslationFailureCode.invalidCredential => UiMessages.pairRequired,
  TranslationFailureCode.audioPreparation => UiMessages.m093,
};
