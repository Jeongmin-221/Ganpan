import 'package:flutter/material.dart';

import '../content.dart';
import '../learning_store.dart';
import '../voice_service.dart';
import '../voice_navigation.dart';
import '../widgets/korean_audio_button.dart';
import '../widgets/sign_photo.dart';
import '../widgets/cozy_widgets.dart';
import '../theme/cozy_tokens.dart';

Future<void> showCardPreview(
  BuildContext context,
  Word card,
  VoiceService voice, {
  LearningStore? store,
}) async {
  await voice.stop();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .88,
          maxWidth: 680,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: ListenableBuilder(
            listenable: voice,
            builder: (c, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  card.isSign
                      ? 'A little sign discovery'
                      : 'Inside your wordbook',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 12),
                if (card.isSign) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: SignPhoto(card: card, height: 210),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sign focus · ${card.ko}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: CozyColors.blue,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      card.ko,
                      style: Theme.of(context).textTheme.headlineLarge,
                    ),
                    if (store != null)
                      CozyStatus(
                        store.statusLabel(card.id),
                        learned: store.isLearned(card.id),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(card.en, style: Theme.of(context).textTheme.titleLarge),
                if (store == null || store.settings['roman'] == true)
                  Text(
                    card.roman,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (card.context.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Text(
                    card.context,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
                if (card.note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(card.note),
                ],
                if (card.example.trim().isNotEmpty) ...[
                  const CozySection('Try it in a sentence'),
                  CozySurface(
                    tint: CozyColors.mint,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          card.example,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 7),
                        Text(card.translation),
                        KoreanAudioButton(
                          voice: voice,
                          text: card.example,
                          label: 'Listen to sentence',
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                KoreanAudioButton(
                  voice: voice,
                  text: card.ko,
                  label: 'Listen',
                  filled: true,
                ),
                const SizedBox(height: 8),
                Text(
                  voice.status,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
  stopVoiceOnExit(voice);
}
