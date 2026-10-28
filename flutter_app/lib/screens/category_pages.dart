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
  const CategoryIndexPage({
    super.key,
    required this.area,
    required this.store,
    required this.voice,
    this.catalog,
    this.extras = const [],
  });
  @override
  Widget build(BuildContext context) {
    final data = catalog ?? travelCatalog;
    return TravelPageFrame(
      title: area.title,
      child: SingleChildScrollView(
        key: PageStorageKey('${area.name}-categories-scroll'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CozyHeader(
              title: 'Korean for your trip',
              subtitle: area.description,
              art: area == ContentArea.signs ? 'camera' : 'book',
            ),
            TravelCategoryList(
              catalog: data,
              area: area.name,
              onSelect: (category) {
                Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => area == ContentArea.learn
                        ? CategoryLessonPage(
                            categoryId: category.id,
                            store: store,
                            voice: voice,
                            catalog: data,
                          )
                        : CategoryBrowsePage(
                            categoryId: category.id,
                            area: area,
                            store: store,
                            voice: voice,
                            catalog: data,
                          ),
                  ),
                );
              },
            ),
            ...extras,
          ],
        ),
      ),
    );
  }
}

class CategoryBrowsePage extends StatefulWidget {
  final String categoryId;
  final ContentArea area;
  final LearningStore store;
  final VoiceService voice;
  final TravelCatalog catalog;
  const CategoryBrowsePage({
    super.key,
    required this.categoryId,
    required this.area,
    required this.store,
    required this.voice,
    required this.catalog,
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
    return TravelPageFrame(
      title: category == null
          ? 'Content unavailable'
          : categoryName(context, category),
      child: SingleChildScrollView(
        key: PageStorageKey('${widget.area.name}-${widget.categoryId}-scroll'),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (category == null)
              const TravelEmpty('This category could not be found.')
            else ...[
              Text(categoryDescription(context, category)),
              const SizedBox(height: 16),
              TextField(
                key: const ValueKey('category-search'),
                onChanged: (text) => setState(() => query = text),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  labelText: ui(
                    context,
                    signs ? 'Search signs' : 'Search words',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                uiKey(
                  context,
                  signs ? 'tSignCount' : 'xe7fb629260',
                  args: ['${filtered.length}'],
                ),
              ),
              if (filtered.isEmpty)
                TravelEmpty(
                  query.trim().isNotEmpty
                      ? 'Try another search in this category.'
                      : signs
                      ? 'No sign images in this category yet. You can still explore its words and sentences.'
                      : 'No words in this category yet.',
                ),
              if (signs) ...[
                const SizedBox(height: 12),
                // Natural card heights keep long translations and large text readable.
                for (final sign in filtered)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Material(
                      color: CozyColors.paper,
                      borderRadius: BorderRadius.circular(18),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        key: ValueKey('browse-${sign.id}'),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => SignDetailPage(
                              categoryId: widget.categoryId,
                              signId: sign.id,
                              catalog: widget.catalog,
                              store: widget.store,
                              voice: widget.voice,
                            ),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SignPhoto(card: sign, height: 190),
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    sign.ko,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge,
                                  ),
                                  Text(wordMeaning(context, sign)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ] else
                for (final word in filtered) ...[
                  ListTile(
                    key: ValueKey('browse-${word.id}'),
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    title: Text(word.ko),
                    subtitle: Text(wordMeaning(context, word)),
                    trailing: KoreanAudioButton(
                      voice: widget.voice,
                      text: word.ko,
                      iconOnly: true,
                      label: 'Listen to ${word.ko}',
                    ),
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
                  const Divider(height: 1),
                ],
              AudioNotice(voice: widget.voice),
            ],
          ],
        ),
      ),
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

class CategoryLessonPage extends StatefulWidget {
  final String categoryId;
  final String? initialSignId;
  final LearningStore store;
  final VoiceService voice;
  final TravelCatalog? catalog;
  const CategoryLessonPage({
    super.key,
    required this.categoryId,
    this.initialSignId,
    required this.store,
    required this.voice,
    this.catalog,
  });
  @override
  State<CategoryLessonPage> createState() => _CategoryLessonState();
}

class _CategoryLessonState extends State<CategoryLessonPage> {
  int step = 0;
  final scroll = ScrollController();
  final signAnchor = GlobalKey();
  TravelCatalog get data => widget.catalog ?? travelCatalog;
  static const steps = ['Words', 'Signs', 'Sentences', 'Conversation'];
  @override
  void initState() {
    super.initState();
    if (widget.initialSignId != null) {
      step = 1;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && signAnchor.currentContext != null) {
          Scrollable.ensureVisible(
            signAnchor.currentContext!,
            alignment: .05,
            duration: Duration.zero,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void selectStep(int value) {
    widget.voice.stop();
    setState(() => step = value);
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final category = data.category(widget.categoryId);
    final words = data.wordsFor(widget.categoryId);
    final signs = data.signsFor(widget.categoryId);
    final sentences = data.sentencesFor(widget.categoryId);
    final dialogues = data.dialoguesFor(widget.categoryId);
    return TravelPageFrame(
      title: category == null
          ? 'Content unavailable'
          : categoryName(context, category),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (var i = 0; i < steps.length; i++)
                  ChoiceChip(
                    key: ValueKey('lesson-step-$i'),
                    selected: step == i,
                    label: Text('${i + 1} · ${ui(context, steps[i])}'),
                    onSelected: (_) => selectStep(i),
                  ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: scroll,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (category == null)
                    const TravelEmpty('This category could not be found.')
                  else ...[
                    Text(
                      uiKey(context, 'tStep', args: ['${step + 1}']),
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    LText(
                      steps[step],
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    if (step == 0) ...[
                      if (words.isEmpty)
                        const TravelEmpty('No words in this category yet.'),
                      for (final word in words) ...[
                        ReadableWord(
                          key: ValueKey('lesson-${word.id}'),
                          word: word,
                          store: widget.store,
                          voice: widget.voice,
                        ),
                        const Divider(height: 1),
                      ],
                    ],
                    if (step == 1) ...[
                      if (widget.initialSignId != null &&
                          data.sign(widget.categoryId, widget.initialSignId!) ==
                              null)
                        const TravelEmpty(
                          'This sign is not available in this category.',
                        ),
                      if (signs.isEmpty)
                        const TravelEmpty(
                          'No sign images in this category yet. You can still explore its words and sentences.',
                        ),
                      for (final sign in signs)
                        Padding(
                          key: sign.id == widget.initialSignId
                              ? signAnchor
                              : ValueKey('lesson-${sign.id}'),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SignPhoto(card: sign, height: 220),
                              ReadableWord(
                                word: sign,
                                store: widget.store,
                                voice: widget.voice,
                              ),
                              Text(
                                contentText(
                                  context,
                                  sign.id,
                                  'note',
                                  sign.note,
                                ),
                              ),
                              const Divider(height: 24),
                            ],
                          ),
                        ),
                    ],
                    if (step == 2) ...[
                      if (sentences.isEmpty)
                        const TravelEmpty('No sentences in this category yet.'),
                      for (final sentence in sentences) ...[
                        ReadableWord(
                          word: sentence,
                          store: widget.store,
                          voice: widget.voice,
                          sentence: true,
                        ),
                        const Divider(height: 1),
                      ],
                    ],
                    if (step == 3) ...[
                      const SizedBox(height: 12),
                      const LText('Learning example dialogue'),
                      if (dialogues.isEmpty)
                        const TravelEmpty(
                          'No conversations in this category yet.',
                        ),
                      for (final dialogue in dialogues) ...[
                        CozySection(
                          contentText(
                            context,
                            dialogue.id,
                            'title',
                            dialogue.title,
                          ),
                        ),
                        for (final line in dialogue.lines)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: CozySurface(
                              tint: line.speaker == 'Traveler'
                                  ? CozyColors.sky
                                  : CozyColors.mint,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  LText(
                                    line.speaker,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge,
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    data.lineText(line),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  Text(dialogueMeaning(context, line, data)),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: KoreanAudioButton(
                                      voice: widget.voice,
                                      text: data.lineText(line),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ],
                    AudioNotice(voice: widget.voice),
                    const SizedBox(height: 12),
                    if (step < 3)
                      FilledButton(
                        key: const ValueKey('lesson-next'),
                        onPressed: () => selectStep(step + 1),
                        child: LText(steps[step + 1]),
                      ),
                    if (step > 0)
                      TextButton(
                        onPressed: () => selectStep(step - 1),
                        child: const LText('Previous step'),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
