import 'package:flutter/material.dart';

import '../l10n/content_localization.dart';
import '../l10n/localization.dart';
import '../reading/lesson_collection.dart';
import '../reading/category_learning_store.dart';
import '../voice_service.dart';
import 'reference_widgets.dart';
import 'reference_integrated_card.dart';

String lessonCardMeaning(BuildContext context, LessonCard card) =>
    card.dialogue != null
    ? contentText(context, card.contentId, 'title', card.dialogue!.title)
    : card.phase == 2
    ? exampleMeaning(context, card.word!)
    : wordMeaning(context, card.word!);

class ReferenceCollection extends StatelessWidget {
  final LessonCollection collection;
  final VoiceService voice;
  final CategoryLearningStore? integrated;

  /// Opens the Learn tab when the collection is still empty.
  final VoidCallback? onLearn;
  const ReferenceCollection({
    super.key,
    required this.collection,
    required this.voice,
    this.integrated,
    this.onLearn,
  });
  @override
  Widget build(BuildContext context) => RPage(
    title: uiKey(context, 'cCollection'),
    child: ListenableBuilder(
      listenable: Listenable.merge([collection, ?integrated]),
      builder: (context, _) {
        final cards = collection.acquired.reversed.toList();
        final unified = [
          if (integrated != null)
            for (final category in integrated!.catalog.categories)
              for (final card in integrated!.cards(category.id))
                if (integrated!.earned(category.id).contains(card.id)) card,
        ];
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Rt(
              uiKey(
                context,
                cards.isEmpty && unified.isEmpty
                    ? 'uCollectionEmpty'
                    : 'cCollectionDescription',
              ),
              raw: true,
              size: 14,
            ),
            if (cards.isEmpty && unified.isEmpty && onLearn != null) ...[
              const SizedBox(height: 16),
              RButton(
                key: const ValueKey('collection-start-learning'),
                onTap: () {
                  Navigator.pop(context);
                  onLearn!();
                },
                child: Rt(
                  uiKey(context, 'uCollectionStart'),
                  raw: true,
                  color: Colors.white,
                ),
              ),
            ],
            const SizedBox(height: 16),
            for (final card in unified)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: RSurface(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Ri('collection', color: R.teal, size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Rt(
                              integratedTitle(context, card),
                              raw: true,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      Rt(
                        categoryName(
                          context,
                          integrated!.catalog.category(card.categoryId)!,
                        ),
                        raw: true,
                        size: 12,
                        color: R.muted,
                      ),
                      const SizedBox(height: 6),
                      Rt(
                        card.dialogue != null
                            ? contentText(
                                context,
                                card.dialogue!.id,
                                'title',
                                card.dialogue!.title,
                              )
                            : wordMeaning(
                                context,
                                card.sign ?? card.words.first,
                              ),
                        raw: true,
                        size: 14,
                        weight: FontWeight.w400,
                      ),
                      rIconButton(
                        'audio',
                        () => voice.say(
                          card.sign?.ko ??
                              card.dialogue?.lines
                                  .map(integrated!.catalog.lineText)
                                  .join(' ') ??
                              card.words.first.ko,
                        ),
                        label: 'Listen',
                      ),
                    ],
                  ),
                ),
              ),
            if (cards.isNotEmpty && integrated != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Rt(
                  uiKey(context, 'uEarlierCollection'),
                  raw: true,
                  size: 14,
                  color: R.muted,
                ),
              ),
            for (final card in cards)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: RSurface(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Rt(
                        '${categoryName(context, collection.catalog.category(card.categoryId)!)} · ${rStepLabel(context, card.phase)}',
                        raw: true,
                        size: 12,
                        color: R.muted,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(child: Rt(card.korean, raw: true, size: 20)),
                          rIconButton(
                            'audio',
                            () => voice.say(
                              card.dialogue == null
                                  ? card.korean
                                  : card.dialogue!.lines
                                        .map(collection.catalog.lineText)
                                        .join(' '),
                            ),
                            label: 'Listen',
                          ),
                        ],
                      ),
                      Rt(
                        lessonCardMeaning(context, card),
                        raw: true,
                        size: 14,
                        weight: FontWeight.w400,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}
