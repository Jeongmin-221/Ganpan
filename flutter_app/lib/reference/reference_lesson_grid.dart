import 'dart:async';

import 'package:flutter/material.dart';

import '../data/travel_catalog.dart';
import '../l10n/content_localization.dart';
import '../l10n/localization.dart';
import '../learning_store.dart';
import '../reading/category_learning_store.dart';
import '../reading/integrated_cards.dart';
import '../reading/reading_position.dart';
import '../voice_service.dart';
import '../widgets/route_entry_boundary.dart';
import 'reference_integrated_card.dart';
import 'reference_lesson.dart';
import 'reference_widgets.dart';

/// A category's integrated cards as a compact three-column grid. Choosing a
/// card opens the existing card detail; Back from the detail returns here.
class ReferenceLessonGrid extends StatefulWidget {
  final TravelCategory category;
  final LearningStore store;
  final VoiceService voice;
  final ReadingPositionStore reading;
  final TravelCatalog? catalog;

  /// Opened right after this grid, e.g. to resume a bookmark or a sign card.
  final ReferenceLesson Function()? resume;
  const ReferenceLessonGrid({
    super.key,
    required this.category,
    required this.store,
    required this.voice,
    required this.reading,
    this.catalog,
    this.resume,
  });
  @override
  State<ReferenceLessonGrid> createState() => _ReferenceLessonGridState();
}

class _ReferenceLessonGridState extends State<ReferenceLessonGrid> {
  late final CategoryLearningStore study = widget.catalog == null
      ? widget.reading.integrated
      : CategoryLearningStore(widget.store.prefs, catalog: widget.catalog);
  TravelCatalog get data => widget.catalog ?? travelCatalog;
  String get id => widget.category.id;
  late final cards = study.cards(id);
  bool opening = false;
  final scroll = ScrollController();

  /// The card last studied in this category, shown with an outline.
  int get bookmark => cards.indexWhere((c) => c.id == study.state(id).position);
  double rowExtent = 0;

