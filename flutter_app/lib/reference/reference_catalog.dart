import 'package:flutter/material.dart';

import '../content.dart';
import '../data/travel_catalog.dart';
import '../l10n/content_localization.dart';
import '../l10n/localization.dart';
import '../learning_store.dart';
import '../data/sign_curriculum.dart';
import '../reading/integrated_cards.dart';
import '../reading/reading_position.dart';
import '../travel/travel_store.dart';
import '../voice_service.dart';
import '../theme/category_theme.dart';
import '../widgets/sign_photo.dart';
import 'reference_widgets.dart';
import 'reference_saved.dart';
import 'reference_collection.dart';
import 'reference_integrated_card.dart';

class ReferenceLearn extends StatefulWidget {
  final int initialCategory;
  final ReadingPositionStore reading;
  final ValueChanged<TravelCategory> onStart;
  const ReferenceLearn({
    super.key,
    required this.initialCategory,
    required this.reading,
    required this.onStart,
  });
  @override
  State<ReferenceLearn> createState() => ReferenceLearnState();
}

class ReferenceLearnState extends State<ReferenceLearn> {
  static int get count => travelCategories.length;

  /// The carousel pages are unbounded and map to categories modulo [count],
  /// starting far from page 0, so swiping past either end wraps around with
  /// the same one-page animation the arrows use.
  static int get origin => count * 1000;
  late int index = widget.initialCategory;
  late final pages = PageController(initialPage: origin + index);

  /// The page an arrow animation is heading to, so rapid taps accumulate.
  int? target;
  int motion = 0;

  int get page => pages.hasClients && pages.position.hasContentDimensions
      ? (pages.page ?? origin + index).round()
      : origin + index;

  /// Moves [delta] categories forward or back, wrapping at both ends.
  void step(int delta) {
    if (!pages.hasClients) {
      setState(() => index = (index + delta) % count);
      return;
    }
    final next = (target ?? page) + delta;
    go(next);
  }

  /// Shows category [next] (any integer; it wraps) along the shortest way.
  void move(int next) {
    next = next % count;
    if (!pages.hasClients) {
      setState(() => index = next);
      return;
    }
    final from = target ?? page;
    var delta = (next - from % count) % count;
    if (delta > count / 2) delta -= count;
    go(from + delta);
  }

