import 'package:flutter/material.dart';

import '../data/travel_catalog.dart';
import '../l10n/content_localization.dart';
import '../l10n/localization.dart';
import '../learning_store.dart';
import '../theme/cozy_tokens.dart';
import '../voice_service.dart';
import '../widgets/category_scene.dart';
import '../widgets/korean_audio_button.dart';
import '../widgets/travel_content.dart';
import 'category_pages.dart';

class LearningCarousel extends StatefulWidget {
  final TravelCatalog catalog;
  final ValueChanged<TravelCategory> onStart;
  final List<Widget> extras;
  const LearningCarousel({
    super.key,
    required this.catalog,
    required this.onStart,
    this.extras = const [],
  });
  @override
  State<LearningCarousel> createState() => _LearningCarouselState();
}

class _LearningCarouselState extends State<LearningCarousel> {
  final controller = PageController();
  int index = 0;
  void move(int next) {
    if (MediaQuery.disableAnimationsOf(context)) {
      controller.jumpToPage(next);
    } else {
      controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: PageView.builder(
          key: const ValueKey('learning-carousel'),
          controller: controller,
          itemCount: widget.catalog.categories.length,
          onPageChanged: (value) => setState(() => index = value),
          itemBuilder: (context, i) {
            final category = widget.catalog.categories[i];
            final compact = MediaQuery.textScalerOf(context).scale(1) > 1.4;
            return LayoutBuilder(
              builder: (context, bounds) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: bounds.maxHeight),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: categoryAppearance(category.id).$2,
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: compact
                                  ? 110
                                  : (bounds.maxHeight * .42).clamp(120, 240),
                              width: 250,
                              child: CategoryScene(categoryId: category.id),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              categoryName(context, category),
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.headlineLarge,
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                key: ValueKey('learn-category-${category.id}'),
                                onPressed: () => widget.onStart(category),
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: Text(
                                  uiKey(context, 'uStartLearning'),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        child: Row(
          children: [
            IconButton(
              key: const ValueKey('category-previous'),
              tooltip: uiKey(context, 'uPreviousCategory'),
              onPressed: index == 0 ? null : () => move(index - 1),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            Expanded(
              child: Semantics(
                liveRegion: true,
                label: uiKey(
                  context,
                  'uCategoryPosition',
                  args: ['${index + 1}', '${widget.catalog.categories.length}'],
                ),
                child: ExcludeSemantics(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < widget.catalog.categories.length; i++)
                        Padding(
                          padding: const EdgeInsets.all(3),
                          child: AnimatedContainer(
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 180),
                            width: i == index ? 22 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: i == index
                                  ? CozyColors.ink
                                  : CozyColors.line,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('category-next'),
              tooltip: uiKey(context, 'uNextCategory'),
              onPressed: index == widget.catalog.categories.length - 1
                  ? null
                  : () => move(index + 1),
              icon: const Icon(Icons.arrow_forward_rounded),
            ),
          ],
        ),
      ),
      if (widget.extras.isNotEmpty) ...widget.extras,
    ],
  );
}

class VocabularyAccordion extends StatefulWidget {
  final TravelCatalog catalog;
  final LearningStore store;
  final VoiceService voice;
  final List<Widget> extras;
  const VocabularyAccordion({
    super.key,
    required this.catalog,
    required this.store,
    required this.voice,
    this.extras = const [],
  });
  @override
  State<VocabularyAccordion> createState() => _VocabularyAccordionState();
}

class _VocabularyAccordionState extends State<VocabularyAccordion> {
  String? expanded;
  String query = '';
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    key: const PageStorageKey('vocabulary-categories-scroll'),
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
    child: Column(
      children: [
        TextField(
          key: const ValueKey('category-search'),
          onChanged: (value) =>
              setState(() => query = value.trim().toLowerCase()),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: ui(context, 'Search words'),
          ),
        ),
        const SizedBox(height: 12),
        for (final category in widget.catalog.categories) ...[
          Semantics(
            expanded: expanded == category.id,
            child: ListTile(
              key: ValueKey('vocabulary-category-${category.id}'),
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              leading: Icon(categoryAppearance(category.id).$1),
              title: Text(
                categoryName(context, category),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              trailing: Icon(
                expanded == category.id
                    ? Icons.keyboard_arrow_down_rounded
                    : Icons.chevron_right_rounded,
              ),
              onTap: () {
                widget.voice.stop();
                setState(
                  () => expanded = expanded == category.id ? null : category.id,
                );
              },
            ),
          ),
          AnimatedSize(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 180),
            alignment: Alignment.topCenter,
            child: expanded != category.id
                ? const SizedBox.shrink()
                : Column(
                    children: [
                      for (final word
                          in widget.catalog
                              .wordsFor(category.id)
                              .where(
                                (word) =>
                                    '${word.ko} ${word.en} ${word.roman} ${wordMeaning(context, word)}'
                                        .toLowerCase()
                                        .contains(query),
                              ))
                        InkWell(
                          key: ValueKey('browse-${word.id}'),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => WordDetailPage(
                                categoryId: category.id,
                                wordId: word.id,
                                catalog: widget.catalog,
                                store: widget.store,
                                voice: widget.voice,
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only(left: 14),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    child: Text(
                                      word.ko,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    wordMeaning(context, word),
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium,
                                  ),
                                ),
                                KoreanAudioButton(
                                  key: ValueKey('word-audio-${word.id}'),
                                  voice: widget.voice,
                                  text: word.ko,
                                  iconOnly: true,
                                  label: 'Listen to ${word.ko}',
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (widget.catalog
                          .wordsFor(category.id)
                          .where(
                            (word) =>
                                '${word.ko} ${word.en} ${word.roman} ${wordMeaning(context, word)}'
                                    .toLowerCase()
                                    .contains(query),
                          )
                          .isEmpty)
                        const TravelEmpty('No words found in this category.'),
                    ],
                  ),
          ),
          const Divider(height: 1),
        ],
        ListenableBuilder(
          listenable: widget.voice,
          builder: (context, _) => widget.voice.hasError
              ? AudioNotice(voice: widget.voice)
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 12),
        ...widget.extras,
      ],
    ),
  );
}

class SignsExplorer extends StatefulWidget {
  final TravelCatalog catalog;
  final LearningStore store;
  final VoiceService voice;
  final List<Widget> extras;
  const SignsExplorer({
    super.key,
    required this.catalog,
    required this.store,
    required this.voice,
    this.extras = const [],
  });
  @override
  State<SignsExplorer> createState() => _SignsExplorerState();
}

class _SignsExplorerState extends State<SignsExplorer> {
  late String categoryId = widget.catalog.categories.first.id;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            for (final category in widget.catalog.categories)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  key: ValueKey('signs-category-${category.id}'),
                  showCheckmark: false,
                  label: Text(categoryName(context, category)),
                  selected: categoryId == category.id,
                  onSelected: (_) {
                    widget.voice.stop();
                    setState(() => categoryId = category.id);
                  },
                ),
              ),
          ],
        ),
      ),
      Expanded(
        child: CategoryBrowsePage(
          key: ValueKey('sign-grid-$categoryId'),
          categoryId: categoryId,
          area: ContentArea.signs,
          store: widget.store,
          voice: widget.voice,
          catalog: widget.catalog,
          embedded: true,
        ),
      ),
      ...widget.extras,
    ],
  );
}
