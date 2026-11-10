import 'package:flutter/material.dart';

import '../data/sign_curriculum.dart';
import '../data/travel_catalog.dart';
import '../l10n/content_localization.dart';
import '../l10n/localization.dart';
import '../reading/integrated_cards.dart';
import '../voice_service.dart';
import 'reference_widgets.dart';

const _green = Color(0xff1f8a5b), _greenSoft = Color(0xffe3f4ea);
const _red = Color(0xffc83c3c), _redSoft = Color(0xfffbe7e6);

/// A card's one check question: choose, check, then the lesson's Next
/// button (enabled through [onPassed]) completes the card.
///
/// A wrong answer shows a short hint and lets the learner choose again;
/// after two wrong answers the right choice is marked, but it still has
/// to be chosen and checked. Nothing is saved here.
class CardQuizView extends StatefulWidget {
  final IntegratedCard card;
  final MiniQuiz quiz;
  final TravelCatalog catalog;
  final VoiceService voice;
  final bool passed;
  final VoidCallback onPassed;
  const CardQuizView({
    super.key,
    required this.card,
    required this.quiz,
    required this.catalog,
    required this.voice,
    required this.passed,
    required this.onPassed,
  });
  @override
  State<CardQuizView> createState() => _CardQuizViewState();
}

enum _Result { none, correct, wrong }

class _CardQuizViewState extends State<CardQuizView> {
  String? choice;
  _Result result = _Result.none;
  int wrong = 0;

  MiniQuiz get quiz => widget.quiz;
  bool get solved => result == _Result.correct;

  @override
  void initState() {
    super.initState();
    if (widget.passed) {
      choice = quiz.answerId;
      result = _Result.correct;
    }
  }

  void select(String id) {
    if (solved) return;
    setState(() {
      choice = id;
      if (result == _Result.wrong) result = _Result.none;
    });
  }

  void check() {
    // One evaluation per selection: repeated taps do nothing.
    if (choice == null || result != _Result.none) return;
    final ok = quiz.correct(choice!);
    setState(() {
      result = ok ? _Result.correct : _Result.wrong;
      if (!ok) wrong++;
    });
    if (ok) widget.onPassed();
  }

  String label(BuildContext context, QuizChoice c) => c.line != null
      ? widget.catalog.lineText(c.line!)
      : wordMeaning(context, c.word!);

  String question(BuildContext context) => switch (quiz.kind) {
    QuizKind.sign => uiKey(context, 'cSignQuestion'),
    QuizKind.word => uiKey(context, 'uQuizWord', args: [quiz.subject!.ko]),
    QuizKind.reply => uiKey(context, 'uQuizReply'),
  };

  String hint(BuildContext context) => uiKey(
    context,
    wrong >= 2
        ? 'uQuizReveal'
        : switch (quiz.kind) {
            QuizKind.sign => 'uQuizHintSign',
            QuizKind.word => 'uQuizHintWord',
            QuizKind.reply => 'uQuizHintReply',
          },
  );

