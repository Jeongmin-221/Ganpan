import 'package:flutter/material.dart';

import '../content.dart';
import '../data/travel_catalog.dart';
import '../l10n/content_localization.dart';
import '../l10n/localization.dart';
import '../learning_store.dart';
import '../reading/reading_position.dart';
import '../travel/travel_store.dart';
import '../voice_service.dart';
import 'reference_widgets.dart';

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
    return ListView(
      primary: false,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        SizedBox(
          height: 340 + (MediaQuery.textScalerOf(context).scale(28) - 28) * 10,
          child: PageView.builder(
            key: const ValueKey('learning-carousel'),
            controller: pages,
            itemCount: travelCategories.length,
            onPageChanged: (v) => setState(() => index = v),
            itemBuilder: (context, i) {
              final item = travelCategories[i];
              return Container(
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: R.tints[i],
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      left: -50,
                      top: -50,
                      child: Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: .45),
                        ),
                      ),
                    ),
                    Positioned(
                      right: -30,
                      bottom: -40,
                      child: Transform.rotate(
                        angle: .314,
                        child: Container(
                          width: 150,
                          height: 150,
                          decoration: BoxDecoration(
                            color: R.accents[i].withValues(alpha: .08),
                            borderRadius: BorderRadius.circular(40),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 44,
                      top: 36,
                      child: CircleAvatar(
                        radius: 9,
                        backgroundColor: R.accents[i].withValues(alpha: .25),
                      ),
                    ),
                    Positioned(
                      left: 50,
                      bottom: 70,
                      child: CircleAvatar(
                        radius: 5,
                        backgroundColor: R.accents[i].withValues(alpha: .3),
                      ),
                    ),
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 28,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 132,
                              height: 132,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(40),
                                boxShadow: [
                                  BoxShadow(
                                    color: R.ink.withValues(alpha: .1),
                                    blurRadius: 28,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Ri(
                                R.icon(item),
                                size: 68,
                                stroke: 1.5,
                                color: R.accents[i],
                              ),
                            ),
                            const SizedBox(height: 20),
                            Rt(
                              item.id == 'cafe' ? 'Café' : item.name,
                              size: 28,
                              weight: FontWeight.w800,
                              align: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Rt(
                              R.korean[i],
                              raw: true,
                              size: 18,
                              color: R.accents[i],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            rIconButton(
              'left',
              () => move(index - 1),
              key: const ValueKey('category-previous'),
              label: 'Previous topic',
              border: R.outline,
            ),
            Flexible(
              child: Semantics(
                label: uiKey(
                  context,
                  'rTopicPosition',
                  args: ['${index + 1}', '${travelCategories.length}'],
                ),
                liveRegion: true,
                child: Wrap(
                  spacing: 6,
                  children: [
                    for (var i = 0; i < 8; i++)
                      Container(
                        width: i == index ? 22 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: i == index ? R.blue : R.outline,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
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
        const SizedBox(height: 18),
        RSurface(
          radius: 20,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                  size: 12,
                  color: R.muted,
                ),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    Semantics(
                      key: ValueKey('learn-position-$i'),
                      container: true,
                      label: rStepLabel(context, i),
                      selected: i == step,
                      child: Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: i == step ? R.blue : R.soft,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Ri(
                          R.stepIcons[i],
                          color: i == step ? Colors.white : R.blue,
                        ),
                      ),
                    ),
                    if (i < 3)
                      Expanded(
                        child: Container(
                          height: 3,
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                          color: R.line,
                        ),
                      ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        RButton(
          key: ValueKey('learn-category-${c.id}'),
          height: 60,
          radius: 18,
          onTap: () => widget.onStart(c),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Ri('play', size: 22, color: Colors.white),
              const SizedBox(width: 10),
              Rt(
                step < 0 ? 'Start' : 'Resume',
                size: 18,
                color: Colors.white,
                weight: FontWeight.w800,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class ReferenceWords extends StatefulWidget {
  final LearningStore store;
  final VoiceService voice;
  final VoidCallback onTranslate;
  const ReferenceWords({
    super.key,
    required this.store,
    required this.voice,
    required this.onTranslate,
  });
  @override
  State<ReferenceWords> createState() => _ReferenceWordsState();
}

class _ReferenceWordsState extends State<ReferenceWords> {
  String? expanded = 'restaurant';
  String query = '';
  @override
  Widget build(BuildContext context) {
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
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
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
                    border: expanded == c.id ? const Color(0xffbbcdf3) : R.line,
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
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Rt(
                                          c.id == 'cafe' ? 'Café' : c.name,
                                          size: 16,
                                          weight: FontWeight.w800,
                                        ),
                                        Rt(
                                          '${R.korean[R.index(c)]} · ${wordCountLabel(context, travelCatalog.wordsFor(c.id).length)}',
                                          raw: true,
                                          size: 12,
                                          weight: FontWeight.w600,
                                          color: R.muted,
                                        ),
                                      ],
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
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
            label: 'Listen',
            size: 44,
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
  backgroundColor: Colors.white,
  builder: (context) => SafeArea(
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
          height: 52,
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
                    height: 44,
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
                                        Navigator.pop(context);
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
                                ],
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
    final palette = switch (word.id) {
      'sign:open' => (
        const Color(0xff1b2b40),
        const Color(0xff0d1a2c),
        const Color(0xff8af0ea),
        const Color(0xff39c6c0),
      ),
      'sign:exit' => (
        const Color(0xffd9e2ec),
        const Color(0xff127a4b),
        Colors.white,
        const Color(0xff0e5f3a),
      ),
      'sign:takeaway' => (
        const Color(0xffc9d3e1),
        const Color(0xfff7f4ec),
        const Color(0xff1b2b40),
        const Color(0xff1b2b40),
      ),
      'sign:pharmacy' => (
        const Color(0xffe2f3ee),
        Colors.white,
        const Color(0xff127a4b),
        const Color(0xff127a4b),
      ),
      'sign:parking' => (
        const Color(0xffdce6f2),
        const Color(0xff1e4fa8),
        Colors.white,
        const Color(0xff163c80),
      ),
      _ => (
        const Color(0xffe5e9f0),
        Colors.white,
        const Color(0xff2d3e8c),
        const Color(0xff2d3e8c),
      ),
    };
    final large = height > 150;
    return Semantics(
      image: true,
      label: '${word.ko} · ${rLabel(context, 'Example image')}',
      child: Container(
        height: height,
        width: double.infinity,
        padding: EdgeInsets.all(large ? 24 : 8),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: palette.$1,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: large ? 30 : 8,
              vertical: large ? 18 : 6,
            ),
            decoration: BoxDecoration(
              color: palette.$2,
              borderRadius: BorderRadius.circular(large ? 12 : 6),
              border: Border.all(color: palette.$4, width: large ? 3 : 2),
            ),
            child: Rt(
              word.ko,
              raw: true,
              size: large ? 52 : 22,
              weight: FontWeight.w800,
              color: palette.$3,
              spacing: large ? 6 : 1,
            ),
          ),
        ),
      ),
    );
  }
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
          ReferenceSignArt(word: word),
          const SizedBox(height: 6),
          const Rt(
            'Example image (illustration)',
            size: 11,
            weight: FontWeight.w600,
            color: R.muted,
          ),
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
