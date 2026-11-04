import 'package:flutter/material.dart';

import '../data/travel_catalog.dart';
import '../l10n/localization.dart';
import '../l10n/content_localization.dart';
import '../learning_store.dart';
import '../theme/cozy_tokens.dart';
import '../travel/travel_store.dart';
import '../voice_service.dart';
import '../widgets/cozy_widgets.dart';
import '../widgets/korean_audio_button.dart';
import '../widgets/sign_photo.dart';
import '../widgets/travel_content.dart';
import '../reading/reading_position.dart';
import 'category_explorers.dart';
import '../reference/reference_lesson.dart';
import '../reference/reference_widgets.dart';

enum ContentArea {
  learn('Learn', 'Choose a situation. Read, listen and understand.'),
  vocabulary('Vocabulary', 'Find the words you need for your trip.'),
  signs('Signs', 'Explore signs by travel situation.');

  final String title, description;
  const ContentArea(this.title, this.description);
}

class CategoryIndexPage extends StatelessWidget {
  final ContentArea area;
  final LearningStore store;
  final VoiceService voice;
  final TravelCatalog? catalog;
  final List<Widget> extras;
  final bool showHeader;
  const CategoryIndexPage({
    super.key,
    required this.area,
    required this.store,
    required this.voice,
    this.catalog,
    this.extras = const [],
    this.showHeader = true,
  });
  @override
  Widget build(BuildContext context) {
    final data = catalog ?? travelCatalog;
    void start(TravelCategory category) => Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CategoryLessonPage(
          categoryId: category.id,
          store: store,
          voice: voice,
          catalog: data,
        ),
      ),
    );
    return TravelPageFrame(
      title: area.title,
      showHeader: showHeader,
      child: switch (area) {
        ContentArea.learn => LearningCarousel(
          catalog: data,
          onStart: start,
          extras: extras,
        ),
        ContentArea.vocabulary => VocabularyAccordion(
          catalog: data,
          store: store,
          voice: voice,
          extras: extras,
        ),
        ContentArea.signs => SignsExplorer(
          catalog: data,
          store: store,
          voice: voice,
          extras: extras,
        ),
      },
    );
  }
}

class CategoryBrowsePage extends StatefulWidget {
  final String categoryId;
  final ContentArea area;
  final LearningStore store;
  final VoiceService voice;
  final TravelCatalog catalog;
  final bool embedded;
  const CategoryBrowsePage({
    super.key,
    required this.categoryId,
    required this.area,
    required this.store,
    required this.voice,
    required this.catalog,
    this.embedded = false,
  });
  @override
  State<CategoryBrowsePage> createState() => _CategoryBrowseState();
}