  @override
  void initState() {
    super.initState();
    // Bring the bookmarked card into view so "Resume" lands next to it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final row = bookmark ~/ 3;
      if (!mounted || row < 2 || !scroll.hasClients) return;
      final position = scroll.position;
      scroll.jumpTo(
        ((row - 1) * rowExtent).clamp(0.0, position.maxScrollExtent),
      );
    });
    final resume = widget.resume;
    if (resume != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(push(resume()));
      });
    }
  }

  @override
  void dispose() {
    scroll.dispose();
    if (widget.catalog != null) study.dispose();
    super.dispose();
  }

  /// Taps that arrive while this grid is still sliding in belong to the
  /// previous screen (the same guard the card detail uses for F3).
  bool get entering {
    final status = ModalRoute.of(context)?.animation?.status;
    return status != null && status != AnimationStatus.completed;
  }

  Future<void> push(Widget page) async {
    if (opening) return;
    opening = true;
    final route = ModalRoute.of(context);
    try {
      await widget.voice.stop();
      if (!mounted || route?.isCurrent == false) return;
      await Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => page),
      );
    } finally {
      opening = false;
    }
    widget.voice.stop();
  }

  void open(IntegratedCard card) {
    if (entering) return;
    unawaited(
      push(
        ReferenceLesson(
          category: widget.category,
          store: widget.store,
          voice: widget.voice,
          reading: widget.reading,
          catalog: widget.catalog,
          initialCardId: card.id,
          entryPoint: NavigationInputScope.capture(context),
          study: study,
        ),
      ),
    );
  }

  Future<void> test() async {
    if (opening || entering || !study.ready(id)) return;
    opening = true;
    try {
      await openCategoryTest(
        context,
        category: widget.category,
        study: study,
        reading: widget.reading,
        voice: widget.voice,
      );
    } finally {
      opening = false;
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: study,
    builder: (context, _) {
      final done = study.completed(id);
      final percent = (study.progress(id) * 100).round();
      final ready = study.ready(id);
      return PopScope(
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) widget.voice.stop();
        },
        child: RPage(
          title: categoryName(context, widget.category),
          footer: rFooter(
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (study.saveFailed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Rt(
                      uiKey(context, 'uSaveFailed'),
                      raw: true,
                      size: 13,
                      color: R.red,
                    ),
                  ),
                if (ready)
                  RButton(
                    key: const ValueKey('grid-category-test'),
                    onTap: study.testAvailable(id) ? test : null,
                    child: Rt(
                      uiKey(
                        context,
                        study.session(id)?.passed == true
                            ? 'uPracticeTest'
                            : 'uCategoryTest',
                      ),
                      raw: true,
                      color: Colors.white,
                      align: TextAlign.center,
                    ),
                  )
                else
                  Rt(
                    cards.isEmpty
                        ? uiKey(context, 'cNoCards')
                        : uiKey(
                            context,
                            'uCardsLeft',
                            args: ['${cards.length - done.length}'],
                          ),
                    key: const ValueKey('grid-cards-left'),
                    raw: true,
                    size: 13,
                    color: R.teal,
                    align: TextAlign.center,
                  ),
                if (ready && !study.testAvailable(id))
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Rt(
                      uiKey(context, 'uTestUnavailable'),
                      raw: true,
                      size: 12,
                    ),
                  ),
              ],
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: RSurface(
                  color: const Color(0xe6ffffff),
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Wraps under large text instead of squeezing.
                      Wrap(
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 12,
                        children: [
                          Rt(
                            uiKey(context, 'uProgress', args: ['$percent']),
                            key: const ValueKey('grid-progress'),
                            raw: true,
                            size: 14,
                          ),
                          Rt(
                            uiKey(
                              context,
                              'uCompletedCount',
                              args: ['${done.length}', '${cards.length}'],
                            ),
                            key: const ValueKey('grid-completed-count'),
                            raw: true,
                            size: 12,
                            color: R.muted,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: study.progress(id),
                          minHeight: 5,
                          color: R.teal,
                          backgroundColor: R.tealSoft,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: cards.isEmpty
                    ? Center(child: Rt(uiKey(context, 'cNoCards'), raw: true))
                    : LayoutBuilder(
                        builder: (context, bounds) {
                          const gap = 10.0, pad = 16.0;
                          final width =
                              ((bounds.maxWidth - pad * 2 - gap * 2) / 3).clamp(
                                0.0,
                                double.infinity,
                              );
                          final scale = MediaQuery.textScalerOf(context)
                              .scale(1)
                              .clamp(1.0, 2.0);
                          // Image 4:3 + two title lines + one subtitle line +
                          // the progress row; titles never stretch a card.
                          final extent =
                              width * .75 +
                              (13 * 1.3 * 2 + 11 * 1.3 + 14) * scale +
                              8 +
                              24;
                          rowExtent = extent + gap;
                          return GridView.builder(
                            key: const ValueKey('lesson-card-grid'),
                            controller: scroll,
                            padding: const EdgeInsets.fromLTRB(pad, 0, pad, 16),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 3,
                                  crossAxisSpacing: gap,
                                  mainAxisSpacing: gap,
                                  mainAxisExtent: extent,
                                ),
                            itemCount: cards.length,
                            itemBuilder: (context, i) => _GridCard(
                              key: ValueKey('grid-card-$i'),
                              card: cards[i],
                              category: widget.category,
                              catalog: data,
                              learned: study.partsDone(id, cards[i]).length,
                              total: cardParts(cards[i]).length,
                              completed: done.contains(cards[i].id),
                              resume: i == bookmark,
                              onTap: () => open(cards[i]),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _GridCard extends StatelessWidget {
  final IntegratedCard card;
  final TravelCategory category;
  final TravelCatalog catalog;
  final int learned, total;
  final bool completed, resume;
  final VoidCallback onTap;
  const _GridCard({
    super.key,
    required this.card,
    required this.category,
    required this.catalog,
    required this.learned,
    required this.total,
    required this.completed,
    this.resume = false,
    required this.onTap,
  });

  String subtitle(BuildContext context) {
    final title = integratedTitle(context, card);
    final text = card.sign != null
        ? wordMeaning(context, card.sign!)
        : card.dialogue != null
        ? uiKey(context, 'sPhaseConversation')
        : wordMeaning(context, card.words.first);
    return text.trim() == title.trim() ? '' : text;
  }

  @override
  Widget build(BuildContext context) {
    final i = R.index(category).clamp(0, R.tints.length - 1);
    final title = integratedTitle(context, card);
    final image = cardImage(catalog, card);
    final photo = cardPhoto(card);
    return Semantics(
      button: true,
      label: uiKey(context, 'uCardParts', args: [title, '$learned', '$total']),
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: const Color(0xf2ffffff),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: resume
                ? R.teal
                : completed
                ? R.teal.withValues(alpha: .45)
                : R.line,
            width: resume ? 1.6 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AspectRatio(
                aspectRatio: 4 / 3,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (photo != null || image != null)
                      ColoredBox(
                        color: R.tints[i].withValues(alpha: .5),
                        // A real photo (pre-cropped to 4:3), else the whole
                        // sign art or its focus region, never cut off.
                        child: CardPicture(
                          card: card,
                          catalog: catalog,
                          height: double.infinity,
                          compact: true,
                        ),
                      )
                    else
                      ColoredBox(
                        color: R.tints[i],
                        child: Center(
                          child: Ri(
                            card.dialogue != null ? 'dialogue' : 'sentence',
                            size: 30,
                            color: R.accents[i],
                          ),
                        ),
                      ),
                    // Generated scenes keep the existing AI example badge.
                    if (photo?.aiGenerated == true ||
                        (photo == null &&
                            (image?.image?.endsWith('.jpg') ?? false)))
                      Positioned(
                        left: 5,
                        bottom: 5,
                        child: DecoratedBox(
                          key: const ValueKey('grid-card-ai'),
                          decoration: BoxDecoration(
                            color: const Color(0xbb17324d),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 1,
                            ),
                            child: Rt(
                              uiKey(context, 'uAiExample'),
                              raw: true,
                              size: 8,
                              height: 1.3,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    if ((photo != null || image != null) &&
                        card.dialogue != null)
                      Positioned(
                        right: 5,
                        bottom: 5,
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Ri('dialogue', size: 14, color: R.teal),
                        ),
                      ),
                    if (completed)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: Container(
                          key: const ValueKey('grid-card-done'),
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                            color: R.teal,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: const Ri(
                            'check',
                            size: 15,
                            color: Colors.white,
                            stroke: 2.4,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Rt(
                        title,
                        raw: true,
                        size: 13,
                        height: 1.3,
                        weight: FontWeight.w800,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Rt(
                        subtitle(context),
                        raw: true,
                        size: 11,
                        height: 1.3,
                        weight: FontWeight.w500,
                        color: R.muted,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: total == 0 ? 0 : learned / total,
                                minHeight: 4,
                                color: R.teal,
                                backgroundColor: R.tealSoft,
                              ),
                            ),
                          ),
                          const SizedBox(width: 5),
                          Rt(
                            '$learned/$total',
                            key: const ValueKey('grid-card-parts'),
                            raw: true,
                            size: 10,
                            height: 1.3,
                            color: completed ? R.teal : R.muted,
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
    );
  }
}
