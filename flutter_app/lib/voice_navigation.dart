import 'package:flutter/widgets.dart';

import 'voice_service.dart';

/// Registered only by the app shell. Also covers dialogs and bottom sheets.
final voiceNavigation = VoiceNavigationObserver();

class VoiceNavigationObserver extends NavigatorObserver {
  final services = <VoiceService>{};
  void stop() {
    for (final service in services.toList()) {
      service.stopOnExit();
    }
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) => stop();
  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) => stop();
  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      stop();
}

/// A popped/replaced screen can dispose after the next route starts playing.
/// When the app observer manages transitions, its immediate stop owns cleanup.
void stopVoiceOnExit(VoiceService voice) {
  if (!voiceNavigation.services.contains(voice)) voice.stopOnExit();
}
