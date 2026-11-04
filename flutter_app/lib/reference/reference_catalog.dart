import 'package:flutter/material.dart';

import '../content.dart';
import '../data/travel_catalog.dart';
import '../l10n/content_localization.dart';
import '../l10n/localization.dart';
import '../learning_store.dart';
import '../reading/reading_position.dart';
import '../travel/travel_store.dart';
import '../voice_service.dart';
import '../theme/category_theme.dart';
import '../widgets/sign_photo.dart';
import 'reference_widgets.dart';
import 'reference_saved.dart';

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
  late int index = widget.initialCategory;
  late final pages = PageController(initialPage: index);
  void move(int next) {
    next = (next + travelCategories.length) % travelCategories.length;
    if (pages.hasClients) {
      if (MediaQuery.disableAnimationsOf(context)) {
        pages.jumpToPage(next);
      } else {
        pages.animateToPage(
          next,
          duration: const Duration(milliseconds: 240),
          curve: Curves.easeOut,
        );
      }
    } else {
      setState(() => index = next);
    }
  }

  @override
  void dispose() {
    pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = travelCategories[index];
    final p = widget.reading.value;
    final step = p?.categoryId == c.id ? p!.step : -1;
    final completed = widget.reading.completedPhases(c.id);
    return LayoutBuilder(
      builder: (context, bounds) {
        final compact = bounds.maxHeight < 480;
        final start = RButton(
          key: ValueKey('learn-category-${c.id}'),
          height: 56,
          radius: 18,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          onTap: () => widget.onStart(c),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Ri('play', size: 22, color: Colors.white),
              const SizedBox(width: 10),
              Flexible(
                child: Rt(
                  step < 0 ? 'Start' : 'Resume',
                  size: 18,
                  color: Colors.white,
                  align: TextAlign.center,
                ),
              ),
            ],
          ),
        );
        var sceneryHeight =
            (compact ? 120.0 : (bounds.maxHeight * .42).clamp(180.0, 330.0)) +
            (MediaQuery.textScalerOf(context).scale(26) - 26) * 2;
        // The category title must fit even when a narrow screen and large
        // system text wrap it onto several lines. Keep Start first in landscape.
        for (final category in travelCategories) {
          final painter =
              TextPainter(
                text: TextSpan(
                  text: categoryName(context, category),
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontFamilyFallback: ['Noto Sans KR'],
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
                textDirection: Directionality.of(context),
                textScaler: MediaQuery.textScalerOf(context),
                locale: Localizations.localeOf(context),
              )..layout(
                maxWidth: (bounds.maxWidth - 104).clamp(48, double.infinity),
              );
          final needed =
              painter.height +
              MediaQuery.textScalerOf(context).scale(16) * 1.5 +
              64;
          if (needed > sceneryHeight) sceneryHeight = needed;
          painter.dispose();
        }
        return ListView(
          primary: false,
          key: const PageStorageKey('reference-learn'),
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            if (compact) ...[start, const SizedBox(height: 12)],
            SizedBox(
              height: sceneryHeight,
              child: PageView.builder(
                key: const ValueKey('learning-carousel'),
                controller: pages,
                itemCount: travelCategories.length,
                onPageChanged: (v) {
                  setState(() => index = v);
                  CategoryThemeScope.read(context)
                      ?.select(travelCategories[v].id);
                },
                itemBuilder: (context, i) => Align(
                  key: ValueKey('learning-category-${travelCategories[i].id}'),
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    child: RSurface(
                      color: const Color(0xe6ffffff),
                      radius: 22,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Rt(
                            categoryName(context, travelCategories[i]),
                            raw: true,
                            size: 26,
                            weight: FontWeight.w800,
                            align: TextAlign.center,
                            height: 1.25,
                          ),
                          const SizedBox(height: 4),
                          Rt(
                            R.korean[i],
                            raw: true,
                            size: 16,
                            color: R.accents[i],
                            align: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (CategoryThemeScope.watch(context)?.saveFailed == true)
              TextButton(
                onPressed: () => CategoryThemeScope.read(context)?.select(c.id),
                child: Rt(
                  'Could not save. Please retry.',
                  size: 12,
                  color: R.red,
                ),
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                rIconButton(
                  'left',
                  () => move(index - 1),
                  key: const ValueKey('category-previous'),
                  label: 'Previous topic',
                  border: R.outline,
                ),
                Expanded(
                  child: Semantics(
                    label: uiKey(
                      context,
                      'rTopicPosition',
                      args: ['${index + 1}', '${travelCategories.length}'],
                    ),
                    liveRegion: true,
                    child: ExcludeSemantics(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < travelCategories.length; i++)
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: i == index ? 20 : 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: i == index ? R.blue : R.outline,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                rIconButton(
                  'right',
                  () => move(index + 1),
                  key: const ValueKey('category-next'),
                  label: 'Next topic',
                  border: R.outline,
                ),
              ],
            ),
            const SizedBox(height: 16),
            RSurface(
              radius: 20,
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (step >= 0) ...[
                    Rt(
                      uiKey(
                        context,
                        'rReadingStage',
                        args: [rStepLabel(context, step)],
                      ),
                      raw: true,
                      size: 13,
                      color: R.muted,
                    ),
                    const SizedBox(height: 12),
                  ],
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < 3; i++)
                        Expanded(
                          child: Semantics(
                            key: ValueKey('learn-position-$i'),
                            container: true,
                            selected: i == step,
                            label: rStepLabel(context, i),
                            hint: completed.contains(i)
                                ? uiKey(context, 'sReadComplete')
                                : null,
                            child: ExcludeSemantics(
                              child: Column(
                                children: [
                                  Container(
                                    width: 48,
                                    height: 48,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: i == step ? R.blue : R.soft,
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Ri(
                                      completed.contains(i)
                                          ? 'check'
                                          : R.stepIcons[i],
                                      color: i == step ? Colors.white : R.blue,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Rt(
                                    rStepLabel(context, i),
                                    raw: true,
                                    size: 12,
                                    weight: i == step
                                        ? FontWeight.w800
                                        : FontWeight.w600,
                                    color: i == step ? R.blue : R.muted,
                                    align: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (!compact) start,
          ],
        );
      },
    );
  }
}

class ReferenceWords extends StatefulWidget {
  final LearningStore store;
  final VoiceService voice;
  final VoidCallback onTranslate;
  final int openSavedRequest;
  const ReferenceWords({
    super.key,
    required this.store,
    required this.voice,
    required this.onTranslate,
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
                    color: showSaved == option.$1 ? R.soft : Colors.white,
                    onTap: () => setState(() => showSaved = option.$1),
                    child: Rt(option.$2, size: 13, align: TextAlign.center),
                  ),
                ),
            ],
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
    final items = [
      ...(categoryId == null
          ? travelCatalog.signs
          : travelCatalog.signsFor(categoryId!)),
    ];
    const order = [
      'sign:open',
      'sign:exit',
      'sign:takeaway',
      'sign:coffee',
      'sign:gimbap',
      'sign:pharmacy',
    ];
    items.sort((a, b) {
      int rank(Word w) => order.contains(w.id)
          ? order.indexOf(w.id)
          : order.length + travelCatalog.signs.indexOf(w);
      return rank(a).compareTo(rank(b));
    });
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
                    final width = (bounds.maxWidth - 20) / 3;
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
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: SignPhoto(
      card: word,
      height: height,
      label: false,
      compact: height <= 150,
      fit: BoxFit.cover,
    ),
  );
}

class ReferenceSignDetail extends StatelessWidget {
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
  Future<void> save(BuildContext context) async {
    final travel = TravelStore(store.prefs, legacy: store);
    final result = await travel.add(word.ko, word.en);
    travel.dispose();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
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
  }

  @override
  Widget build(BuildContext context) {
    final categories = travelMemberships[word.id]!
        .map((id) => travelCatalog.category(id)!)
        .toList();
    return RPage(
      title: 'Sign',
      footer: rFooter(
        Row(
          children: [
            rIconButton(
              'bookmark',
              () => save(context),
              label: 'Save sign',
              size: 52,
              radius: 14,
              border: R.outline,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: RButton(
                key: const ValueKey('learn-this-sign'),
                onTap: onLearn,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Rt(
                        uiKey(
                          context,
                          'rLearnWithCategory',
                          args: [rLabel(context, R.icon(categories.first))],
                        ),
                        raw: true,
                        size: 15,
                        weight: FontWeight.w800,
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
        primary: false,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: SignPhoto(
              card: word,
              height: 280,
              label: false,
              focusRegion: false,
            ),
          ),
          const SizedBox(height: 6),
          Rt(
            word.image?.endsWith('.svg') == true
                ? uiKey(context, 'sOriginalArt')
                : uiKey(context, 'rSignPhotoCaption'),
            raw: true,
            size: 11,
            weight: FontWeight.w600,
            color: R.muted,
          ),
          if (word.example.isNotEmpty) ...[
            const SizedBox(height: 14),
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
                            Rt(
                              word.ko,
                              raw: true,
                              size: 32,
                              weight: FontWeight.w800,
                            ),
                            if (store.settings['roman'] == true)
                              Rt(
                                word.roman,
                                raw: true,
                                size: 15,
                                weight: FontWeight.w600,
                                color: R.blue,
                              ),
                          ],
                        ),
                      ),
                      rIconButton(
                        'audio',
                        () => voice.say(word.ko),
                        key: const ValueKey('sign-detail-audio'),
                        label: 'Listen',
                        size: 56,
                        color: R.blue,
                        foreground: Colors.white,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Rt(
                    wordMeaning(context, word),
                    raw: true,
                    size: 20,
                    weight: FontWeight.w800,
                  ),
                  ListenableBuilder(
                    listenable: voice,
                    builder: (context, _) => voice.hasError
                        ? Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Rt(voice.status, size: 13, color: R.red),
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(height: 10),
                  Rt(
                    contentText(context, word.id, 'note', word.note),
                    raw: true,
                    size: 15,
                    weight: FontWeight.w400,
                    color: const Color(0xff3a4a5e),
                    height: 1.55,
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final c in categories)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: R.tints[R.index(c)],
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Rt(
                            c.id == 'cafe' ? 'Café' : c.name,
                            size: 12,
                            color: R.accents[R.index(c)],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            RSurface(
              radius: 20,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Rt(
                    word.id == 'sign:open' ? 'OPPOSITE SIGN' : 'EXAMPLE',
                    size: 12,
                    weight: FontWeight.w800,
                    color: R.muted,
                    spacing: 1,
                  ),
                  const SizedBox(height: 6),
                  Rt(
                    word.id == 'sign:open' ? '영업 종료' : word.example,
                    raw: true,
                    size: 18,
                    weight: FontWeight.w800,
                  ),
                  const SizedBox(height: 6),
                  Rt(
                    word.id == 'sign:open'
                        ? 'Closed'
                        : exampleMeaning(context, word),
                    size: 14,
                    weight: FontWeight.w400,
                    color: R.muted,
                  ),
                ],
              ),
            ),
          ],
        ],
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
