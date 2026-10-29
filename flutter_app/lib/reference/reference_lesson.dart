import 'dart:async';

import 'package:flutter/material.dart';

import '../content.dart';
import '../data/travel_catalog.dart';
import '../l10n/content_localization.dart';
import '../l10n/localization.dart';
import '../learning_store.dart';
import '../reading/reading_position.dart';
import '../travel/travel_store.dart';
import '../voice_service.dart';
import 'reference_catalog.dart';
import 'reference_widgets.dart';

class ReferenceLesson extends StatefulWidget {
  final TravelCategory category;
  final LearningStore store;
  final VoiceService voice;
  final ReadingPositionStore reading;
  final int initialStep;
  final String? initialSignId;
  final double initialOffset;
  const ReferenceLesson({
    super.key,
    required this.category,
    required this.store,
    required this.voice,
    required this.reading,
    this.initialStep = 0,
    this.initialSignId,
    this.initialOffset = 0,
  });
  @override
  State<ReferenceLesson> createState() => _ReferenceLessonState();
}

class _ReferenceLessonState extends State<ReferenceLesson> {
  late int step = widget.initialStep.clamp(0, 3);
  late final book = TravelStore(widget.store.prefs, legacy: widget.store);
  final scroll = ScrollController();
  int item = 0;
  bool marking = false;
  String get id => widget.category.id;
  List<Word> get wordList => travelCatalog.wordsFor(id);
  List<Word> get signList => travelCatalog.signsFor(id);
  String get nextStepLabel => step == 3
      ? 'Finish lesson'
      : ['Go to Signs', 'Go to Sentences', 'Go to Dialogue'][step];

