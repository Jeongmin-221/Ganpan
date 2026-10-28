import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';
import '../l10n/content_localization.dart';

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
                LText(
                  card.isSign ? UiMessages.m238 : UiMessages.m239,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 12),
                if (card.isSign) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: SignPhoto(card: card, height: 210),
                  ),
                  const SizedBox(height: 8),
                  LText(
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
                    LText(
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
                Text(
                  wordMeaning(context, card),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (store == null || store.settings['roman'] == true)
                  LText(
                    card.roman,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                if (card.context.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  LText(
                    card.context,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
                if (card.note.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(contentText(context, card.id, 'note', card.note)),
                ],
                if (card.example.trim().isNotEmpty) ...[
                  const CozySection(UiMessages.m241),
                  CozySurface(
                    tint: CozyColors.mint,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LText(
                          card.example,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 7),
                        Text(exampleMeaning(context, card)),
                        KoreanAudioButton(
                          voice: voice,
                          text: card.example,
                          label: UiMessages.m242,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                KoreanAudioButton(
                  voice: voice,
                  text: card.ko,
                  label: UiMessages.m243,
                  filled: true,
                ),
                const SizedBox(height: 8),
                LText(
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