  void go(int next) {
    final request = ++motion;
    if (MediaQuery.disableAnimationsOf(context)) {
      target = null;
      pages.jumpToPage(next);
      return;
    }
    target = next;
    pages
        .animateToPage(
          next,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOut,
        )
        .whenComplete(() {
          if (mounted && motion == request) target = null;
        });
  }

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  Widget start(TravelCategory c) => RButton(
    key: ValueKey('learn-category-${c.id}'),
    onTap: () => widget.onStart(c),
    child: Rt(
      widget.reading.integrated.state(c.id).position == null &&
              widget.reading.forCategory(c.id) == null
          ? 'Start'
          : 'Resume',
      color: Colors.white,
      size: 17,
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) => Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, pageBounds) =>
                NotificationListener<ScrollStartNotification>(
                  // A finger drag takes over from any arrow animation still running.
                  onNotification: (n) {
                    if (n.dragDetails != null) target = null;
                    return false;
                  },
                  child: PageView.builder(
                    key: const ValueKey('learning-carousel'),
                    controller: pages,
                    onPageChanged: (v) {
                      final i = v % count;
                      if (i == index) return;
                      setState(() => index = i);
                      CategoryThemeScope.read(context)
                          ?.select(travelCategories[i].id);
                    },
                    itemBuilder: (context, page) {
                      final i = page % count;
                      final c = travelCategories[i];
                      final study = widget.reading.integrated;
                      final name = categoryName(context, c);
                      final compact = bounds.maxHeight < 420;
                      return SingleChildScrollView(
                        key: ValueKey('learning-category-${c.id}'),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: pageBounds.maxHeight,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Center(
                                  child: RSurface(
                                    color: const Color(0xd9ffffff),
                                    radius: 20,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 12,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Rt(
                                          name,
                                          raw: true,
                                          size: 25,
                                          weight: FontWeight.w800,
                                          align: TextAlign.center,
                                        ),
                                        if (name.trim() != R.korean[i].trim())
                                          Rt(
                                            R.korean[i],
                                            raw: true,
                                            size: 15,
                                            color: R.accents[i],
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (compact) ...[
                                  const SizedBox(height: 12),
                                  start(c),
                                ],
                                SizedBox(
                                  height: compact
                                      ? 40
                                      : (bounds.maxHeight * .47).clamp(90, 300),
                                ),
                                RSurface(
                                  color: const Color(0xe6ffffff),
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Rt(
                                        uiKey(
                                          context,
                                          'uProgress',
                                          args: [
                                            '${(study.progress(c.id) * 100).round()}',
                                          ],
                                        ),
                                        raw: true,
                                        size: 14,
                                      ),
                                      const SizedBox(height: 6),
                                      LinearProgressIndicator(
                                        value: study.progress(c.id),
                                        minHeight: 4,
                                      ),
                                      const SizedBox(height: 6),
                                      Rt(
                                        uiKey(
                                          context,
                                          'uCompletedCount',
                                          args: [
                                            '${study.completed(c.id).length}',
                                            '${study.cards(c.id).length}',
                                          ],
                                        ),
                                        raw: true,
                                        size: 12,
                                        color: R.muted,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
          ),
        ),
        // Keep controls out of Scrollable's drag recognizer. A down on an
        // arrow must not hold/cancel the PageView animation it just started.
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  rIconButton(
                    'left',
                    () => step(-1),
                    key: const ValueKey('category-previous'),
                    label: 'Previous topic',
                    border: R.outline,
                  ),
                  Expanded(
                    child: Rt(
                      '${index + 1} / $count',
                      raw: true,
                      size: 12,
                      align: TextAlign.center,
                    ),
                  ),
                  rIconButton(
                    'right',
                    () => step(1),
                    key: const ValueKey('category-next'),
                    label: 'Next topic',
                    border: R.outline,
                  ),
                ],
              ),
              if (bounds.maxHeight >= 420) ...[
                const SizedBox(height: 12),
                start(travelCategories[index]),
              ],
              if (CategoryThemeScope.watch(context)?.saveFailed == true)
                TextButton(
                  onPressed: () =>
                      CategoryThemeScope.read(context)
                          ?.select(travelCategories[index].id),
                  child: const Rt(
                    'Could not save. Please retry.',
                    size: 12,
                    color: R.red,
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

class ReferenceWords extends StatefulWidget {
  final LearningStore store;
  final VoiceService voice;
  final VoidCallback onTranslate;
  final VoidCallback? onLearn;
  final int openSavedRequest;
  const ReferenceWords({
    super.key,
    required this.store,
    required this.voice,
    required this.onTranslate,
    this.onLearn,
    this.openSavedRequest = 0,
  });
  @override
  State<ReferenceWords> createState() => _ReferenceWordsState();
}

class _ReferenceWordsState extends State<ReferenceWords> {
  String? expanded = 'restaurant';
  String query = '';
  late bool showSaved = widget.openSavedRequest > 0;
  @override
  void didUpdateWidget(covariant ReferenceWords oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.openSavedRequest != widget.openSavedRequest) showSaved = true;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
          child: Row(
            children: [
              for (final option in [
                (false, 'Study words'),
                (true, 'Saved translations'),
              ])
                Expanded(
                  child: RButton(
                    key: ValueKey(option.$1 ? 'words-saved' : 'words-study'),
                    selected: showSaved == option.$1,
                    color: showSaved == option.$1 ? Colors.white : R.soft,
                    onTap: () => setState(() => showSaved = option.$1),
                    child: Rt(option.$2, size: 13, align: TextAlign.center),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: RButton(
            key: const ValueKey('words-collection'),
            color: R.tealSoft,
            onTap: () async {
              final reading = ReadingScope.of(context);
              if (reading == null) return;
              await widget.voice.stop();
              if (!context.mounted) return;
              await Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => ReferenceCollection(
                    collection: reading.collection,
                    integrated: reading.integrated,
                    voice: widget.voice,
                    onLearn: widget.onLearn,
                  ),
                ),
              );
              widget.voice.stop();
            },
            child: Rt(
              uiKey(context, 'cCollection'),
              raw: true,
              size: 13,
              color: R.teal,
            ),
          ),
        ),
        Expanded(
          child: showSaved
              ? SavedExpressions(
                  store: widget.store,
                  voice: widget.voice,
                  onTranslate: widget.onTranslate,
                )
              : _studyWords(context),
        ),
      ],
    );
  }

  Widget _studyWords(BuildContext context) {
    final q = query.trim().toLowerCase();
    final results = travelCatalog.vocabulary
        .where(
          (w) => '${w.ko} ${w.roman} ${w.en} ${wordMeaning(context, w)}'
              .toLowerCase()
              .contains(q),
        )
        .toList();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: TextField(
            key: const ValueKey('category-search'),
            onChanged: (v) => setState(() => query = v),
            decoration: InputDecoration(
              hintText: rLabel(context, 'Search Korean or English'),
              prefixIcon: const Padding(
                padding: EdgeInsets.all(12),
                child: Ri('search', size: 22, color: R.muted),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: R.outline),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: R.blue),
              ),
            ),
          ),
        ),
        Expanded(
          child: ListView(
            primary: false,
            key: const PageStorageKey('reference-words'),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              if (q.isNotEmpty) ...[
                Rt(
                  resultCountLabel(context, results.length),
                  raw: true,
                  size: 13,
                  color: R.muted,
                ),
                const SizedBox(height: 10),
                if (results.isEmpty)
                  RSurface(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Rt(
                          'No matching words',
                          size: 16,
                          weight: FontWeight.w800,
                        ),
                        const SizedBox(height: 6),
                        const Rt(
                          'Try a shorter word, or use the translator.',
                          size: 13,
                          weight: FontWeight.w400,
                          color: R.muted,
                          align: TextAlign.center,
                        ),
                        const SizedBox(height: 14),
                        RButton(
                          onTap: widget.onTranslate,
                          color: R.tealSoft,
                          child: const Rt('Open translator', color: R.teal),
                        ),
                      ],
                    ),
                  )
                else
                  RSurface(
                    child: Column(
                      children: [for (final w in results) _word(w)],
                    ),
                  ),
              ] else
                for (final c in travelCategories) ...[
                  RSurface(
                    border: expanded == c.id ? R.outline : R.line,
                    color: expanded == c.id
                        ? const Color(0xf5f4faf6)
                        : const Color(0xf7ffffff),
                    child: Column(
                      children: [
                        Semantics(
                          expanded: expanded == c.id,
                          child: InkWell(
                            key: ValueKey('vocabulary-category-${c.id}'),
                            onTap: () {
                              widget.voice.stop();
                              setState(
                                () => expanded = expanded == c.id ? null : c.id,
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  rCategoryIcon(c),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Rt(
                                      categoryName(context, c),
                                      raw: true,
                                      size: 16,
                                      weight: FontWeight.w800,
                                    ),
                                  ),
                                  Ri(
                                    expanded == c.id ? 'down' : 'right',
                                    size: 20,
                                    color: R.muted,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        if (expanded == c.id)
                          for (final w in travelCatalog.wordsFor(c.id))
                            _word(w),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _word(Word w) {
    final status = widget.store.progressFor(w.id)?.status;
    final travel = TravelStore(widget.store.prefs, legacy: widget.store);
    final travelState = travel.state(w.id);
    travel.dispose();
    final known =
        travelState['learned'] == true ||
        status == LearningStatus.known ||
        status == LearningStatus.reviewCompleted;
    final review =
        travelState['review'] == true ||
        status == LearningStatus.reviewNeeded ||
        widget.store.isDue(w.id);
    return Container(
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: Color(0xffeef2f7))),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              key: ValueKey('browse-${w.id}'),
              onTap: () async {
                await showReferenceWord(context, w, widget.store, widget.voice);
                if (mounted) setState(() {});
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 6,
                    children: [
                      Rt(w.ko, raw: true, size: 18, weight: FontWeight.w800),
                      if (widget.store.settings['roman'] == true)
                        Rt(
                          w.roman,
                          raw: true,
                          size: 12,
                          weight: FontWeight.w600,
                          color: R.blue,
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Rt(
                    wordMeaning(context, w),
                    raw: true,
                    size: 14,
                    weight: FontWeight.w400,
                    color: const Color(0xff3a4a5e),
                  ),
                  if (known || review)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: review ? const Color(0xfffff1d6) : R.tealSoft,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Rt(
                          review ? 'Review' : 'Memorized',
                          size: 11,
                          weight: FontWeight.w800,
                          color: review ? const Color(0xff8a4b00) : R.teal,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          rIconButton(
            'audio',
            () => widget.voice.say(w.ko),
            key: ValueKey('word-audio-${w.id}'),
            label: uiKey(context, 'rWordListen', args: [w.ko]),
            size: 48,
            color: R.soft,
            foreground: R.blue,
          ),
          const SizedBox(width: 8),
          const Ri('right', size: 16, color: R.muted),
        ],
      ),
    );
  }
}

Future<void> showReferenceWord(
  BuildContext context,
  Word w,
  LearningStore store,
  VoiceService voice,
) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  backgroundColor: CategoryThemeScope.visualOf(context).canvas
      .withValues(alpha: .95),
  builder: (context) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .9,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RHeader(
            'Words',
            leading: rIconButton(
              'close',
              () => Navigator.pop(context),
              label: 'Close',
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Rt(w.ko, raw: true, size: 32, weight: FontWeight.w800),
                  if (store.settings['roman'] == true)
                    Rt(w.roman, raw: true, color: R.blue),
                  const SizedBox(height: 8),
                  Rt(wordMeaning(context, w), raw: true, size: 20),
                  if (w.example.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Rt(w.example, raw: true, size: 21),
                    const SizedBox(height: 6),
                    Rt(
                      exampleMeaning(context, w),
                      raw: true,
                      size: 14,
                      weight: FontWeight.w400,
                      color: R.muted,
                    ),
                  ],
                  const SizedBox(height: 20),
                  RButton(
                    onTap: () => voice.say(w.ko),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Ri('audio', color: Colors.white),
                        SizedBox(width: 8),
                        Rt('Listen', color: Colors.white),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: RButton(
                          onTap: () async {
                            await markReferenceWord(w, store, known: false);
                            if (context.mounted) Navigator.pop(context);
                          },
                          color: R.soft,
                          child: const Rt('Review again', color: R.blue),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: RButton(
                          onTap: () async {
                            await markReferenceWord(w, store, known: true);
                            if (context.mounted) Navigator.pop(context);
                          },
                          color: R.teal,
                          child: const Rt('I know', color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  ),
).whenComplete(voice.stop);

class ReferenceSigns extends StatefulWidget {
  final LearningStore store;
  final VoiceService voice;
  final void Function(TravelCategory, {ReadingPosition? resume, String? signId})
  onLearn;
  const ReferenceSigns({
    super.key,
    required this.store,
    required this.voice,
    required this.onLearn,
  });
  @override
  State<ReferenceSigns> createState() => _ReferenceSignsState();
}

class _ReferenceSignsState extends State<ReferenceSigns> {
  String? categoryId;
  @override
  Widget build(BuildContext context) {
    // Only signs that are learning cards: real signs and notices, in the
    // order the category lessons teach them.
    final items = travelCatalog.lessonSigns(categoryId);
    final category = categoryId == null
        ? null
        : travelCatalog.category(categoryId!);
    return Column(
      children: [
        SizedBox(
          height: 64 + (MediaQuery.textScalerOf(context).scale(13) - 13) * 2,
          child: ListView(
            primary: false,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            children: [
              for (final id in [null, ...travelCategories.map((c) => c.id)])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: RButton(
                    key: ValueKey('sign-filter-${id ?? 'all'}'),
                    height: 48,
                    selected: categoryId == id,
                    radius: 999,
                    onTap: () {
                      widget.voice.stop();
                      setState(() => categoryId = id);
                    },
                    color: categoryId == id ? R.ink : Colors.white,
                    border: categoryId == id ? R.ink : R.outline,
                    child: Rt(
                      id == null
                          ? 'All'
                          : id == 'cafe'
                          ? 'Café'
                          : travelCatalog.category(id)!.name,
                      size: 13,
                      weight: FontWeight.w800,
                      color: categoryId == id ? Colors.white : R.ink,
                    ),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            primary: false,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Rt(
                      category == null ? 'All signs' : category.name,
                      size: 17,
                      weight: FontWeight.w800,
                    ),
                  ),
                  Flexible(
                    child: Rt(
                      signCountLabel(context, items.length),
                      raw: true,
                      size: 12,
                      weight: FontWeight.w600,
                      color: R.muted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (items.isEmpty)
                RSurface(
                  padding: const EdgeInsets.all(24),
                  radius: 20,
                  child: Column(
                    children: [
                      rCategoryIcon(
                        category!,
                        size: 56,
                        iconSize: 28,
                        radius: 16,
                      ),
                      const SizedBox(height: 12),
                      Rt(
                        uiKey(
                          context,
                          'rSignsEmptyCategory',
                          args: [rLabel(context, R.icon(category))],
                        ),
                        raw: true,
                        size: 17,
                        weight: FontWeight.w800,
                        align: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      const Rt(
                        "You can still learn this topic's words and sentences.",
                        size: 14,
                        weight: FontWeight.w400,
                        color: R.muted,
                        align: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      RButton(
                        onTap: () => widget.onLearn(category),
                        child: Rt(
                          uiKey(
                            context,
                            'rLearnCategory',
                            args: [rLabel(context, R.icon(category))],
                          ),
                          raw: true,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      RButton(
                        onTap: () => setState(() => categoryId = null),
                        color: Colors.white,
                        border: R.outline,
                        child: const Rt('Show all signs'),
                      ),
                    ],
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, bounds) {
                    // Never negative, even on the near-zero first Android frame.
                    final width = ((bounds.maxWidth - 20) / 3).clamp(
                      0.0,
                      double.infinity,
                    );
                    return Wrap(
                      spacing: 10,
                      runSpacing: 14,
                      children: [
                        for (final w in items)
                          SizedBox(
                            width: width,
                            child: InkWell(
                              key: ValueKey('browse-${w.id}'),
                              borderRadius: BorderRadius.circular(14),
                              onTap: () {
                                widget.voice.stop();
                                Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) => ReferenceSignDetail(
                                      word: w,
                                      store: widget.store,
                                      voice: widget.voice,
                                      onLearn: () {
                                        final id =
                                            categoryId ??
                                            signLessonFor(w.id)?.category ??
                                            travelMemberships[w.id]!.first;
                                        widget.onLearn(
                                          travelCatalog.category(id)!,
                                          signId: w.id,
                                        );
                                      },
                                    ),
                                  ),
                                );
                              },
                              child: RSurface(
                                radius: 14,
                                color: const Color(0xf7ffffff),
                                child: Column(
                                  children: [
                                    ReferenceSignArt(
                                      word: w,
                                      height: width,
                                      radius: 14,
                                    ),
                                    const SizedBox(height: 6),
                                    Rt(
                                      w.ko,
                                      raw: true,
                                      size: 15,
                                      weight: FontWeight.w800,
                                      align: TextAlign.center,
                                    ),
                                    const SizedBox(height: 2),
                                    Rt(
                                      wordMeaning(context, w),
                                      raw: true,
                                      size: 12,
                                      weight: FontWeight.w400,
                                      color: R.muted,
                                      align: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class ReferenceSignArt extends StatelessWidget {
  final Word word;
  final double height, radius;
  const ReferenceSignArt({
    super.key,
    required this.word,
    this.height = 250,
    this.radius = 22,
  });
  @override
  Widget build(BuildContext context) {
    final card = integratedSignCard(travelCatalog, word.id);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: card == null
          ? SignPhoto(card: word, height: height, compact: true, label: false)
          : CardPicture(
              key: ValueKey('sign-art-photo-${cardPhoto(card)?.asset}'),
              card: card,
              catalog: travelCatalog,
              height: height,
              compact: true,
            ),
    );
  }
}

class ReferenceSignDetail extends StatefulWidget {
  final Word word;
  final LearningStore store;
  final VoiceService voice;
  final VoidCallback onLearn;
  const ReferenceSignDetail({
    super.key,
    required this.word,
    required this.store,
    required this.voice,
    required this.onLearn,
  });
  @override
  State<ReferenceSignDetail> createState() => _ReferenceSignDetailState();
  bool savedAlready() {
    final travel = TravelStore(store.prefs, legacy: store);
    final found = travel.saved.any(
      (p) =>
          p.ko.trim() == word.ko.trim() &&
          p.en.trim().toLowerCase() == word.en.trim().toLowerCase(),
    );
    travel.dispose();
    return found;
  }

  Future<PhraseSave> save(BuildContext context) async {
    final travel = TravelStore(store.prefs, legacy: store);
    // Marked as a sign so the saved list does not ask for a translation source.
    final result = await travel.add(word.ko, word.en, origin: 'sign');
    travel.dispose();
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Rt(
              result == PhraseSave.saved
                  ? 'Phrase saved.'
                  : result == PhraseSave.duplicate
                  ? 'Already saved.'
                  : 'Could not save this phrase.',
              color: Colors.white,
            ),
          ),
        );
    }
    return result;
  }

  /// A read-only view of the current curriculum, not the legacy sign examples.
  IntegratedCard? get card => integratedSignCard(travelCatalog, word.id);
}

class _ReferenceSignDetailState extends State<ReferenceSignDetail> {
  Word get word => widget.word;
  LearningStore get store => widget.store;
  VoiceService get voice => widget.voice;
  IntegratedCard? get card => widget.card;
  bool opening = false;

  Future<void> learn() async {
    if (opening) return;
    setState(() => opening = true);
    try {
      await voice.stop();
      if (mounted && ModalRoute.of(context)?.isCurrent != false) {
        widget.onLearn();
      }
    } finally {
      if (mounted) setState(() => opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = card;
    final lesson = current == null ? null : cardLesson(current);
    final roman = store.settings['roman'] == true;
    final contextText = wordContext(context, word).trim();
    final note = contentText(context, word.id, 'note', word.note).trim();
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) voice.stop();
      },
      child: RPage(
        title: word.ko,
        footer: rFooter(
          Row(
            children: [
              StatefulBuilder(
                builder: (context, setSaved) {
                  var saved = widget.savedAlready();
                  return rIconButton(
                    saved ? 'check' : 'bookmark',
                    () async {
                      final result = await widget.save(context);
                      if (result != PhraseSave.failed && context.mounted) {
                        setSaved(() => saved = true);
                      }
                    },
                    key: const ValueKey('sign-detail-save'),
                    label: saved ? 'Already saved.' : 'Save sign',
                    size: 52,
                    radius: 14,
                    color: saved ? R.tealSoft : Colors.white,
                    foreground: saved ? R.teal : R.ink,
                    border: R.outline,
                  );
                },
              ),
              const SizedBox(width: 10),
              Expanded(
                child: RButton(
                  key: const ValueKey('learn-this-sign'),
                  onTap: current == null || opening ? null : learn,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Rt(
                          uiKey(context, 'uStartLearning'),
                          raw: true,
                          size: 15,
                          color: Colors.white,
                          align: TextAlign.center,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Ri('arrow', size: 20, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        child: ListView(
          key: const ValueKey('sign-detail-content'),
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            if (current != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: LayoutBuilder(
                    builder: (context, bounds) => CardPicture(
                      card: current,
                      catalog: travelCatalog,
                      height: bounds.maxHeight,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 16),
            RSurface(
              radius: 20,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Rt(word.ko, raw: true, size: 30),
                            if (roman)
                              Rt(
                                word.roman,
                                raw: true,
                                size: 14,
                                color: R.teal,
                              ),
                          ],
                        ),
                      ),
                      rIconButton(
                        'audio',
                        () => voice.say(word.ko),
                        key: const ValueKey('sign-detail-audio'),
                        label: uiKey(context, 'rWordListen', args: [word.ko]),
                        color: R.tealSoft,
                        foreground: R.teal,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Rt(wordMeaning(context, word), raw: true, size: 19),
                  if (contextText.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Rt(contextText, raw: true, size: 13, color: R.muted),
                  ],
                  if (note.isNotEmpty && note != contextText) ...[
                    const SizedBox(height: 8),
                    Rt(note, raw: true, size: 14, weight: FontWeight.w400),
                  ],
                  if (lesson != null) ...[
                    const SizedBox(height: 24),
                    Rt(uiKey(context, 'uStepWords'), raw: true, size: 17),
                    const SizedBox(height: 8),
                    for (final related in lesson.words)
                      Padding(
                        key: ValueKey('sign-detail-word-${related.id}'),
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Rt(related.ko, raw: true, size: 21),
                                  if (roman)
                                    Rt(
                                      related.roman,
                                      raw: true,
                                      size: 12,
                                      color: R.teal,
                                    ),
                                  Rt(
                                    wordMeaning(context, related),
                                    raw: true,
                                    size: 14,
                                    weight: FontWeight.w500,
                                  ),
                                ],
                              ),
                            ),
                            rIconButton(
                              'audio',
                              () => voice.say(related.ko),
                              key: ValueKey(
                                'sign-detail-word-audio-${related.id}',
                              ),
                              label: uiKey(
                                context,
                                'rWordListen',
                                args: [related.ko],
                              ),
                              foreground: R.teal,
                              color: Colors.transparent,
                            ),
                          ],
                        ),
                      ),
                    if (lesson.dialogue case final dialogue?) ...[
                      const SizedBox(height: 24),
                      Rt(
                        uiKey(context, 'sPhaseConversation'),
                        raw: true,
                        size: 17,
                      ),
                      const SizedBox(height: 4),
                      Rt(
                        contentText(
                          context,
                          dialogue.id,
                          'title',
                          dialogue.title,
                        ),
                        raw: true,
                        size: 14,
                        color: R.muted,
                      ),
                      const SizedBox(height: 8),
                      for (final (lineIndex, line) in dialogue.lines.indexed)
                        Padding(
                          key: ValueKey(
                            'sign-detail-line-${line.id ?? '${dialogue.id}-${line.wordId ?? 'row'}-$lineIndex'}',
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Rt(line.speaker, size: 12, color: R.teal),
                                    Rt(
                                      travelCatalog.lineText(line),
                                      raw: true,
                                      size: 18,
                                    ),
                                    if (dialogueMeaning(
                                          context,
                                          line,
                                          travelCatalog,
                                        ).trim() !=
                                        travelCatalog.lineText(line).trim())
                                      Rt(
                                        dialogueMeaning(
                                          context,
                                          line,
                                          travelCatalog,
                                        ),
                                        raw: true,
                                        size: 14,
                                        color: R.muted,
                                        weight: FontWeight.w500,
                                      ),
                                  ],
                                ),
                              ),
                              rIconButton(
                                'audio',
                                () => voice.say(travelCatalog.lineText(line)),
                                key: ValueKey(
                                  'sign-detail-line-audio-${line.id ?? '${dialogue.id}-${line.wordId ?? 'row'}-$lineIndex'}',
                                ),
                                label: 'Play phrase',
                                color: Colors.transparent,
                                foreground: R.teal,
                              ),
                            ],
                          ),
                        ),
                    ],
                  ],
                  ListenableBuilder(
                    listenable: voice,
                    builder: (context, _) => voice.hasError
                        ? Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Semantics(
                              liveRegion: true,
                              child: Rt(voice.status, size: 13, color: R.red),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> markReferenceWord(
  Word word,
  LearningStore store, {
  required bool known,
}) async {
  if (cardFor(word.id) != null) {
    await store.mark(word.id, known ? 'known' : 'review');
    return;
  }
  final travel = TravelStore(store.prefs, legacy: store);
  await travel.mark(word.id, learned: known, review: !known);
  travel.dispose();
}