  Widget itemForward(String label, VoidCallback onTap, {Key? key}) => SizedBox(
    width: 88,
    child: RButton(
      key: key,
      label: label,
      onTap: onTap,
      height: 56,
      radius: 16,
      padding: const EdgeInsets.all(4),
      color: Colors.white,
      border: R.outline,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Ri('right', size: 20),
          const SizedBox(height: 2),
          Rt(label, size: 12, align: TextAlign.center),
        ],
      ),
    ),
  );

  Widget soundButton(
    String icon,
    String label,
    VoidCallback onTap, {
    bool outlined = false,
  }) => RButton(
    label: label,
    onTap: onTap,
    height: 64,
    radius: 32,
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    color: outlined ? Colors.white : R.blue,
    border: outlined ? R.outline : null,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Ri(icon, size: 24, color: outlined ? R.blue : Colors.white),
        const SizedBox(width: 6),
        Flexible(
          child: Rt(
            label,
            size: 13,
            color: outlined ? R.blue : Colors.white,
            align: TextAlign.center,
          ),
        ),
      ],
    ),
  );
  @override
  void initState() {
    super.initState();
    final saved = widget.reading.value;
    if (saved?.categoryId == id && saved?.step == step) item = saved!.item;
    if (widget.initialSignId != null) {
      step = 1;
      item = signList.indexWhere((w) => w.id == widget.initialSignId);
    }
    item = item.clamp(
      0,
      ((step == 1 ? signList : wordList).length - 1).clamp(0, 999),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (scroll.hasClients) {
        scroll.jumpTo(
          widget.initialOffset.clamp(0, scroll.position.maxScrollExtent),
        );
      }
      remember();
    });
  }

  void remember() {
    unawaited(
      widget.reading.record(
        ReadingPosition(
          id,
          step,
          item: item,
          signId: step == 1 && signList.isNotEmpty
              ? signList[item.clamp(0, signList.length - 1)].id
              : null,
          offset: scroll.hasClients
              ? scroll.offset.clamp(0, double.infinity)
              : 0,
        ),
      ),
    );
  }

  void changeStep(int next) {
    widget.voice.stop();
    setState(() {
      step = next.clamp(0, 3);
      item = 0;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
    remember();
  }

  void changeItem(int next) {
    widget.voice.stop();
    final list = step == 1 ? signList : wordList;
    if (next < 0 || next >= list.length) return;
    setState(() => item = next);
    if (scroll.hasClients) scroll.jumpTo(0);
    remember();
  }

  @override
  void dispose() {
    scroll.dispose();
    book.dispose();
    super.dispose();
  }

  Future<void> mark(Word word) async {
    if (marking) return;
    marking = true;
    if (cardFor(word.id) != null) {
      await widget.store.mark(word.id, 'known');
    } else {
      await book.mark(word.id, learned: true, review: false);
    }
    if (!mounted) return;
    marking = false;
    final list = step == 1 ? signList : wordList;
    if (item + 1 < list.length) {
      changeItem(item + 1);
    } else {
      changeStep(step + 1);
    }
  }

  Future<void> slow(Word word) async {
    widget.voice.rate = .315;
    await widget.voice.say(word.ko);
    widget.voice.rate = (widget.store.settings['speed'] as num).toDouble();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: (didPop, _) {
      if (didPop) widget.voice.stop();
    },
    child: RPage(
      title: widget.category.id == 'cafe' ? 'Café' : widget.category.name,
      leading: rCategoryIcon(
        widget.category,
        size: 36,
        iconSize: 22,
        radius: 11,
      ),
      footer: rFooter(
        Row(
          children: [
            rIconButton(
              'left',
              step == 0
                  ? () => Navigator.pop(context)
                  : () => changeStep(step - 1),
              label: step == 0 ? 'Back' : 'Previous step',
              size: 56,
              radius: 16,
              border: R.outline,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: RButton(
                key: const ValueKey('lesson-next-step'),
                label: step == 3
                    ? uiKey(context, 'rFinishLessonHint')
                    : rLabel(context, nextStepLabel),
                rawLabel: true,
                height: 56,
                radius: 16,
                onTap: () {
                  if (step == 3) {
                    remember();
                    Navigator.pop(context);
                  } else {
                    changeStep(step + 1);
                  }
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Ri(
                      step == 3 ? 'flag' : R.stepIcons[step + 1],
                      size: 22,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Rt(
                        nextStepLabel,
                        size: 14,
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
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xffe4eaf2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  for (var i = 0; i < 4; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: RButton(
                        key: ValueKey('lesson-step-$i'),
                        label: rStepLabel(context, i),
                        rawLabel: true,
                        selected: i == step,
                        onTap: () => changeStep(i),
                        height: 48,
                        radius: 12,
                        color: i == step ? Colors.white : Colors.transparent,
                        child: Ri(
                          R.stepIcons[i],
                          color: i == step ? R.blue : R.muted,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          Expanded(
            child: NotificationListener<ScrollEndNotification>(
              onNotification: (_) {
                remember();
                return false;
              },
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                children: [
                  if (step == 0) ..._words(context),
                  if (step == 1) ..._signs(context),
                  if (step == 2) ..._sentences(context),
                  if (step == 3) ..._dialogues(context),
                  ListenableBuilder(
                    listenable: widget.voice,
                    builder: (context, _) => widget.voice.hasError
                        ? Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Rt(
                              widget.voice.status,
                              size: 12,
                              weight: FontWeight.w400,
                              color: R.red,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                  if (widget.reading.saveFailed)
                    const Rt(
                      'Could not save your reading position. Please retry.',
                      size: 12,
                      color: R.red,
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
  List<Widget> _words(BuildContext context) {
    final list = wordList;
    if (list.isEmpty) return [const Rt('No words in this topic yet.')];
    final word = list[item];
    return [
      Rt(
        uiKey(
          context,
          'rWordPosition',
          args: ['${item + 1}', '${list.length}'],
        ),
        raw: true,
        size: 12,
        color: R.muted,
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          for (var i = 0; i < list.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: Container(
                height: 5,
                decoration: BoxDecoration(
                  color: i == item ? R.blue : R.line,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 16),
      RSurface(
        radius: 28,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 322),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Transform.rotate(
                angle: -.07,
                child: Container(
                  width: 120,
                  height: 92,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: R.soft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 50,
                        height: 8,
                        decoration: BoxDecoration(
                          color: R.blue,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 9),
                      Container(height: 6, color: const Color(0xff9db5ec)),
                      const SizedBox(height: 9),
                      Container(
                        width: 67,
                        height: 6,
                        color: const Color(0xff9db5ec),
                      ),
                      const SizedBox(height: 9),
                      Container(
                        width: 75,
                        height: 6,
                        color: const Color(0xff9db5ec),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Rt(
                word.ko,
                raw: true,
                size: word.ko.length > 8 ? 32 : 52,
                weight: FontWeight.w800,
                align: TextAlign.center,
                spacing: -.5,
              ),
              if (widget.store.settings['roman'] == true) ...[
                const SizedBox(height: 8),
                Rt(
                  word.roman,
                  raw: true,
                  size: 16,
                  weight: FontWeight.w600,
                  color: R.blue,
                  align: TextAlign.center,
                ),
              ],
              const SizedBox(height: 8),
              Rt(
                wordMeaning(context, word),
                raw: true,
                size: 20,
                align: TextAlign.center,
              ),
              const SizedBox(height: 22),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: soundButton(
                      'audio',
                      'Listen',
                      () => widget.voice.say(word.ko),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: soundButton(
                      'slow',
                      'Listen slowly',
                      () => slow(word),
                      outlined: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          rIconButton(
            'left',
            item > 0 ? () => changeItem(item - 1) : null,
            label: 'Previous word',
            size: 56,
            radius: 16,
            border: R.outline,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: RButton(
              key: const ValueKey('lesson-mark-known'),
              label: 'Mark as known and continue',
              height: 56,
              radius: 16,
              color: R.teal,
              onTap: () => mark(word),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Ri('check', color: Colors.white, size: 20),
                  SizedBox(width: 6),
                  Flexible(
                    child: Rt(
                      'Mark as known',
                      color: Colors.white,
                      size: 13,
                      align: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          itemForward(
            item + 1 < list.length ? 'Next word' : 'Go to Signs',
            item + 1 < list.length
                ? () => changeItem(item + 1)
                : () => changeStep(1),
            key: const ValueKey('lesson-next-word'),
          ),
        ],
      ),
    ];
  }

  List<Widget> _signs(BuildContext context) {
    if (signList.isEmpty) {
      return [
        RSurface(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Ri('sign', size: 48, color: R.muted),
              const SizedBox(height: 12),
              const Rt('No signs in this topic yet.', align: TextAlign.center),
              const SizedBox(height: 16),
              RButton(
                onTap: () => changeStep(2),
                child: const Rt('Go to Sentences', color: Colors.white),
              ),
            ],
          ),
        ),
      ];
    }
    final word = signList[item.clamp(0, signList.length - 1)];
    return [
      ReferenceSignArt(word: word, height: 240, radius: 24),
      const SizedBox(height: 14),
      RSurface(
        radius: 22,
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Rt(word.ko, raw: true, size: 30, weight: FontWeight.w800),
                  if (widget.store.settings['roman'] == true)
                    Rt(
                      word.roman,
                      raw: true,
                      size: 14,
                      weight: FontWeight.w600,
                      color: R.blue,
                    ),
                  const SizedBox(height: 6),
                  Rt(wordMeaning(context, word), raw: true, size: 18),
                ],
              ),
            ),
            const SizedBox(width: 14),
            rIconButton(
              'audio',
              () => widget.voice.say(word.ko),
              label: 'Listen',
              size: 60,
              color: R.blue,
              foreground: Colors.white,
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Row(
        children: [
          const Ri('navSigns', color: R.muted),
          const SizedBox(width: 10),
          for (final c in travelCategories.where(
            (c) => travelCatalog.contains(c.id, word.id),
          )) ...[
            rCategoryIcon(c, size: 44, iconSize: 22, radius: 13),
            const SizedBox(width: 8),
          ],
        ],
      ),
      if (signList.length > 1) ...[
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            rIconButton(
              'left',
              item == 0 ? null : () => changeItem(item - 1),
              label: 'Previous sign',
              border: R.outline,
            ),
            Rt(
              '${item + 1} / ${signList.length}',
              raw: true,
              size: 13,
              color: R.muted,
            ),
            itemForward(
              item + 1 < signList.length ? 'Next sign' : 'Go to Sentences',
              item + 1 < signList.length
                  ? () => changeItem(item + 1)
                  : () => changeStep(2),
              key: const ValueKey('lesson-next-sign'),
            ),
          ],
        ),
      ],
    ];
  }

  List<Widget> _sentences(BuildContext context) => [
    for (final word in travelCatalog.sentencesFor(id)) ...[
      RSurface(
        radius: 20,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            rCategoryIcon(widget.category, size: 48, iconSize: 24, radius: 14),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Rt(
                    word.example,
                    raw: true,
                    size: 19,
                    weight: FontWeight.w800,
                  ),
                  const SizedBox(height: 4),
                  Rt(
                    exampleMeaning(context, word),
                    raw: true,
                    size: 14,
                    weight: FontWeight.w400,
                    color: const Color(0xff3a4a5e),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            rIconButton(
              'audio',
              () => widget.voice.say(word.example),
              label: 'Listen',
              size: 44,
              color: R.blue,
              foreground: Colors.white,
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
    ],
  ];
  List<Widget> _dialogues(BuildContext context) => [
    for (final dialogue in travelCatalog.dialoguesFor(id)) ...[
      for (final line in dialogue.lines)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            textDirection: line.speaker == 'Traveler'
                ? TextDirection.rtl
                : TextDirection.ltr,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: line.speaker == 'Traveler'
                    ? R.blue
                    : const Color(0xffe5eef6),
                child: Ri(
                  'person',
                  size: 20,
                  color: line.speaker == 'Traveler'
                      ? Colors.white
                      : const Color(0xff2f5a80),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: RSurface(
                  radius: 20,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  color: line.speaker == 'Traveler' ? R.blue : Colors.white,
                  border: line.speaker == 'Traveler' ? R.blue : R.line,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Rt(
                        travelCatalog.lineText(line),
                        raw: true,
                        size: 17,
                        color: line.speaker == 'Traveler'
                            ? Colors.white
                            : R.ink,
                      ),
                      const SizedBox(height: 4),
                      Rt(
                        dialogueMeaning(context, line, travelCatalog),
                        raw: true,
                        size: 13,
                        weight: FontWeight.w400,
                        color: line.speaker == 'Traveler'
                            ? Colors.white.withValues(alpha: .85)
                            : R.muted,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 28),
            ],
          ),
        ),
      const SizedBox(height: 6),
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 260),
          child: soundButton(
            'audio',
            'Play whole dialogue',
            () => widget.voice.say(
              dialogue.lines.map(travelCatalog.lineText).join(' '),
            ),
          ),
        ),
      ),
      const SizedBox(height: 18),
    ],
  ];
}
