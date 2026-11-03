import '../l10n/ui_messages.dart';
import 'translation_service.dart';

String translationFailureMessage(TranslationFailureCode code) => switch (code) {
  TranslationFailureCode.unsupportedPlatform =>
    'Translation unavailable — HY-C requires the ARM64 Android app.',
  TranslationFailureCode.unsupportedLanguage =>
    'HY-C supports Korean and English only.',
  TranslationFailureCode.modelMissing => 'HY-C model is missing. Open HY-C model settings and select your existing local GGUF file. No download starts automatically.',
  TranslationFailureCode.modelInvalid => 'This model does not match the verified HY-C file. Select the existing Hy-MT2 1.8B Q4_K_M GGUF file again.',
  TranslationFailureCode.modelLoad => 'Could not load HY-C. Close other memory-heavy apps and retry. Your original message is kept.',
  TranslationFailureCode.timeout =>
    'On-device translation timed out. Your original message is kept.',
  TranslationFailureCode.busy =>
    'HY-C is finishing the previous operation. Please wait and retry.',
  TranslationFailureCode.invalidResponse => 'Translation failed or was incomplete. Your original message is kept. Please retry.',
  TranslationFailureCode.audioPreparation => UiMessages.m093,
  TranslationFailureCode.cancelled =>
    'On-device translation cancelled. Your original message is kept.',
};
