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
import 'reference_category_test.dart';
import 'reference_integrated_card.dart';
import 'reference_widgets.dart';

/// One card's mini lesson: sign → related words → sentences (or a
/// dialogue), one step at a time inside the same card. Other cards are
/// chosen from the category card grid, not from here.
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

  /// The card to study (from the card grid). Without it the sign, bookmark
  /// or older reading position chooses the card, as before.
  final String? initialCardId;

  /// The learning store of the screen underneath (the card grid), so a
  /// custom [catalog] still shares one store between grid and lesson.
  final CategoryLearningStore? study;
  final Offset? entryPoint;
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
    this.study,
    this.entryPoint,
  });
  @override
  State<ReferenceLesson> createState() => _ReferenceLessonState();
}

class _ReferenceLessonState extends State<ReferenceLesson> {
  late final bool ownStudy = widget.study == null && widget.catalog != null;
  late final CategoryLearningStore study =
      widget.study ??
      (ownStudy
          ? CategoryLearningStore(widget.store.prefs, catalog: widget.catalog)
          : widget.reading.integrated);
  TravelCatalog get data => widget.catalog ?? travelCatalog;
  String get id => widget.category.id;
  late final cards = study.cards(id);
  late final IntegratedCard? card;
  late final CardLesson lesson;
  late final List<String> steps;
  int step = 0;
  bool busy = false, finished = false;

  /// The card's check question was answered correctly in this visit.
  bool quizPassed = false;

