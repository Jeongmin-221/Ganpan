import 'package:flutter/material.dart';

import '../data/travel_catalog.dart';
import '../l10n/content_localization.dart';
import '../l10n/localization.dart';
import '../learning_store.dart';
import '../reading/integrated_cards.dart';
import '../voice_service.dart';
import '../widgets/sign_photo.dart';
import 'reference_catalog.dart';
import 'reference_widgets.dart';

String integratedTitle(BuildContext context, IntegratedCard card) =>
    card.sign?.ko ??
    (card.dialogue == null
        ? card.words.first.ko
        : contentText(
            context,
            card.dialogue!.id,
            'title',
            card.dialogue!.title,
          ));

class IntegratedCardContent extends StatelessWidget {
  final IntegratedCard card;
  final TravelCatalog catalog;
  final LearningStore store;
  final VoiceService voice;
  const IntegratedCardContent({
    super.key,
    required this.card,
    required this.catalog,
    required this.store,
    required this.voice,
  });
  Future<void> slowPrimary() async {
    final text = card.sign?.ko ?? card.words.first.ko;
    voice.rate = .315;
    try {
      await voice.say(text);
    } finally {
      voice.rate = (store.settings['speed'] as num).toDouble();
    }
  }

  @override
  Widget build(BuildContext context) => RSurface(
    radius: 24,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (card.sign != null)
          SignPhoto(card: card.sign!, height: 178, fit: BoxFit.contain),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Rt(
                      integratedTitle(context, card),
                      raw: true,
                      size: card.dialogue == null ? 30 : 21,
                      weight: FontWeight.w800,
                    ),
                  ),
                  if (card.sign != null)
                    rIconButton(
                      'audio',
                      () => voice.say(card.sign!.ko),
                      label: 'Listen',
                      color: R.tealSoft,
                      foreground: R.teal,
                    ),
                  if (card.dialogue == null)
                    rIconButton(
                      'slow',
                      slowPrimary,
                      key: const ValueKey('integrated-slow'),
                      label: 'Listen slowly',
                      color: R.soft,
                      foreground: R.teal,
                    ),
                ],
              ),
              if (card.sign != null) ...[
                if (store.settings['roman'] == true)
                  Rt(card.sign!.roman, raw: true, size: 14, color: R.teal),
                Rt(
                  wordMeaning(context, card.sign!),
                  raw: true,
                  size: 17,
                  weight: FontWeight.w600,
                ),
              ],
              if (card.words.any((w) => w.ko != card.sign?.ko)) ...[
                const SizedBox(height: 14),
                Rt(
                  uiKey(context, 'uRelatedWords'),
                  raw: true,
                  size: 13,
                  color: R.muted,
                ),
                for (final word in card.words.where(
                  (w) => w.ko != card.sign?.ko,
                ))
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            key: ValueKey('integrated-word-${word.id}'),
                            onTap: () =>
                                showReferenceWord(context, word, store, voice),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Rt(word.ko, raw: true, size: 19),
                                  if (store.settings['roman'] == true)
                                    Rt(
                                      word.roman,
                                      raw: true,
                                      size: 12,
                                      color: R.teal,
                                    ),
                                  Rt(
                                    wordMeaning(context, word),
                                    raw: true,
                                    size: 14,
                                    weight: FontWeight.w400,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        rIconButton(
                          'audio',
                          () => voice.say(word.ko),
                          key: ValueKey('integrated-audio-${word.id}'),
                          label: uiKey(context, 'rWordListen', args: [word.ko]),
                          color: R.soft,
                        ),
                      ],
                    ),
                  ),
              ],
              if (card.expressions.isNotEmpty) ...[
                const SizedBox(height: 14),
                Rt(
                  uiKey(context, 'uUsefulExpressions'),
                  raw: true,
                  size: 13,
                  color: R.muted,
                ),
                for (final word in card.expressions)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Rt(word.example, raw: true, size: 19),
                              const SizedBox(height: 3),
                              Rt(
                                exampleMeaning(context, word),
                                raw: true,
                                size: 14,
                                weight: FontWeight.w400,
                              ),
                            ],
                          ),
                        ),
                        rIconButton(
                          'audio',
                          () => voice.say(word.example),
                          key: ValueKey('expression-audio-${word.id}'),
                          label: 'Play phrase',
                        ),
                      ],
                    ),
                  ),
              ],
              if (card.dialogue != null) ...[
                for (final line in card.dialogue!.lines)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: RSurface(
                      color: line.speaker == 'Traveler' ? R.tealSoft : R.soft,
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Rt(
                                  line.speaker,
                                  size: 12,
                                  color: R.teal,
                                ),
                              ),
                              rIconButton(
                                'audio',
                                () => voice.say(catalog.lineText(line)),
                                key: ValueKey(
                                  'dialogue-line-${line.id ?? line.wordId}',
                                ),
                                label: 'Play phrase',
                                color: Colors.transparent,
                              ),
                            ],
                          ),
                          Rt(catalog.lineText(line), raw: true, size: 19),
                          // In the Korean UI the meaning is the line itself.
                          if (dialogueMeaning(context, line, catalog).trim() !=
                              catalog.lineText(line).trim())
                            Rt(
                              dialogueMeaning(context, line, catalog),
                              raw: true,
                              size: 14,
                              weight: FontWeight.w400,
                            ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                RButton(
                  key: ValueKey('dialogue-play-${card.dialogue!.id}'),
                  onTap: () => voice.say(
                    card.dialogue!.lines.map(catalog.lineText).join(' '),
                  ),
                  child: const Rt(
                    'Play whole dialogue',
                    color: Colors.white,
                    size: 13,
                    align: TextAlign.center,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}