class _CategoryBrowseState extends State<CategoryBrowsePage> {
  String query = '';
  @override
  Widget build(BuildContext context) {
    final category = widget.catalog.category(widget.categoryId);
    final signs = widget.area == ContentArea.signs;
    final items = signs
        ? widget.catalog.signsFor(widget.categoryId)
        : widget.catalog.wordsFor(widget.categoryId);
    final filtered = items
        .where(
          (word) =>
              '${word.ko} ${word.en} ${word.roman} ${wordMeaning(context, word)}'
                  .toLowerCase()
                  .contains(query.trim().toLowerCase()),
        )
        .toList();
    final body = ListView(
      key: PageStorageKey('${widget.area.name}-${widget.categoryId}-scroll'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      children: [
        if (category == null)
          const TravelEmpty('This category could not be found.')
        else ...[
          TextField(
            key: const ValueKey('category-search'),
            onChanged: (value) => setState(() => query = value),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: ui(context, signs ? 'Search signs' : 'Search words'),
            ),
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            TravelEmpty(
              signs
                  ? (items.isEmpty
                        ? 'No sign images in this category yet. You can still read its words, sentences and conversations.'
                        : 'No signs found in this category.')
                  : 'No words found in this category.',
            ),
          if (signs)
            LayoutBuilder(
              builder: (context, bounds) {
                final width = (bounds.maxWidth - 16) / 3;
                var labelHeight = 20.0;
                for (final word in filtered) {
                  final painter = TextPainter(
                    text: TextSpan(
                      text: word.ko,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.35,
                      ),
                    ),
                    textDirection: Directionality.of(context),
                    textScaler: MediaQuery.textScalerOf(context),
                  )..layout(maxWidth: width - 8);
                  if (painter.height > labelHeight) {
                    labelHeight = painter.height;
                  }
                  painter.dispose();
                }
                return GridView.builder(
                  key: const ValueKey('sign-thumbnail-grid'),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 12,
                    mainAxisExtent: width + labelHeight + 12,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final word = filtered[i];
                    return Semantics(
                      button: true,
                      label: word.ko,
                      child: Material(
                        color: CozyColors.paper,
                        borderRadius: BorderRadius.circular(12),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          key: ValueKey('browse-${word.id}'),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => SignDetailPage(
                                categoryId: widget.categoryId,
                                signId: word.id,
                                catalog: widget.catalog,
                                store: widget.store,
                                voice: widget.voice,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SignPhoto(
                                card: word,
                                height: width,
                                fit: BoxFit.cover,
                                label: false,
                                compact: true,
                              ),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(4, 6, 4, 4),
                                child: Text(
                                  word.ko,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            )
          else
            for (final word in filtered)
              ListTile(
                key: ValueKey('browse-${word.id}'),
                title: Text(word.ko),
                subtitle: Text(wordMeaning(context, word)),
                trailing: KoreanAudioButton(voice: widget.voice, text: word.ko),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => WordDetailPage(
                      categoryId: widget.categoryId,
                      wordId: word.id,
                      catalog: widget.catalog,
                      store: widget.store,
                      voice: widget.voice,
                    ),
                  ),
                ),
              ),
          if (!signs) AudioNotice(voice: widget.voice),
        ],
      ],
    );
    return widget.embedded
        ? body
        : TravelPageFrame(
            title: category == null
                ? 'Content unavailable'
                : categoryName(context, category),
            child: body,
          );
  }
}

class WordDetailPage extends StatefulWidget {
  final String categoryId, wordId;
  final TravelCatalog catalog;
  final LearningStore store;
  final VoiceService voice;
  const WordDetailPage({
    super.key,
    required this.categoryId,
    required this.wordId,
    required this.catalog,
    required this.store,
    required this.voice,
  });
  @override
  State<WordDetailPage> createState() => _WordDetailState();
}

class _WordDetailState extends State<WordDetailPage> {
  late final book = TravelStore(widget.store.prefs, legacy: widget.store);
  bool saving = false;
  @override
  void dispose() {
    book.dispose();
    super.dispose();
  }

  Future<void> mark(bool learned) async {
    setState(() => saving = true);
    await book.mark(widget.wordId, learned: learned, review: !learned);
    if (mounted) setState(() => saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final word = widget.catalog
        .wordsFor(widget.categoryId)
        .where((w) => w.id == widget.wordId)
        .firstOrNull;
    return TravelPageFrame(
      title: 'Word details',
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (word == null)
              const TravelEmpty('This word could not be found.')
            else ...[
              ReadableWord(
                word: word,
                store: widget.store,
                voice: widget.voice,
              ),
              if (word.example.isNotEmpty) ...[
                const CozySection('Example sentence'),
                ReadableWord(
                  word: word,
                  store: widget.store,
                  voice: widget.voice,
                  sentence: true,
                ),
              ],
              if (book.state(word.id)['learned'] == true)
                const LText('Marked as learned'),
              if (book.state(word.id)['review'] == true)
                const LText('Review again'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: saving ? null : () => mark(true),
                child: const LText('Mark as learned'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: saving ? null : () => mark(false),
                child: const LText('Review again'),
              ),
              if (book.warning != null) LText(book.warning!),
              AudioNotice(voice: widget.voice),
            ],
          ],
        ),
      ),
    );
  }
}

class SignDetailPage extends StatelessWidget {
  final String categoryId, signId;
  final TravelCatalog catalog;
  final LearningStore store;
  final VoiceService voice;
  const SignDetailPage({
    super.key,
    required this.categoryId,
    required this.signId,
    required this.catalog,
    required this.store,
    required this.voice,
  });
  @override
  Widget build(BuildContext context) {
    final sign = catalog.sign(categoryId, signId);
    return TravelPageFrame(
      title: 'Sign details',
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (sign == null)
              const TravelEmpty('This sign is not available in this category.')
            else ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SignPhoto(card: sign, height: 240),
              ),
              const SizedBox(height: 12),
              ReadableWord(word: sign, store: store, voice: voice),
              LText(
                contentText(context, sign.id, 'context', sign.context),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Text(contentText(context, sign.id, 'note', sign.note)),
              AudioNotice(voice: voice),
              FilledButton.icon(
                key: const ValueKey('learn-this-sign'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => CategoryLessonPage(
                      categoryId: categoryId,
                      initialSignId: signId,
                      store: store,
                      voice: voice,
                      catalog: catalog,
                    ),
                  ),
                ),
                icon: const Icon(Icons.menu_book_outlined),
                label: const LText('Learn this sign'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Preserved entry point for legacy category routes. The actual reader is the
/// same three-phase view used by the main tabs, so bookmarks have one meaning.
class CategoryLessonPage extends StatefulWidget {
  final String categoryId;
  final String? initialSignId;
  final int initialStep;
  final double? initialOffset;
  final LearningStore store;
  final VoiceService voice;
  final TravelCatalog? catalog;
  const CategoryLessonPage({
    super.key,
    required this.categoryId,
    this.initialSignId,
    this.initialStep = 0,
    this.initialOffset,
    required this.store,
    required this.voice,
    this.catalog,
  });
  @override
  State<CategoryLessonPage> createState() => _CategoryLessonState();
}

class _CategoryLessonState extends State<CategoryLessonPage> {
  ReadingPositionStore? _ownedReading;
  @override
  void dispose() {
    _ownedReading?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.catalog ?? travelCatalog;
    final category = data.category(widget.categoryId);
    if (category == null) {
      return const RPage(
        title: 'Learn',
        child: Center(child: Text('No topic available.')),
      );
    }
    final reading =
        ReadingScope.of(context) ??
        (_ownedReading ??= ReadingPositionStore(widget.store.prefs));
    return ReferenceLesson(
      category: category,
      store: widget.store,
      voice: widget.voice,
      reading: reading,
      catalog: data,
      initialSignId: widget.initialSignId,
      initialStep: widget.initialStep,
      initialOffset: widget.initialOffset ?? 0,
    );
  }
}