  Widget subject(BuildContext context) {
    switch (quiz.kind) {
      case QuizKind.sign:
        final photo = testPhoto(widget.card);
        if (photo == null) {
          return Rt(widget.card.sign!.ko, raw: true, size: 30);
        }
        return ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            key: ValueKey('quiz-photo-${photo.asset}'),
            height: (MediaQuery.sizeOf(context).height * .24).clamp(
              120.0,
              200.0,
            ),
            width: double.infinity,
            child: Image.asset(
              photo.asset,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) =>
                  Center(child: Rt(widget.card.sign!.ko, raw: true, size: 30)),
            ),
          ),
        );
      case QuizKind.word:
        final word = quiz.subject!;
        return Row(
          children: [
            Expanded(
              child: Rt(
                word.ko,
                key: const ValueKey('quiz-subject'),
                raw: true,
                size: 30,
                weight: FontWeight.w800,
              ),
            ),
            rIconButton(
              'audio',
              () => widget.voice.say(word.ko),
              key: const ValueKey('quiz-audio'),
              label: 'Listen',
            ),
          ],
        );
      case QuizKind.reply:
        final line = quiz.prompt!;
        final text = widget.catalog.lineText(line);
        final meaning = dialogueMeaning(context, line, widget.catalog);
        return RSurface(
          color: const Color(0xfff3f1ea),
          radius: 16,
          padding: const EdgeInsets.fromLTRB(14, 8, 4, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Rt(line.speaker, size: 11, color: R.teal),
                    Rt(
                      text,
                      key: const ValueKey('quiz-subject'),
                      raw: true,
                      size: 19,
                      weight: FontWeight.w700,
                    ),
                    if (meaning.trim() != text.trim())
                      Rt(
                        meaning,
                        raw: true,
                        size: 13,
                        weight: FontWeight.w500,
                        color: R.muted,
                      ),
                  ],
                ),
              ),
              rIconButton(
                'audio',
                () => widget.voice.say(text),
                key: const ValueKey('quiz-audio'),
                label: 'Listen',
                color: Colors.transparent,
                foreground: R.teal,
              ),
            ],
          ),
        );
    }
  }

  Widget option(BuildContext context, QuizChoice c) {
    final selected = choice == c.id;
    final answer = quiz.correct(c.id);
    final showRight = solved && answer;
    final showWrong = result == _Result.wrong && selected;
    final marked = !solved && wrong >= 2 && answer;
    final border = showRight
        ? _green
        : showWrong
        ? _red
        : selected
        ? R.teal
        : marked
        ? _green.withValues(alpha: .6)
        : R.outline;
    final fill = showRight
        ? _greenSoft
        : showWrong
        ? _redSoft
        : selected
        ? R.tealSoft
        : Colors.white;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: fill,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: border,
              width: selected || showRight || marked ? 2 : 1,
            ),
          ),
          child: InkWell(
            key: ValueKey('quiz-choice-${c.id}'),
            borderRadius: BorderRadius.circular(16),
            onTap: solved ? null : () => select(c.id),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Rt(
                        label(context, c),
                        raw: true,
                        size: 16,
                        weight: FontWeight.w700,
                      ),
                    ),
                    if (showRight)
                      const Ri('check', size: 22, color: _green)
                    else if (showWrong)
                      const Ri('close', size: 22, color: _red),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget feedback(BuildContext context) {
    final fast = MediaQuery.disableAnimationsOf(context);
    if (result == _Result.none && wrong < 2) return const SizedBox(height: 4);
    final right = solved;
    final color = right ? _green : (result == _Result.wrong ? _red : R.teal);
    final text = right
        ? uiKey(context, 'uQuizCorrect')
        : result == _Result.wrong
        ? '${uiKey(context, 'uQuizWrong')} ${hint(context)}'
        : hint(context);
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: const EdgeInsets.only(top: 2, bottom: 10),
        child: Row(
          key: ValueKey('quiz-feedback-${right ? 'correct' : 'wrong'}'),
          children: [
            if (right)
              TweenAnimationBuilder<double>(
                tween: Tween(begin: fast ? 1 : .6, end: 1),
                duration: fast
                    ? Duration.zero
                    : const Duration(milliseconds: 260),
                curve: Curves.easeOutBack,
                builder: (_, v, child) =>
                    Transform.scale(scale: v, child: child),
                child: Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    color: _green,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Ri('check', size: 18, color: Colors.white),
                ),
              ),
            if (right) const SizedBox(width: 10),
            Expanded(
              child: Rt(
                text,
                raw: true,
                size: right ? 18 : 14,
                weight: right ? FontWeight.w800 : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    key: ValueKey('card-quiz-${widget.card.id}'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Rt(
        question(context),
        key: const ValueKey('quiz-question'),
        raw: true,
        size: 17,
        weight: FontWeight.w800,
      ),
      const SizedBox(height: 12),
      subject(context),
      const SizedBox(height: 16),
      for (final c in quiz.choices) option(context, c),
      AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        child: KeyedSubtree(
          key: ValueKey('$result-$wrong'),
          child: feedback(context),
        ),
      ),
      if (!solved)
        RButton(
          key: const ValueKey('quiz-check'),
          // Dimmed until a choice can be checked.
          color: choice == null || result != _Result.none
              ? R.teal.withValues(alpha: .35)
              : R.teal,
          onTap: choice == null || result != _Result.none ? null : check,
          child: Rt(
            uiKey(context, 'uQuizCheck'),
            raw: true,
            color: Colors.white,
            align: TextAlign.center,
          ),
        ),
    ],
  );
}
