import 'dart:async';

import 'package:flutter/material.dart';

import '../data/travel_catalog.dart';
import '../l10n/content_localization.dart';
import '../l10n/localization.dart';
import '../learning_store.dart';
import '../reading/category_learning_store.dart';
import '../reading/reading_position.dart';
import '../voice_service.dart';
import 'reference_category_test.dart';
import 'reference_collection.dart';
import 'reference_integrated_card.dart';
import 'reference_widgets.dart';

class ReferenceLesson extends StatefulWidget {
  final TravelCategory category;
  final LearningStore store;
  final VoiceService voice;
  final ReadingPositionStore reading;
  // Retain route arguments so old bookmarks and sign-detail links keep working.
  final int initialStep;
  final String? initialSignId;
  final double initialOffset;
  final TravelCatalog? catalog;

  /// Opens this card (from the category card grid) instead of the bookmark.
  final String? initialCardId;

  /// True when the category card grid is the screen underneath, so the
  /// last card can lead back to it instead of stopping.
  final bool fromGrid;
  const ReferenceLesson({
    super.key,
    required this.category,
    required this.store,
    required this.voice,
    required this.reading,
    this.initialStep = 0,
    this.initialSignId,
    this.initialOffset = 0,
    this.catalog,
    this.initialCardId,
    this.fromGrid = false,
  });
  @override
  State<ReferenceLesson> createState() => _ReferenceLessonState();
}