  @override
  void initState() {
    super.initState();
    final index = initialCard();
    card = index < 0 ? null : cards[index];
    lesson = card == null ? const CardLesson() : cardLesson(card!);
    steps = lesson.parts;
    // Resume at the first step that is not saved yet.
    if (card != null) {
      final done = study.partsDone(id, card!);
      step = steps.indexWhere((p) => !done.contains(p));
      if (step < 0) step = 0;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(study.remember(id, card!.id, 0));
      });
    }
  }

  int initialCard() {
    final saved = study.state(id);
    var item = cards.indexWhere((c) => c.id == widget.initialCardId);
    if (item >= 0) return item;
    if (widget.initialSignId != null) {
      item = cards.indexWhere((c) => c.sign?.id == widget.initialSignId);
    }
    if (item < 0) item = cards.indexWhere((c) => c.id == saved.position);
    if (item < 0 && widget.reading.forCategory(id) != null) {
      item = legacyCard(widget.reading.forCategory(id)!);
    }
    return cards.isEmpty ? -1 : item.clamp(0, cards.length - 1);
  }

  /// Maps a reading position saved by the older step-based lessons.
  int legacyCard(ReadingPosition legacy) {
    var words = legacy.step == 0
        ? data.signsFor(id)
        : legacy.step == 2
        ? data.sentencesFor(id)
        : data.wordsFor(id);
    if (legacy.step == 1 && legacy.sourceSignId != null) {
      final related = data
          .relatedWordsForSign(legacy.sourceSignId!)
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
        : legacy.signId ?? words[legacy.item.clamp(0, words.length - 1)].id;
    var item = cards.indexWhere(
      (c) => c.sign?.id == oldId || c.words.any((w) => w.id == oldId),
    );
    if (legacy.step == 2 && legacy.conversationSection == 'dialogues') {
      final dialogues = data.dialoguesFor(id);
      final dialogue = dialogues.isEmpty
          ? null
          : dialogues[legacy.item.clamp(0, dialogues.length - 1)];
      item = cards.indexWhere(
        (c) => c.dialogue != null && c.dialogue!.id == dialogue?.id,
      );
    }
    return item;
  }

  /// Taps that arrive while this page is still sliding in belong to the
  /// previous screen (for example a repeated tap on a grid card).
  bool get entering {
    final status = ModalRoute.of(context)?.animation?.status;
    return status != null && status != AnimationStatus.completed;
  }

  /// Saves the current step (once) and moves on; the last step completes
  /// the card in the same write and shows the completion view.
  Future<void> next() async {
    final current = card;
    if (busy || entering || current == null || steps.isEmpty) return;
    final part = steps[step];
    // The check question is saved (and completes the card) only after a
    // correct answer. Finished cards stay finished when reviewed.
    if (part == 'quiz' &&
        !quizPassed &&
        !study.completed(id).contains(current.id)) {
      return;
    }
    // Reviewing a finished card simply returns to the grid at the end.
    if (step + 1 >= steps.length && study.completed(id).contains(current.id)) {
      await Navigator.maybePop(context);
      return;
    }
    if (!study.partsDone(id, current).contains(part)) {
      setState(() => busy = true);
      final ok = await study.completePart(id, current.id, part);
      if (!mounted) return;
      setState(() => busy = false);
      if (!ok) return;
    }
    unawaited(widget.voice.stop());
    setState(() {
      if (step + 1 < steps.length) {
        step++;
      } else {
        finished = true;
      }
    });
  }

  void previous() {
    if (busy || step == 0) return;
    unawaited(widget.voice.stop());
    setState(() => step--);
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
    if (ownStudy) study.dispose();
    super.dispose();
  }

  Widget indicator(BuildContext context) {
    final done = study.partsDone(id, card!);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              for (var i = 0; i < steps.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    height: 6,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      color: finished || done.contains(steps[i])
                          ? R.teal
                          : i == step
                          ? R.teal.withValues(alpha: .45)
                          : R.tealSoft,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          Rt(
            finished
                ? uiKey(context, 'uCardCompleted')
                : '${uiKey(context, 'uStepOf', args: ['${step + 1}', '${steps.length}'])} · ${stepLabel(context, card!, steps[step])}',
            key: const ValueKey('lesson-step-label'),
            raw: true,
            size: 13,
            color: R.teal,
          ),
        ],
      ),
    );
  }

  Widget completion(BuildContext context) {
    final done = study.completed(id).length;
    return Center(
      key: const ValueKey('lesson-complete'),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: RSurface(
          radius: 24,
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: .6, end: 1),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 450),
                curve: Curves.elasticOut,
                builder: (context, value, child) =>
                    Transform.scale(scale: value, child: child),
                child: Container(
                  width: 84,
                  height: 84,
                  decoration: const BoxDecoration(
                    color: R.teal,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Ri(
                    'check',
                    size: 44,
                    color: Colors.white,
                    stroke: 2.6,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Rt(
                uiKey(context, 'uCardDoneTitle'),
                raw: true,
                size: 24,
                weight: FontWeight.w800,
                align: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Rt(
                integratedTitle(context, card!),
                raw: true,
                size: 17,
                color: R.muted,
                align: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Rt(
                uiKey(
                  context,
                  'uCompletedCount',
                  args: ['$done', '${cards.length}'],
                ),
                raw: true,
                size: 13,
                color: R.muted,
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 200,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: study.progress(id),
                    minHeight: 6,
                    color: R.teal,
                    backgroundColor: R.tealSoft,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget footer(BuildContext context) {
    final last = step + 1 >= steps.length;
    final reviewing = card != null && study.completed(id).contains(card!.id);
    final waiting =
        !finished &&
        steps.isNotEmpty &&
        steps[step] == 'quiz' &&
        !quizPassed &&
        !reviewing;
    return rFooter(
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
          if (finished) ...[
            if (study.ready(id) && study.testAvailable(id))
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: RButton(
                  key: const ValueKey('category-test-start'),
                  onTap: busy ? null : test,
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
                ),
              ),
            RButton(
              key: const ValueKey('lesson-finish'),
              color: study.ready(id) ? Colors.white : R.teal,
              border: study.ready(id) ? R.outline : null,
              onTap: () => Navigator.maybePop(context),
              child: Rt(
                uiKey(context, 'uBackToCards'),
                raw: true,
                color: study.ready(id) ? R.teal : Colors.white,
                align: TextAlign.center,
              ),
            ),
          ] else
            Row(
              children: [
                if (step > 0) ...[
                  Expanded(
                    flex: 2,
                    child: RButton(
                      key: const ValueKey('lesson-step-back'),
                      color: Colors.white,
                      border: R.outline,
                      onTap: busy ? null : previous,
                      child: Rt(
                        uiKey(context, 'uPrevStep'),
                        raw: true,
                        color: R.ink,
                        align: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  flex: 3,
                  child: RButton(
                    key: const ValueKey('lesson-step-next'),
                    // Dimmed while the check question is unanswered.
                    color: waiting ? R.blue.withValues(alpha: .35) : R.blue,
                    onTap: busy || card == null || waiting ? null : next,
                    child: Rt(
                      uiKey(
                        context,
                        !last
                            ? 'uNextStep'
                            : reviewing
                            ? 'uBackToCards'
                            : 'uFinishCard',
                      ),
                      raw: true,
                      color: Colors.white,
                      align: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: study,
    builder: (context, _) => PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) widget.voice.stop();
      },
      child: RouteEntryBoundary(
        entryPoint: widget.entryPoint,
        child: RPage(
          title: card == null
              ? categoryName(context, widget.category)
              : integratedTitle(context, card!),
          footer: footer(context),
          child: card == null
              ? Center(child: Rt(uiKey(context, 'cNoCards'), raw: true))
              : Column(
                  key: ValueKey('lesson-card-${card!.id}'),
                  children: [
                    indicator(context),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: MediaQuery.disableAnimationsOf(context)
                            ? Duration.zero
                            : const Duration(milliseconds: 220),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        // Short steps start at the top, under the step bar.
                        layoutBuilder: (current, previous) => Stack(
                          alignment: Alignment.topCenter,
                          children: [...previous, ?current],
                        ),
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween(
                              begin: const Offset(.06, 0),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
                        child: finished
                            ? completion(context)
                            : SingleChildScrollView(
                                key: ValueKey('lesson-step-${steps[step]}'),
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  16,
                                ),
                                child: RSurface(
                                  radius: 24,
                                  padding: const EdgeInsets.all(16),
                                  child: CardLessonStep(
                                    card: card!,
                                    lesson: lesson,
                                    part: steps[step],
                                    catalog: data,
                                    store: widget.store,
                                    voice: widget.voice,
                                    quizPassed: quizPassed,
                                    onQuizPassed: () =>
                                        setState(() => quizPassed = true),
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    ),
  );
}

/// Starts (or resumes) the category test and opens it. Shared by the card
/// grid and the card lesson so both keep the same saved test session.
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
