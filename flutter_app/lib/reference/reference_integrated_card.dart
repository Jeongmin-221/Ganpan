import 'package:flutter/material.dart';

import '../content.dart';
import '../data/travel_catalog.dart';
import '../l10n/content_localization.dart';
import '../l10n/localization.dart';
import '../learning_store.dart';
import '../reading/integrated_cards.dart';
import '../voice_service.dart';
import '../widgets/sign_photo.dart';
import 'reference_card_quiz.dart';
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

/// The short label of a mini lesson step.
String stepLabel(BuildContext context, IntegratedCard card, String part) =>
    uiKey(context, switch (part) {
      'sign' => 'uStepSign',
      'words' when card.sign == null => 'uStepWord',
      'words' => 'uStepWords',
      'expressions' => 'uStepSentences',
      'quiz' => 'uStepQuiz',
      _ => 'sPhaseConversation',
    });

/// One step of a card's mini lesson: a single, focused piece of content.
class CardLessonStep extends StatelessWidget {
  final IntegratedCard card;
  final CardLesson lesson;
  final String part;
  final TravelCatalog catalog;
  final LearningStore store;
  final VoiceService voice;

  /// The check question was already answered (or the card is complete).
  final bool quizPassed;
  final VoidCallback? onQuizPassed;
  const CardLessonStep({
    super.key,
    required this.card,
    required this.lesson,
    required this.part,
    required this.catalog,
    required this.store,
    required this.voice,
    this.quizPassed = false,
    this.onQuizPassed,
  });

  bool get roman => store.settings['roman'] == true;

  Future<void> slow(String text) async {
    voice.rate = .315;
    try {
      await voice.say(text);
    } finally {
      voice.rate = (store.settings['speed'] as num).toDouble();
    }
  }

