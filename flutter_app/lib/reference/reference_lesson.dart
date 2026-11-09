import 'dart:async';

import 'package:flutter/material.dart';

import '../data/travel_catalog.dart';
import '../l10n/content_localization.dart';
import '../l10n/localization.dart';
import '../learning_store.dart';
import '../reading/lesson_collection.dart';
import '../reading/reading_position.dart';
import '../voice_service.dart';
import 'reference_catalog.dart';
import 'reference_collection.dart';
import 'reference_learning_widgets.dart';
import 'reference_widgets.dart';

class ReferenceLesson extends StatefulWidget {
  final TravelCategory category;
  final LearningStore store;
  final VoiceService voice;
  final ReadingPositionStore reading;
  final int initialStep;
  final String? initialSignId;
  final double initialOffset;
  final TravelCatalog? catalog;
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
  });
  @override
  State<ReferenceLesson> createState() => _ReferenceLessonState();
}

class _ReferenceLessonState extends State<ReferenceLesson>
    with SingleTickerProviderStateMixin {
  late int step = widget.initialStep.clamp(0, 2);
  int item = 0;
  String conversationSection = 'expressions';
  String? sourceSignId;
  late PageController pages;
  late final AnimationController acquisition = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  LessonQuestion? question;
  String? selected;
  bool busy = false, saveError = false, unavailable = false;
  double offset = 0;
  String get id => widget.category.id;
  TravelCatalog get data => widget.catalog ?? travelCatalog;
  LessonCollection get collection => widget.reading.collection;
  List<LessonCard> get cards {
    final all = lessonCards(data, id, step, section: conversationSection);
    if (step != 1 || sourceSignId == null) return all;
    final related = data
        .relatedWordsForSign(sourceSignId!)
        .map((w) => w.id)
        .toSet();
    return [
      ...all.where((c) => related.contains(c.contentId)),
      ...all.where((c) => !related.contains(c.contentId)),
    ];
  }

  String get nextStepLabel =>
      step == 2 ? 'Finish lesson' : ['Go to Words', 'Go to Conversation'][step];

  @override
  void initState() {
    super.initState();
    final saved = widget.reading.forCategory(id);
    if (saved?.categoryId == id && saved?.step == step) {
      item = saved!.item;
      conversationSection = saved.conversationSection;
      sourceSignId = saved.sourceSignId;
    }
    if (widget.initialSignId != null) {
      step = 0;
      item = cards.indexWhere((c) => c.contentId == widget.initialSignId);
      sourceSignId = widget.initialSignId;
    }
    item = item.clamp(0, (cards.length - 1).clamp(0, 99999));
    offset = widget.initialOffset;
    pages = PageController(initialPage: item, keepPage: false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) remember();
    });
  }

  void remember() => unawaited(
    widget.reading.record(
      ReadingPosition(
        id,
        step,
        item: item,
        signId: step == 0 && cards.isNotEmpty ? cards[item].contentId : null,
        sourceSignId: sourceSignId,
        conversationSection: conversationSection,
        offset: offset,
      ),
    ),
  );

  void changeStep(int next, {String? section}) {
    if (busy) return;
    final previousPages = pages;
    pages = PageController(keepPage: false);
    widget.voice.stop();
    if (step == 0 && next == 1 && cards.isNotEmpty) {
      sourceSignId = cards[item].contentId;
    }
    setState(() {
      step = next.clamp(0, 2);
      if (section != null) conversationSection = section;
      item = 0;
      offset = 0;
      question = null;
      selected = null;
      saveError = false;
      unavailable = false;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      previousPages.dispose();
      if (!mounted) return;
      remember();
    });
  }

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

  void pageChanged(int next) {
    widget.voice.stop();
    setState(() {
      item = next;
      offset = 0;
      question = null;
      selected = null;
      saveError = false;
      unavailable = false;
    });
    remember();
  }

  void check(LessonCard card) {
    final pool = [
      ...cards,
      for (final category in data.categories.where((c) => c.id != id))
        ...lessonCards(data, category.id, step, section: conversationSection),
    ];
    setState(() {
      question = LessonQuestion.create(
        card,
        pool,
        (c) => lessonCardMeaning(context, c),
      );
      selected = null;
      unavailable = question == null;
    });
  }

  Future<void> answer(LessonCard card, String key) async {
    if (busy || selected != null || question == null) return;
    final correct = question!.isCorrect(key);
    final already = collection.result(card).acquired;
    setState(() {
      busy = true;
      saveError = false;
    });
    final saved = await collection.answer(card, correct: correct);
    if (!mounted) return;
    if (!saved) {
      setState(() {
        busy = false;
        saveError = true;
      });
      return;
    }
    setState(() => selected = key);
    if (correct) {
      // Commit first: leaving the route or reducing motion cannot undo a card.
      if (!already && !MediaQuery.disableAnimationsOf(context)) {
        try {
          await acquisition.forward(from: 0).orCancel;
        } on TickerCanceled {
          return;
        }
        if (!mounted) return;
        acquisition.reset();
      }
      setState(() => busy = false);
      if (item + 1 < cards.length) unawaited(move(item + 1));
    } else {
      setState(() => busy = false);
    }
  }

  Future<void> slow(String text) async {
    widget.voice.rate = .315;
    try {
      await widget.voice.say(text);
    } finally {
      widget.voice.rate = (widget.store.settings['speed'] as num).toDouble();
    }
  }

  @override
  void dispose() {
    pages.dispose();
    acquisition.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final list = cards;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) widget.voice.stop();
      },
      child: RPage(
        title: categoryName(context, widget.category),
        footer: rFooter(
          Row(
            children: [
              rIconButton(
                'left',
                busy
                    ? null
                    : step == 0
                    ? () => Navigator.pop(context)
                    : () => changeStep(step - 1),
                label: step == 0 ? 'Back' : 'Previous step',
                border: R.outline,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: RButton(
                  key: const ValueKey('lesson-next-step'),
                  label: nextStepLabel,
                  onTap: busy
                      ? null
                      : () {
                          if (step == 2) {
                            Navigator.pop(context);
                          } else {
                            changeStep(step + 1);
                          }
                        },
                  child: Rt(
                    nextStepLabel,
                    size: 14,
                    color: Colors.white,
                    align: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: LessonPhaseFlow(
                current: step,
                completed: widget.reading.completedPhases(id),
                keyPrefix: 'lesson-step',
                onSelect: busy ? null : changeStep,
              ),
            ),
            if (step == 2)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Row(
                  children: [
                    for (final option in [
                      ('expressions', 'Key expressions'),
                      ('dialogues', 'Situational conversations'),
                    ])
                      Expanded(
                        child: RButton(
                          key: ValueKey('conversation-${option.$1}'),
                          selected: conversationSection == option.$1,
                          color: conversationSection == option.$1
                              ? R.soft
                              : Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          onTap: busy
                              ? null
                              : () => changeStep(2, section: option.$1),
                          child: Rt(
                            option.$2,
                            size: 12,
                            align: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: Rt(
                        '${list.isEmpty ? 0 : item + 1} / ${list.length}',
                        key: const ValueKey('lesson-card-position'),
                        raw: true,
                        size: 13,
                        color: R.muted,
                      ),
                    ),
                  ),
                  RButton(
                    key: const ValueKey('lesson-collection'),
                    color: Colors.white.withValues(alpha: .8),
                    onTap: busy
                        ? null
                        : () async {
                            await widget.voice.stop();
                            if (!context.mounted) return;
                            await Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => ReferenceCollection(
                                  collection: collection,
                                  voice: widget.voice,
                                ),
                              ),
                            );
                            widget.voice.stop();
                          },
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Ri('check', size: 17, color: R.teal),
                        const SizedBox(width: 6),
                        Rt(
                          uiKey(
                            context,
                            'cCollectedCount',
                            args: ['${collection.acquired.length}'],
                          ),
                          raw: true,
                          size: 12,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
              child: LinearProgressIndicator(
                value: list.isEmpty
                    ? 0
                    : list.where((c) => collection.result(c).acquired).length /
                          list.length,
                minHeight: 4,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Expanded(
              child: list.isEmpty
                  ? Center(child: Rt(uiKey(context, 'cNoCards'), raw: true))
                  : LayoutBuilder(
                      builder: (context, bounds) => AnimatedBuilder(
                        animation: acquisition,
                        builder: (context, _) {
                          final t = Curves.easeInCubic.transform(
                            acquisition.value,
                          );
                          return Transform.translate(
                            offset: Offset(
                              bounds.maxWidth * .34 * t,
                              -bounds.maxHeight * .38 * t,
                            ),
                            child: Transform.scale(
                              key: const ValueKey('card-acquisition'),
                              scale: 1 - .78 * t,
                              alignment: Alignment.topRight,
                              child: Opacity(
                                opacity: (1 - t).clamp(0, 1),
                                child: PageView.builder(
                                  key: ValueKey(
                                    'lesson-cards-$step-$conversationSection',
                                  ),
                                  controller: pages,
                                  itemCount: list.length,
                                  physics: busy
                                      ? const NeverScrollableScrollPhysics()
                                      : null,
                                  onPageChanged: pageChanged,
                                  itemBuilder: (context, i) => _LessonCardPage(
                                    key: ValueKey(list[i].key),
                                    initialOffset: i == item ? offset : 0,
                                    onScroll: (value) {
                                      if (i == item) {
                                        offset = value;
                                        remember();
                                      }
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        0,
                                        16,
                                        12,
                                      ),
                                      child: studyCard(list[i], i == item),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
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
                    label: step == 0 ? 'Previous sign' : 'Previous word',
                    border: R.outline,
                  ),
                  Expanded(
                    child: Rt(
                      uiKey(context, 'cSwipeHint'),
                      raw: true,
                      size: 12,
                      align: TextAlign.center,
                      color: R.muted,
                    ),
                  ),
                  rIconButton(
                    'right',
                    busy || (step == 2 && item + 1 >= list.length)
                        ? null
                        : () {
                            if (item + 1 < list.length) {
                              move(item + 1);
                            } else if (step < 2) {
                              changeStep(step + 1);
                            }
                          },
                    key: ValueKey(
                      step == 0 ? 'lesson-next-sign' : 'lesson-next-word',
                    ),
                    label: item + 1 < list.length
                        ? step == 0
                              ? 'Next sign'
                              : 'Next word'
                        : nextStepLabel,
                    border: R.outline,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget studyCard(LessonCard card, bool active) {
    final q = active ? question : null;
    final acquired = collection.result(card).acquired;
    final korean = card.dialogue == null
        ? card.korean
        : card.dialogue!.lines.map(data.lineText).join('\n');
    return RSurface(
      radius: 26,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (card.phase == 0)
            ReferenceSignArt(word: card.word!, height: 190, radius: 0),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (acquired)
                  Semantics(
                    liveRegion: true,
                    child: Row(
                      children: [
                        const Ri('check', color: R.teal, size: 18),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Rt(
                            uiKey(context, 'cCollected'),
                            raw: true,
                            size: 12,
                            color: R.teal,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (card.dialogue == null) ...[
                  Rt(
                    korean,
                    raw: true,
                    size: card.phase == 2 ? 26 : 38,
                    weight: FontWeight.w800,
                    align: TextAlign.center,
                  ),
                  if (widget.store.settings['roman'] == true &&
                      card.phase != 2) ...[
                    const SizedBox(height: 6),
                    Rt(
                      card.word!.roman,
                      raw: true,
                      size: 15,
                      color: R.blue,
                      align: TextAlign.center,
                    ),
                  ],
                  if (q == null) ...[
                    const SizedBox(height: 10),
                    Rt(
                      lessonCardMeaning(context, card),
                      raw: true,
                      size: 18,
                      weight: FontWeight.w600,
                      align: TextAlign.center,
                    ),
                  ],
                ] else ...[
                  if (q == null)
                    Rt(lessonCardMeaning(context, card), raw: true, size: 20),
                  for (final line in card.dialogue!.lines)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Rt(
                                  line.speaker,
                                  size: 12,
                                  color: R.blue,
                                ),
                              ),
                              rIconButton(
                                'audio',
                                active
                                    ? () =>
                                          widget.voice.say(data.lineText(line))
                                    : null,
                                key: ValueKey(
                                  'dialogue-line-${line.id ?? line.wordId}',
                                ),
                                label: 'Play phrase',
                              ),
                            ],
                          ),
                          Rt(data.lineText(line), raw: true, size: 20),
                          if (q == null)
                            Rt(
                              dialogueMeaning(context, line, data),
                              raw: true,
                              size: 14,
                              weight: FontWeight.w400,
                              color: R.muted,
                            ),
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: RButton(
                        key: card.dialogue == null
                            ? null
                            : ValueKey('dialogue-play-${card.contentId}'),
                        label: card.dialogue == null
                            ? 'Listen'
                            : 'Play whole dialogue',
                        onTap: active
                            ? () =>
                                  widget.voice.say(korean.replaceAll('\n', ' '))
                            : null,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Ri('audio', color: Colors.white),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Rt(
                                card.dialogue == null
                                    ? 'Listen'
                                    : 'Play whole dialogue',
                                size: 13,
                                color: Colors.white,
                                align: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (card.dialogue == null) ...[
                      const SizedBox(width: 10),
                      rIconButton(
                        'slow',
                        active ? () => slow(korean) : null,
                        label: 'Listen slowly',
                        border: R.outline,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                if (q == null)
                  RButton(
                    key: active ? const ValueKey('lesson-check') : null,
                    color: R.tealSoft,
                    foreground: R.teal,
                    onTap: active ? () => check(card) : null,
                    child: Rt(
                      uiKey(context, 'cQuickCheck'),
                      raw: true,
                      color: R.teal,
                    ),
                  ),
                if (active && unavailable)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Rt(
                      uiKey(context, 'cCheckUnavailable'),
                      raw: true,
                      size: 13,
                      color: R.muted,
                    ),
                  ),
                if (q != null) ...[
                  Rt(
                    uiKey(
                      context,
                      card.dialogue != null
                          ? 'cSituationQuestion'
                          : card.phase == 0
                          ? 'cSignQuestion'
                          : 'cMeaningQuestion',
                    ),
                    raw: true,
                    size: 16,
                  ),
                  const SizedBox(height: 10),
                  for (final choice in q.options)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: RButton(
                        key: ValueKey('answer-${choice.key}'),
                        label: lessonCardMeaning(context, choice),
                        rawLabel: true,
                        selected: selected == choice.key,
                        color: selected != null && q.isCorrect(choice.key)
                            ? R.tealSoft
                            : selected == choice.key
                            ? R.redSoft
                            : Colors.white,
                        border: selected != null && q.isCorrect(choice.key)
                            ? R.teal
                            : R.outline,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        onTap: busy || selected != null
                            ? null
                            : () => answer(card, choice.key),
                        child: Row(
                          children: [
                            if (selected != null &&
                                (q.isCorrect(choice.key) ||
                                    selected == choice.key)) ...[
                              Icon(
                                q.isCorrect(choice.key)
                                    ? Icons.check_circle_outline
                                    : Icons.close,
                                size: 20,
                                color: q.isCorrect(choice.key) ? R.teal : R.red,
                              ),
                              const SizedBox(width: 8),
                            ],
                            Expanded(
                              child: Rt(
                                lessonCardMeaning(context, choice),
                                raw: true,
                                size: 15,
                                weight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (selected != null)
                    Semantics(
                      liveRegion: true,
                      child: Rt(
                        uiKey(
                          context,
                          q.isCorrect(selected!) ? 'cCorrect' : 'cWrong',
                          args: q.isCorrect(selected!)
                              ? []
                              : [lessonCardMeaning(context, card)],
                        ),
                        raw: true,
                        size: 14,
                        color: q.isCorrect(selected!) ? R.teal : R.red,
                      ),
                    ),
                  if (selected != null && !q.isCorrect(selected!))
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: RButton(
                        key: const ValueKey('lesson-relearn'),
                        color: R.tealSoft,
                        onTap: () => setState(() {
                          question = null;
                          selected = null;
                        }),
                        child: Rt(
                          uiKey(context, 'cStudyAgain'),
                          raw: true,
                          color: R.teal,
                        ),
                      ),
                    ),
                ],
                if (active && busy)
                  const Padding(
                    padding: EdgeInsets.only(top: 8),
                    child: LinearProgressIndicator(),
                  ),
                if (active && saveError)
                  Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Semantics(
                      liveRegion: true,
                      child: Rt(
                        uiKey(context, 'cSaveFailed'),
                        raw: true,
                        size: 13,
                        color: R.red,
                      ),
                    ),
                  ),
                ListenableBuilder(
                  listenable: widget.voice,
                  builder: (context, _) => active && widget.voice.hasError
                      ? Rt(widget.voice.status, size: 12, color: R.red)
                      : const SizedBox.shrink(),
                ),
                if (active && widget.reading.saveFailed)
                  const Rt(
                    'Could not save your reading position. Please retry.',
                    size: 12,
                    color: R.red,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LessonCardPage extends StatefulWidget {
  final Widget child;
  final double initialOffset;
  final ValueChanged<double> onScroll;
  const _LessonCardPage({
    super.key,
    required this.child,
    required this.initialOffset,
    required this.onScroll,
  });
  @override
  State<_LessonCardPage> createState() => _LessonCardPageState();
}

class _LessonCardPageState extends State<_LessonCardPage> {
  late final scroll = ScrollController(
    initialScrollOffset: widget.initialOffset,
  );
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
