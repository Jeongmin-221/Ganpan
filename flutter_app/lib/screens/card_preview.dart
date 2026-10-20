import 'package:flutter/material.dart';

import '../content.dart';
import '../voice_service.dart';
import '../widgets/sign_photo.dart';

Future<void> showCardPreview(
  BuildContext context,
  Word card,
  VoiceService voice,
) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (card.isSign) SignPhoto(card: card),
            const SizedBox(height: 16),
            Text(
              '${card.ko} · ${card.en}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Text(card.note),
            const SizedBox(height: 12),
            Text(card.example),
            Text(card.translation),
            TextButton(
              onPressed: () => voice.say(card.ko),
              child: const Text('Listen'),
            ),
          ],
        ),
      ),
    ),
  );
  await voice.stop();
}