  Widget listenButtons(BuildContext context, String text, {String? slowKey}) =>
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _Pill(
            key: const ValueKey('lesson-listen'),
            icon: 'audio',
            label: rLabel(context, 'Listen'),
            onTap: () => voice.say(text),
            filled: true,
          ),
          _Pill(
            key: ValueKey(slowKey ?? 'integrated-slow'),
            icon: 'slow',
            label: rLabel(context, 'Listen slowly'),
            onTap: () => slow(text),
          ),
        ],
      );

  /// The card's main expression: picture, Korean, reading and meaning.
  Widget core(BuildContext context, Word word) {
    final height = (MediaQuery.sizeOf(context).height * .3).clamp(140.0, 240.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (CardPicture.available(catalog, card))
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: CardPicture(card: card, catalog: catalog, height: height),
          )
        else
          Container(
            height: 96,
            decoration: BoxDecoration(
              color: R.tealSoft,
              borderRadius: BorderRadius.circular(18),
            ),
            alignment: Alignment.center,
            child: const Ri('sentence', size: 40, color: R.teal),
          ),
        const SizedBox(height: 16),
        Rt(
          word.ko,
          key: const ValueKey('lesson-core'),
          raw: true,
          size: 34,
          weight: FontWeight.w800,
          height: 1.25,
        ),
        if (roman) Rt(word.roman, raw: true, size: 15, color: R.teal),
        const SizedBox(height: 2),
        Rt(
          wordMeaning(context, word),
          raw: true,
          size: 18,
          weight: FontWeight.w600,
          color: R.muted,
        ),
        if (word.context.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          Rt(
            wordContext(context, word),
            key: const ValueKey('lesson-core-context'),
            raw: true,
            size: 13,
            weight: FontWeight.w500,
            color: R.muted,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        const SizedBox(height: 16),
        listenButtons(context, word.ko),
      ],
    );
  }

  Widget heading(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Rt(text, raw: true, size: 14, color: R.muted),
  );

  Widget words(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      heading(context, uiKey(context, 'uStepWords')),
      for (final word in lesson.words)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: RSurface(
            color: const Color(0xfff6f8f4),
            radius: 18,
            child: InkWell(
              key: ValueKey('integrated-word-${word.id}'),
              onTap: () => showReferenceWord(context, word, store, voice),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Rt(
                            word.ko,
                            raw: true,
                            size: 24,
                            weight: FontWeight.w800,
                            height: 1.25,
                          ),
                          if (roman)
                            Rt(word.roman, raw: true, size: 13, color: R.teal),
                          Rt(
                            wordMeaning(context, word),
                            raw: true,
                            size: 15,
                            weight: FontWeight.w500,
                          ),
                        ],
                      ),
                    ),
                    rIconButton(
                      'audio',
                      () => voice.say(word.ko),
                      key: ValueKey('integrated-audio-${word.id}'),
                      label: uiKey(context, 'rWordListen', args: [word.ko]),
                      color: R.tealSoft,
                      foreground: R.teal,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
    ],
  );

  Widget sentences(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      heading(context, uiKey(context, 'uStepSentences')),
      for (final word in lesson.sentences)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: RSurface(
            color: R.tealSoft.withValues(alpha: .55),
            radius: 18,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Rt(
                  word.example,
                  raw: true,
                  size: 22,
                  weight: FontWeight.w800,
                  height: 1.35,
                ),
                const SizedBox(height: 4),
                Rt(
                  exampleMeaning(context, word),
                  raw: true,
                  size: 15,
                  weight: FontWeight.w500,
                  color: R.muted,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _Pill(
                      key: ValueKey('expression-audio-${word.id}'),
                      icon: 'audio',
                      label: rLabel(context, 'Listen'),
                      onTap: () => voice.say(word.example),
                      filled: true,
                    ),
                    _Pill(
                      key: ValueKey('expression-slow-${word.id}'),
                      icon: 'slow',
                      label: rLabel(context, 'Listen slowly'),
                      onTap: () => slow(word.example),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
    ],
  );

  Widget dialogue(BuildContext context) {
    final d = lesson.dialogue!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A sign card already showed its picture in the first step.
        if (card.sign == null && CardPicture.available(catalog, card)) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: CardPicture(card: card, catalog: catalog, height: 150),
          ),
          const SizedBox(height: 12),
        ],
        Rt(
          contentText(context, d.id, 'title', d.title),
          raw: true,
          size: 19,
          weight: FontWeight.w800,
        ),
        const SizedBox(height: 10),
        for (final line in d.lines)
          Align(
            alignment: line.speaker == 'Traveler'
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: .88,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: RSurface(
                  color: line.speaker == 'Traveler'
                      ? R.tealSoft
                      : const Color(0xfff3f1ea),
                  radius: 16,
                  padding: const EdgeInsets.fromLTRB(14, 8, 4, 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Rt(line.speaker, size: 11, color: R.teal),
                            Rt(
                              catalog.lineText(line),
                              raw: true,
                              size: 18,
                              weight: FontWeight.w700,
                            ),
                            // In the Korean UI the meaning is the line itself.
                            if (dialogueMeaning(
                                  context,
                                  line,
                                  catalog,
                                ).trim() !=
                                catalog.lineText(line).trim())
                              Rt(
                                dialogueMeaning(context, line, catalog),
                                raw: true,
                                size: 13,
                                weight: FontWeight.w500,
                                color: R.muted,
                              ),
                          ],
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
                        foreground: R.teal,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 6),
        RButton(
          key: ValueKey('dialogue-play-${d.id}'),
          color: Colors.white,
          border: R.outline,
          onTap: () => voice.say(d.lines.map(catalog.lineText).join(' ')),
          child: const Rt(
            'Play whole dialogue',
            color: R.teal,
            size: 14,
            align: TextAlign.center,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => switch (part) {
    'sign' => core(context, lesson.core!),
    'words' when card.sign == null => core(context, lesson.core!),
    'words' => words(context),
    'expressions' => sentences(context),
    'quiz' => CardQuizView(
      card: card,
      quiz: lesson.quiz!,
      catalog: catalog,
      voice: voice,
      passed: quizPassed,
      onPassed: onQuizPassed ?? () {},
    ),
    _ => dialogue(context),
  };
}

class _Pill extends StatelessWidget {
  final String icon, label;
  final VoidCallback onTap;
  final bool filled;
  const _Pill({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.filled = false,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: filled ? R.teal : Colors.white,
    shape: StadiumBorder(side: BorderSide(color: filled ? R.teal : R.outline)),
    child: InkWell(
      customBorder: const StadiumBorder(),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Ri(icon, size: 20, color: filled ? Colors.white : R.teal),
              const SizedBox(width: 6),
              Flexible(
                child: Rt(
                  label,
                  raw: true,
                  size: 14,
                  color: filled ? Colors.white : R.teal,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A card's picture: a photo in which the sign's Korean is readable,
/// otherwise the labelled practice illustration of the sign.
class CardPicture extends StatelessWidget {
  final IntegratedCard card;
  final TravelCatalog catalog;
  final double height;

  /// Grid thumbnails: no labels or captions, which stay in the lesson.
  final bool compact;
  const CardPicture({
    super.key,
    required this.card,
    required this.catalog,
    required this.height,
    this.compact = false,
  });

  /// Whether this card has any picture at all.
  static bool available(TravelCatalog catalog, IntegratedCard card) =>
      cardPhoto(card) != null || cardImage(catalog, card) != null;

  @override
  Widget build(BuildContext context) {
    final photo = cardPhoto(card);
    final art = cardImage(catalog, card);
    Widget fallback() => art == null
        ? const SizedBox.shrink()
        : SignPhoto(
            card: art,
            height: height,
            label: !compact,
            compact: compact,
            fit: BoxFit.contain,
          );
    if (photo == null) return fallback();
    return SizedBox(
      key: ValueKey('card-photo-${photo.asset}'),
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Photos are stored pre-cropped to 4:3 around the subject.
          Image.asset(
            photo.asset,
            fit: BoxFit.cover,
            semanticLabel: integratedTitle(context, card),
            errorBuilder: (_, _, _) => fallback(),
          ),
          if (!compact)
            Positioned(
              right: 8,
              bottom: 8,
              left: 8,
              child: Align(
                alignment: Alignment.centerRight,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xaa000000),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    child: Text(
                      photo.aiGenerated
                          ? uiKey(context, 'rSignPhotoCaption')
                          : photo.credit,
                      key: const ValueKey('card-photo-credit'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: Colors.white, fontSize: 9),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