class _ReferenceLessonState extends State<ReferenceLesson> {
  late final CategoryLearningStore study = widget.catalog == null
      ? widget.reading.integrated
      : CategoryLearningStore(widget.store.prefs, catalog: widget.catalog);
  TravelCatalog get data => widget.catalog ?? travelCatalog;
  String get id => widget.category.id;
  late final cards = study.cards(id);
  late final PageController pages;
  int item = 0;
  bool busy = false;
  double offset = 0;
  @override
  void initState() {
    super.initState();
    final saved = study.state(id);
    item = cards.indexWhere((c) => c.id == saved.position);
    if (widget.initialSignId != null) {
      item = cards.indexWhere((c) => c.sign?.id == widget.initialSignId);
    }
    if (item < 0 && widget.reading.forCategory(id) != null) {
      final legacy = widget.reading.forCategory(id);
      var words = legacy?.step == 0
          ? data.signsFor(id)
          : legacy?.step == 2
          ? data.sentencesFor(id)
          : data.wordsFor(id);
      if (legacy?.step == 1 && legacy?.sourceSignId != null) {
        final related = data
            .relatedWordsForSign(legacy!.sourceSignId!)
            .where((word) => data.contains(id, word.id))
            .toList();
        final relatedIds = related.map((word) => word.id).toSet();
        words = [
          ...related,
          ...words.where((word) => !relatedIds.contains(word.id)),
        ];
      }
      final oldId = words.isEmpty
          ? null
          : legacy?.signId ??
                words[(legacy?.item ?? 0).clamp(0, words.length - 1)].id;
      item = cards.indexWhere(
        (c) => c.sign?.id == oldId || c.words.any((w) => w.id == oldId),
      );
      if (legacy?.step == 2 && legacy?.conversationSection == 'dialogues') {
        final dialogues = data.dialoguesFor(id);
        final dialogue = dialogues.isEmpty
            ? null
            : dialogues[legacy!.item.clamp(0, dialogues.length - 1)];
        item = cards.indexWhere(
          (c) => c.dialogue != null && c.dialogue!.id == dialogue?.id,
        );
      }
    }
    final picked = cards.indexWhere((c) => c.id == widget.initialCardId);
    if (picked >= 0) item = picked;
    item = item.clamp(0, (cards.length - 1).clamp(0, 99999));
    offset = saved.position == null ? widget.initialOffset : saved.offset;
    if (picked >= 0 && saved.position != widget.initialCardId) offset = 0;
    pages = PageController(initialPage: item, keepPage: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && cards.isNotEmpty) remember();
    });
  }

  void remember() => unawaited(study.remember(id, cards[item].id, offset));
  Future<void> move(int next) async {
    if (busy || next < 0 || next >= cards.length || !pages.hasClients) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      pages.jumpToPage(next);
    } else {
      await pages.animateToPage(
        next,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    }
  }

  /// Taps that arrive while this page is still sliding in belong to the
  /// previous screen (for example a repeated "Learn" tap on a sign detail).
  bool get entering {
    final status = ModalRoute.of(context)?.animation?.status;
    return status != null && status != AnimationStatus.completed;
  }

  Future<void> complete() async {
    if (busy || cards.isEmpty || entering) return;
    final card = cards[item];
    if (study.completed(id).contains(card.id)) {
      final next = study.nextUnfinished(id, item);
      if (next != null) await move(next);
      return;
    }
    setState(() => busy = true);
    final ok = await study.complete(id, card.id);
    if (!mounted) return;
    setState(() => busy = false);
    if (!ok) return;
    final next =
        item + 1 < cards.length &&
            !study.completed(id).contains(cards[item + 1].id)
        ? item + 1
        : study.nextUnfinished(id, item);
    if (next != null) await move(next);
  }

  /// Checks off one part of the current card. Like [complete], taps that
  /// land while the page slides in are ignored.
  Future<void> part(String name) async {
    if (busy || cards.isEmpty || entering) return;
    setState(() => busy = true);
    await study.completePart(id, cards[item].id, name);
    if (mounted) setState(() => busy = false);
  }

  Future<void> test() async {
    if (busy || !study.ready(id) || entering) return;
    setState(() => busy = true);
    await openCategoryTest(
      context,
      category: widget.category,
      study: study,
      reading: widget.reading,
      voice: widget.voice,
    );
    if (mounted) setState(() => busy = false);
  }

  @override
  void dispose() {
    pages.dispose();
    if (widget.catalog != null) study.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: study,
    builder: (context, _) {
      final done = study.completed(id);
      final percent = (study.progress(id) * 100).round();
      final completeLabel = done.contains(cards.isEmpty ? '' : cards[item].id);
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
                ListenableBuilder(
                  listenable: widget.voice,
                  builder: (context, _) => widget.voice.hasError
                      ? Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Semantics(
                            liveRegion: true,
                            child: Rt(
                              widget.voice.status,
                              size: 12,
                              color: R.red,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                if (study.saveFailed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Semantics(
                      liveRegion: true,
                      child: Rt(
                        uiKey(context, 'uSaveFailed'),
                        raw: true,
                        size: 13,
                        color: R.red,
                      ),
                    ),
                  ),
                if (study.ready(id))
                  RButton(
                    key: const ValueKey('category-test-start'),
                    onTap: busy || !study.testAvailable(id) ? null : test,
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
                  RButton(
                    key: const ValueKey('integrated-complete'),
                    onTap: busy || cards.isEmpty ? null : complete,
                    color: completeLabel ? R.tealSoft : R.teal,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (completeLabel) ...[
                          const Ri('check', color: R.teal),
                          const SizedBox(width: 6),
                        ],
                        Flexible(
                          child: Rt(
                            uiKey(
                              context,
                              completeLabel
                                  ? 'uCompletedNext'
                                  : 'uCompleteCard',
                            ),
                            raw: true,
                            color: completeLabel ? R.teal : Colors.white,
                            align: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (study.ready(id) && !study.testAvailable(id))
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
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Rt(
                      '${categoryName(context, widget.category)} · ${uiKey(context, 'uProgress', args: ['$percent'])}',
                      key: const ValueKey('integrated-progress'),
                      raw: true,
                      size: 14,
                    ),
                    const SizedBox(height: 4),
                    Rt(
                      uiKey(
                        context,
                        'uCompletedCount',
                        args: ['${done.length}', '${cards.length}'],
                      ),
                      raw: true,
                      size: 12,
                      color: R.muted,
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: study.progress(id),
                      minHeight: 4,
                    ),
                    // On the last card, say how many cards are still open
                    // instead of leaving "Next" with nowhere to go.
                    if (!study.ready(id) &&
                        cards.isNotEmpty &&
                        item == cards.length - 1 &&
                        completeLabel)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Rt(
                          uiKey(
                            context,
                            'uCardsLeft',
                            args: ['${cards.length - done.length}'],
                          ),
                          key: const ValueKey('lesson-cards-left'),
                          raw: true,
                          size: 12,
                          color: R.teal,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: TweenAnimationBuilder<double>(
                  key: const ValueKey('integrated-entry'),
                  tween: Tween(begin: 0, end: 1),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 280),
                  builder: (context, value, child) => Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, (1 - value) * 12),
                      child: child,
                    ),
                  ),
                  child: cards.isEmpty
                      ? Center(child: Rt(uiKey(context, 'cNoCards'), raw: true))
                      : PageView.builder(
                          key: const ValueKey('integrated-cards'),
                          controller: pages,
                          itemCount: cards.length,
                          physics: busy
                              ? const NeverScrollableScrollPhysics()
                              : null,
                          onPageChanged: (next) {
                            widget.voice.stop();
                            setState(() {
                              item = next;
                              offset = 0;
                            });
                            remember();
                          },
                          itemBuilder: (context, i) => _IntegratedScrollCard(
                            key: ValueKey(cards[i].key),
                            offset: i == item ? offset : 0,
                            onScroll: (value) {
                              if (i == item) {
                                offset = value;
                                remember();
                              }
                            },
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                              child: Column(
                                children: [
                                  if (done.contains(cards[i].id))
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: Row(
                                        children: [
                                          const Ri(
                                            'check',
                                            color: R.teal,
                                            size: 18,
                                          ),
                                          const SizedBox(width: 6),
                                          Flexible(
                                            child: Rt(
                                              uiKey(context, 'uCardCompleted'),
                                              raw: true,
                                              color: R.teal,
                                              size: 12,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  IntegratedCardContent(
                                    card: cards[i],
                                    catalog: data,
                                    store: widget.store,
                                    voice: widget.voice,
                                    done: study.partsDone(id, cards[i]),
                                    onPart: i == item && !busy ? part : null,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Row(
                  children: [
                    rIconButton(
                      'left',
                      busy || item == 0 ? null : () => move(item - 1),
                      key: const ValueKey('lesson-previous-card'),
                      label: uiKey(context, 'uPreviousCard'),
                      border: R.outline,
                    ),
                    Expanded(
                      child: Rt(
                        '${cards.isEmpty ? 0 : item + 1} / ${cards.length}',
                        key: const ValueKey('lesson-card-position'),
                        raw: true,
                        size: 12,
                        align: TextAlign.center,
                      ),
                    ),
                    rIconButton(
                      'right',
                      busy
                          ? null
                          : item + 1 < cards.length
                          ? () => move(item + 1)
                          // The last card returns to the card grid.
                          : widget.fromGrid
                          ? () => Navigator.maybePop(context)
                          : null,
                      key: const ValueKey('lesson-next-card'),
                      label: uiKey(
                        context,
                        item + 1 >= cards.length && widget.fromGrid
                            ? 'uBackToCards'
                            : 'uNextCard',
                      ),
                      border: R.outline,
                    ),
                    const SizedBox(width: 6),
                    rIconButton(
                      'collection',
                      () async {
                        await widget.voice.stop();
                        if (!context.mounted) return;
                        await Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => ReferenceCollection(
                              collection: widget.reading.collection,
                              integrated: study,
                              voice: widget.voice,
                            ),
                          ),
                        );
                        widget.voice.stop();
                      },
                      key: const ValueKey('lesson-collection'),
                      label: uiKey(context, 'cCollection'),
                      color: R.tealSoft,
                      foreground: R.teal,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _IntegratedScrollCard extends StatefulWidget {
  final double offset;
  final Widget child;
  final ValueChanged<double> onScroll;
  const _IntegratedScrollCard({
    super.key,
    required this.offset,
    required this.child,
    required this.onScroll,
  });
  @override
  State<_IntegratedScrollCard> createState() => _IntegratedScrollCardState();
}

class _IntegratedScrollCardState extends State<_IntegratedScrollCard> {
  late final scroll = ScrollController(initialScrollOffset: widget.offset);
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollEndNotification>(
        onNotification: (n) {
          if (n.metrics.axis == Axis.vertical) {
            widget.onScroll(n.metrics.pixels.clamp(0, double.infinity));
          }
          return false;
        },
        child: SingleChildScrollView(controller: scroll, child: widget.child),
      );
}

/// Starts (or resumes) the category test and opens it. Shared by the card
/// grid and the card detail so both keep the same saved test session.
Future<bool> openCategoryTest(
  BuildContext context, {
  required TravelCategory category,
  required CategoryLearningStore study,
  required ReadingPositionStore reading,
  required VoiceService voice,
}) async {
  final ok = await study.startTest(category.id);
  if (!ok || !context.mounted) return ok;
  await voice.stop();
  if (!context.mounted) return ok;
  await Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => ReferenceCategoryTest(
        category: category,
        study: study,
        reading: reading,
        voice: voice,
      ),
    ),
  );
  voice.stop();
  return ok;
}
