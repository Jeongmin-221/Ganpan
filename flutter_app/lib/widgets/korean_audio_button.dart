import 'package:flutter/material.dart';

import '../voice_service.dart';

/// No timers/animations: real service callbacks drive the icon state.
class KoreanAudioButton extends StatelessWidget {
  final VoiceService voice;
  final String text, label;
  final bool iconOnly, filled;
  const KoreanAudioButton({
    super.key,
    required this.voice,
    required this.text,
    this.label = 'Listen in Korean',
    this.iconOnly = false,
    this.filled = false,
  });
  @override
  Widget build(BuildContext context) {
    if (text.trim().isEmpty) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: voice,
      builder: (context, _) {
        final active = voice.active(text);
        final preparing = active && voice.busy;
        final icon = Icon(
          active ? Icons.stop_circle_outlined : Icons.volume_up_outlined,
        );
        final caption = preparing
            ? 'Preparing Korean audio'
            : active
            ? 'Stop Korean audio'
            : label;
        if (iconOnly) {
          return IconButton(
            tooltip: caption,
            onPressed: () => voice.say(text),
            color: active ? Theme.of(context).colorScheme.primary : null,
            icon: icon,
          );
        }
        if (filled) {
          return FilledButton.icon(
            onPressed: () => voice.say(text),
            icon: icon,
            label: Text(caption),
          );
        }
        return OutlinedButton.icon(
          onPressed: () => voice.say(text),
          icon: icon,
          label: Text(caption),
        );
      },
    );
  }
}
