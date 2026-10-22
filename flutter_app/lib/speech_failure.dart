enum SpeechFailure {
  noSpeech,
  permission,
  network,
  unavailable,
  language,
  other,
}

SpeechFailure classifySpeechFailure(String raw) => switch (raw.toLowerCase()) {
  'error_speech_timeout' ||
  'error_no_match' ||
  'no-speech' => SpeechFailure.noSpeech,
  'error_permission' ||
  'error_permission_denied' ||
  'error_insufficient_permissions' ||
  'error_not_allowed' ||
  'not-allowed' => SpeechFailure.permission,
  'error_network' ||
  'error_network_timeout' ||
  'network' => SpeechFailure.network,
  'error_server' ||
  'error_server_disconnected' ||
  'error_speech_not_available' ||
  'service-not-allowed' => SpeechFailure.unavailable,
  'error_language_not_supported' ||
  'error_language_unavailable' ||
  'language-not-supported' => SpeechFailure.language,
  _ => SpeechFailure.other,
};

// Canonical presentation keys resolved by LText; native error codes never enter UI.
String speechFailureMessage(SpeechFailure failure) => switch (failure) {
  SpeechFailure.noSpeech => 'No speech recognized. Please try again.',
  SpeechFailure.permission =>
    'Microphone permission denied. Enable it in device settings.',
  SpeechFailure.network =>
    'Speech recognition network error. Check your connection and try again.',
  SpeechFailure.unavailable =>
    'Speech recognition service is unavailable. Check your device speech service and try again.',
  SpeechFailure.language =>
    'The selected recognition language is not installed on this device.',
  SpeechFailure.other => 'Speech recognition failed. Please try again.',
};
