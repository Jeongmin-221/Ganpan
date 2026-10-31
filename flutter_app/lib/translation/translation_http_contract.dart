import 'translation_service.dart';

class TranslationHttpFailure {
  final TranslationFailureCode code;
  final bool rejectToken;
  const TranslationHttpFailure(this.code, {this.rejectToken = false});
}

/// Replace this policy after inspecting the server's actual error contract.
abstract interface class TranslationHttpErrorPolicy {
  TranslationHttpFailure classify(int status);
}

/// Phase 3C compatibility policy, NOT a verified home-server contract.
class ProvisionalTranslationHttpErrorPolicy
    implements TranslationHttpErrorPolicy {
  const ProvisionalTranslationHttpErrorPolicy();
  @override
  TranslationHttpFailure classify(int status) => switch (status) {
    401 => const TranslationHttpFailure(
      TranslationFailureCode.authenticationExpired,
      rejectToken: true,
    ),
    403 => const TranslationHttpFailure(TranslationFailureCode.authentication),
    429 || 503 => const TranslationHttpFailure(TranslationFailureCode.busy),
    408 || 504 => const TranslationHttpFailure(TranslationFailureCode.timeout),
    _ => const TranslationHttpFailure(TranslationFailureCode.rejected),
  };
}

abstract interface class TranslationAuthorizationPolicy {
  Map<String, String> headers(String token);
}

class BearerTranslationAuthorization implements TranslationAuthorizationPolicy {
  const BearerTranslationAuthorization();
  @override
  Map<String, String> headers(String token) {
    if (!validTesterToken(token)) {
      throw const TranslationFailure(TranslationFailureCode.authentication);
    }
    return {'Authorization': 'Bearer $token'};
  }
}

// Treat tokens as opaque: never infer expiration or trust from JWT contents.
bool validTesterToken(String value) =>
    value.isNotEmpty &&
    value.length <= 8192 &&
    !value.codeUnits.any((c) => c <= 0x20 || c >= 0x7f);
