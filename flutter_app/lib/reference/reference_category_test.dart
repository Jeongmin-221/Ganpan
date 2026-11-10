import 'package:flutter/material.dart';

import '../data/travel_catalog.dart';
import '../l10n/content_localization.dart';
import '../l10n/localization.dart';
import '../reading/category_learning_store.dart';
import '../reading/integrated_cards.dart';
import '../reading/lesson_collection.dart';
import '../reading/reading_position.dart';
import '../voice_service.dart';
import 'reference_collection.dart';
import 'reference_widgets.dart';

class ReferenceCategoryTest extends StatefulWidget {
  final TravelCategory category;
  final CategoryLearningStore study;
  final ReadingPositionStore reading;
  final VoiceService voice;
  const ReferenceCategoryTest({
    super.key,
    required this.category,
    required this.study,
    required this.reading,
    required this.voice,
  });
  @override
  State<ReferenceCategoryTest> createState() => _ReferenceCategoryTestState();
}

class _ReferenceCategoryTestState extends State<ReferenceCategoryTest>
    with SingleTickerProviderStateMixin {
  bool busy = false;
  final feedbackKey = GlobalKey();
  late final acquisition = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  String get id => widget.category.id;

  /// The learned card's photo, only when the answer can be read in it.
  /// Without one the question shows the Korean text alone.
  Widget? questionPhoto(IntegratedQuestion q) {
    final card = widget.study
        .cards(id)
        .where((c) => c.id == q.cardId)
        .firstOrNull;
    final photo = card == null ? null : testPhoto(card);
    if (photo == null) return null;
    return SizedBox(
      key: ValueKey('test-photo-${photo.asset}'),
      height: 170,
      width: double.infinity,
      child: Image.asset(
        photo.asset,
        fit: BoxFit.cover,
        excludeFromSemantics: true,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
  }

  String label(IntegratedQuestion q, LessonCard c) =>
      q.kind == IntegratedQuestionKind.expressionForSituation
      ? c.word!.example
      : lessonCardMeaning(context, c);
  Future<void> run(Future<bool> Function() action) async {
    if (busy) return;
    setState(() => busy = true);
    await action();
    if (mounted) setState(() => busy = false);
  }

  Future<void> collect() async {
    if (busy) return;
    final newAward =
        widget.study.earned(id).length < widget.study.cards(id).length;
    setState(() => busy = true);
    final ok = await widget.study.collect(id);
    if (!mounted) return;
    if (ok && newAward && !MediaQuery.disableAnimationsOf(context)) {
      try {
        await acquisition.forward(from: 0).orCancel;
      } on TickerCanceled {
        return;
      }
      if (!mounted) return;
      acquisition.reset();
    }
    setState(() => busy = false);
  }

  @override
  void dispose() {
    acquisition.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: (didPop, _) {
      if (didPop) widget.voice.stop();
    },
    child: RPage(
      title: uiKey(context, 'uCategoryTest'),
      child: ListenableBuilder(
        listenable: widget.study,
        builder: (context, _) {
          final test = widget.study.session(id);
          if (test == null) {
            return Center(
              child: Rt(uiKey(context, 'uTestUnavailable'), raw: true),
            );
          }
          final questions = widget.study.questions(id);
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Rt(
                            categoryName(context, widget.category),
                            raw: true,
                            size: 14,
                          ),
                        ),
                        rIconButton(
                          'collection',
                          busy
                              ? null
                              : () async {
                                  await widget.voice.stop();
                                  if (!context.mounted) return;
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (_) => ReferenceCollection(
                                        collection: widget.reading.collection,
                                        integrated: widget.study,
                                        voice: widget.voice,
                                      ),
                                    ),
                                  );
                                  widget.voice.stop();
                                },
                          key: const ValueKey('category-test-archive'),
                          label: uiKey(context, 'cCollection'),
                          color: R.tealSoft,
                          foreground: R.teal,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: test.queue.isEmpty
                          ? 0
                          : test.cursor / test.queue.length,
                      minHeight: 4,
                    ),
                    const SizedBox(height: 6),
                    Rt(
                      uiKey(
                        context,
                        'uTestPosition',
                        args: [
                          '${test.finished ? test.queue.length : test.cursor + 1}',
                          '${test.queue.length}',
                        ],
                      ),
                      key: const ValueKey('category-test-position'),
                      raw: true,
                      size: 12,
                      color: R.muted,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  key: ValueKey(
                    'category-test-scroll-${test.cursor}-${test.queue.length}',
                  ),
                  padding: const EdgeInsets.all(16),
                  child: test.finished
                      ? AnimatedBuilder(
                          animation: acquisition,
                          builder: (context, _) {
                            final t = Curves.easeInCubic.transform(
                              acquisition.value,
                            );
                            return Transform.translate(
                              offset: Offset(90 * t, -120 * t),
                              child: Transform.scale(
                                key: const ValueKey(
                                  'category-collection-flight',
                                ),
                                scale: 1 - .75 * t,
                                child: Opacity(
                                  opacity: 1 - t,
                                  child: RSurface(
                                    padding: const EdgeInsets.all(22),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        const Ri(
                                          'collection',
                                          size: 38,
                                          color: R.teal,
                                        ),
                                        const SizedBox(height: 14),
                                        Rt(
                                          uiKey(
                                            context,
                                            test.passed
                                                ? 'uCategoryCollected'
                                                : 'uTestSummary',
                                          ),
                                          raw: true,
                                          size: 22,
                                          align: TextAlign.center,
                                        ),
                                        const SizedBox(height: 10),
                                        Rt(
                                          uiKey(
                                            context,
                                            'uConfirmed',
                                            args: [
                                              '${test.correct.length}',
                                              '${questions.length}',
                                            ],
                                          ),
                                          raw: true,
                                          align: TextAlign.center,
                                        ),
                                        const SizedBox(height: 14),
                                        if (!test.passed &&
                                            test.correct.length <
                                                questions.length)
                                          RButton(
                                            key: const ValueKey(
                                              'category-test-retry',
                                            ),
                                            onTap: busy
                                                ? null
                                                : () => run(
                                                    () =>
                                                        widget.study.retry(id),
                                                  ),
                                            child: Rt(
                                              uiKey(context, 'uRetryWrong'),
                                              raw: true,
                                              color: Colors.white,
                                            ),
                                          ),
                                        if (!test.passed &&
                                            test.correct.length ==
                                                questions.length)
                                          RButton(
                                            key: const ValueKey(
                                              'category-test-collect',
                                            ),
                                            onTap: busy ? null : collect,
                                            child: Rt(
                                              uiKey(context, 'uCollectCards'),
                                              raw: true,
                                              color: Colors.white,
                                            ),
                                          ),
                                        if (test.passed) ...[
                                          RButton(
                                            key: const ValueKey(
                                              'category-test-collection',
                                            ),
                                            onTap: busy
                                                ? null
                                                : () async {
                                                    await widget.voice.stop();
                                                    if (!context.mounted) {
                                                      return;
                                                    }
                                                    await Navigator.push(
                                                      context,
                                                      MaterialPageRoute<void>(
                                                        builder: (_) =>
                                                            ReferenceCollection(
                                                              collection: widget
                                                                  .reading
                                                                  .collection,
                                                              integrated:
                                                                  widget.study,
                                                              voice:
                                                                  widget.voice,
                                                            ),
                                                      ),
                                                    );
                                                    widget.voice.stop();
                                                  },
                                            child: Rt(
                                              uiKey(context, 'cCollection'),
                                              raw: true,
                                              color: Colors.white,
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: busy
                                                ? null
                                                : () => Navigator.popUntil(
                                                    context,
                                                    (route) => route.isFirst,
                                                  ),
                                            child: Rt(
                                              uiKey(context, 'uBackCategories'),
                                              raw: true,
                                              size: 14,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        )
                      : question(
                          questions.firstWhere(
                            (q) => q.id == test.queue[test.cursor],
                          ),
                          test,
                        ),
                ),
              ),
              ListenableBuilder(
                listenable: widget.voice,
                builder: (context, _) => widget.voice.hasError
                    ? Padding(
                        padding: const EdgeInsets.all(8),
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
              if (widget.study.saveFailed)
                Padding(
                  padding: const EdgeInsets.all(12),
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
              if (busy) const LinearProgressIndicator(minHeight: 2),
              if (!test.finished && test.choice != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: RButton(
                      key: const ValueKey('category-test-next'),
                      onTap: busy
                          ? null
                          : () => run(() => widget.study.advance(id)),
                      child: Rt(
                        uiKey(context, 'uNextQuestion'),
                        raw: true,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 2, 16, 12),
                child: Rt(
                  uiKey(context, 'uTestSavedHint'),
                  raw: true,
                  size: 11,
                  color: R.muted,
                  align: TextAlign.center,
                ),
              ),
            ],
          );
        },
      ),
    ),
  );

  /// The answer feedback sits under the choices; on short screens it would
  /// otherwise stay below the fold, hidden behind the Next button.
  void revealFeedback() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = feedbackKey.currentContext;
      if (!mounted || target == null) return;
      Scrollable.ensureVisible(
        target,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 200),
      );
    });
  }

  Widget question(IntegratedQuestion q, CategoryTest test) {
    final localized = q.localized((c) => label(q, c));
    if (localized == null) {
      return Rt(uiKey(context, 'uTestUnavailable'), raw: true);
    }
    // A retry round shows the same question with its choices in a new order,
    // so the answer cannot be picked from its remembered position.
    final retryRound = test.queue.length < widget.study.questions(id).length;
    final choices = localized.options;
    final shift = retryRound && choices.length > 1 ? 1 : 0;
    final options = (options: [...choices.skip(shift), ...choices.take(shift)]);
    return RSurface(
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (q.kind == IntegratedQuestionKind.sign) ?questionPhoto(q),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Rt(
                  uiKey(context, switch (q.kind) {
                    IntegratedQuestionKind.sign => 'cSignQuestion',
                    IntegratedQuestionKind.situation => 'cSituationQuestion',
                    IntegratedQuestionKind.expressionForSituation =>
                      'uSituationExpression',
                    _ => 'cMeaningQuestion',
                  }),
                  raw: true,
                  size: 17,
                ),
                const SizedBox(height: 10),
                if (q.situation != null)
                  Rt(
                    contentText(
                      context,
                      q.situation!.id,
                      'title',
                      q.situation!.title,
                    ),
                    raw: true,
                    size: 20,
                  ),
                if (q.kind == IntegratedQuestionKind.situation) ...[
                  for (final line in q.target.dialogue!.lines)
                    Rt(
                      widget.study.catalog.lineText(line),
                      raw: true,
                      size: 19,
                    ),
                  rIconButton(
                    'audio',
                    () => widget.voice.say(
                      q.target.dialogue!.lines
                          .map(widget.study.catalog.lineText)
                          .join(' '),
                    ),
                    label: 'Listen',
                  ),
                ] else if (q.situation == null)
                  Row(
                    children: [
                      Expanded(child: Rt(q.target.korean, raw: true, size: 25)),
                      rIconButton(
                        'audio',
                        () => widget.voice.say(q.target.korean),
                        label: 'Listen',
                      ),
                    ],
                  ),
                const SizedBox(height: 14),
                for (final choice in options.options)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: RButton(
                      key: ValueKey('test-answer-${choice.key}'),
                      label: label(q, choice),
                      rawLabel: true,
                      selected: test.choice == choice.key,
                      onTap: busy || test.choice != null
                          ? null
                          : () => run(() async {
                              final ok = await widget.study.submit(
                                id,
                                choice.key,
                              );
                              revealFeedback();
                              return ok;
                            }),
                      color: test.choice != null && q.correct(choice.key)
                          ? R.tealSoft
                          : test.choice == choice.key
                          ? R.redSoft
                          : Colors.white,
                      border: R.outline,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          if (test.choice != null &&
                              (test.choice == choice.key ||
                                  q.correct(choice.key))) ...[
                            Ri(
                              q.correct(choice.key) ? 'check' : 'close',
                              color: q.correct(choice.key) ? R.teal : R.red,
                              size: 19,
                            ),
                            const SizedBox(width: 8),
                          ],
                          Expanded(
                            child: Rt(label(q, choice), raw: true, size: 15),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (test.choice != null)
                  Semantics(
                    key: feedbackKey,
                    liveRegion: true,
                    child: Rt(
                      uiKey(
                        context,
                        q.correct(test.choice!) ? 'cCorrect' : 'cWrong',
                        args: q.correct(test.choice!)
                            ? []
                            : [label(q, q.target)],
                      ),
                      raw: true,
                      size: 14,
                      color: q.correct(test.choice!) ? R.teal : R.red,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
