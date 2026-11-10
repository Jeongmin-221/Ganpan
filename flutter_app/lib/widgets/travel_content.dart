import 'package:flutter/material.dart';

import '../content.dart';
import '../data/travel_catalog.dart';
import '../l10n/localization.dart';
import '../l10n/content_localization.dart';
import '../learning_store.dart';
import '../theme/cozy_tokens.dart';
import '../voice_service.dart';
import 'cozy_widgets.dart';
import 'korean_audio_button.dart';

/// One visual definition used by all three category browsers.
(IconData, Color) categoryAppearance(String id) => switch (id) {
  'restaurant' => (Icons.restaurant_rounded, CozyColors.peach),
  'cafe' => (Icons.local_cafe_outlined, CozyColors.yellow),
  'transport' => (Icons.train_outlined, CozyColors.sky),
  'shopping' => (Icons.shopping_bag_outlined, const Color(0xffffe6ea)),
  'stay' => (Icons.bed_outlined, const Color(0xffece8fb)),
  'directions' => (Icons.near_me_outlined, CozyColors.mint),
  'sightseeing' => (Icons.photo_camera_outlined, CozyColors.yellow),
  _ => (Icons.chat_bubble_outline_rounded, CozyColors.mint),
};

class TravelCategoryList extends StatelessWidget {
  final TravelCatalog catalog;
  final ValueChanged<TravelCategory> onSelect;
  final String area;
  const TravelCategoryList({
    super.key,
    required this.catalog,
    required this.onSelect,
    required this.area,
  });
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final category in catalog.categories) ...[
        Material(
          color: CozyColors.paper,
          borderRadius: BorderRadius.circular(16),
          child: ListTile(
            key: ValueKey('$area-category-${category.id}'),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            leading: DecoratedBox(
              decoration: BoxDecoration(
                color: categoryAppearance(category.id).$2,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(11),
                child: Icon(
                  categoryAppearance(category.id).$1,
                  color: CozyColors.ink,
                ),
              ),
            ),
            title: Text(
              categoryName(context, category),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            subtitle: Text(
              uiKey(
                context,
                'tCategoryCounts',
                args: [
                  '${catalog.wordsFor(category.id).length}',
                  '${catalog.lessonsFor(category.id).length}',
                ],
              ),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => onSelect(category),
          ),
        ),
        const SizedBox(height: 10),
      ],
    ],
  );
}

class TravelPageFrame extends StatelessWidget {
  final String title;
  final Widget child;
  final List<Widget>? actions;
  final bool showHeader;
  const TravelPageFrame({
    super.key,
    required this.title,
    required this.child,
    this.actions,
    this.showHeader = true,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: showHeader
        ? GanpanAppBar(context: context, title: LText(title), actions: actions)
        : null,
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: child,
        ),
      ),
    ),
  );
}

class TravelEmpty extends StatelessWidget {
  final String message;
  const TravelEmpty(this.message, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 16),
    child: CozyEmpty(title: 'Nothing here yet', message: message),
  );
}

class AudioNotice extends StatelessWidget {
  final VoiceService voice;
  const AudioNotice({super.key, required this.voice});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: voice,
    builder: (context, _) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Semantics(
        liveRegion: true,
        child: LText(
          voice.status,
          style: TextStyle(
            color: voice.hasError
                ? Theme.of(context).colorScheme.error
                : CozyColors.muted,
          ),
        ),
      ),
    ),
  );
}

class ReadableWord extends StatelessWidget {
  final Word word;
  final LearningStore store;
  final VoiceService voice;
  final bool sentence;
  const ReadableWord({
    super.key,
    required this.word,
    required this.store,
    required this.voice,
    this.sentence = false,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          sentence ? word.example : word.ko,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 5),
        if (Localizations.localeOf(context).languageCode == 'ko')
          Text(uiKey(context, 'tMeaning')),
        Text(
          sentence ? exampleMeaning(context, word) : wordMeaning(context, word),
        ),
        if (!sentence &&
            store.settings['roman'] == true &&
            word.roman.isNotEmpty)
          Text(word.roman, style: Theme.of(context).textTheme.bodySmall),
        Align(
          alignment: Alignment.centerLeft,
          child: KoreanAudioButton(
            voice: voice,
            text: sentence ? word.example : word.ko,
          ),
        ),
      ],
    ),
  );
}
