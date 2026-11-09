import 'package:flutter/material.dart';

import '../l10n/content_localization.dart';
import '../l10n/localization.dart';
import '../reading/lesson_collection.dart';
import '../voice_service.dart';
import 'reference_widgets.dart';

String lessonCardMeaning(BuildContext context, LessonCard card) =>
    card.dialogue != null
    ? contentText(context, card.contentId, 'title', card.dialogue!.title)
    : card.phase == 2
    ? exampleMeaning(context, card.word!)
    : wordMeaning(context, card.word!);

class ReferenceCollection extends StatelessWidget {
  final LessonCollection collection;
  final VoiceService voice;
  const ReferenceCollection({
    super.key,
    required this.collection,
    required this.voice,
  });
  @override
  Widget build(BuildContext context) => RPage(
    title: uiKey(context, 'cCollection'),
    child: ListenableBuilder(
      listenable: collection,
      builder: (context, _) {
        final cards = collection.acquired.reversed.toList();
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Rt(
              uiKey(
                context,
                cards.isEmpty ? 'cCollectionEmpty' : 'cCollectionDescription',
              ),
              raw: true,
              size: 14,
            ),
            const SizedBox(height: 16),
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
