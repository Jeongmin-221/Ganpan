import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../voice_service.dart';
import '../voice_navigation.dart';
import '../widgets/korean_audio_button.dart';
import '../widgets/sign_photo.dart';
import 'curriculum.dart';
import 'path_store.dart';

class StageLesson extends StatefulWidget {
  final PathStore store;
  final StageAttempt attempt;
  final VoiceService voice;
  const StageLesson({
    super.key,
    required this.store,
    required this.attempt,
    required this.voice,
  });
  @override
  State<StageLesson> createState() => _StageLessonState();
}

class _StageLessonState extends State<StageLesson> {
  String? selected;
  bool busy = false,
      studied = false,
      audioRequested = false,
      textRevealed = false;
  final scroll = ScrollController();
  StageAttempt get a => widget.attempt;
  PathStore get store => widget.store;
  bool get reduce =>
      MediaQuery.disableAnimationsOf(context) ||
      store.learning.settings['reduceMotion'] == true;
  @override
  void initState() {
    super.initState();
    widget.voice.addListener(voiceChanged);
    if (a.finished) store.syncResult(a);
  }

  @override
  void didUpdateWidget(covariant StageLesson oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.voice != widget.voice) {
      oldWidget.voice.removeListener(voiceChanged);
      widget.voice.addListener(voiceChanged);
    }
  }

  void voiceChanged() {
    if (mounted &&
        (widget.voice.status.contains("unavailable") ||
            widget.voice.status.contains("failed") ||
            widget.voice.status.contains("could not"))) {
      setState(() => audioRequested = false);
    }
  }

  @override
  void dispose() {
    widget.voice.removeListener(voiceChanged);
    scroll.dispose();
    stopVoiceOnExit(widget.voice);
    super.dispose();
  }

  Future<void> play() async {
    final index = a.index;
    await widget.voice.say(a.stage.questions[index].card.ko);
    if (a.index != index) return;
    if (mounted) {
      setState(
        () => audioRequested =
            widget.voice.status.startsWith(UiMessages.m200) ||
            widget.voice.status == UiMessages.m088 ||
            widget.voice.status.startsWith(UiMessages.m201),
      );
    }
  }

  Future<void> check() async {
    if (busy || selected == null) return;
    setState(() => busy = true);
    final accepted = await store.submit(
      a,
      a.stage.questions[a.index].optionId(selected!),
    );
    if (!mounted) return;
    if (accepted && !reduce) HapticFeedback.selectionClick();
    setState(() => busy = false);
  }

  Future<void> next() async {
    if (busy) return;
    setState(() => busy = true);
    await widget.voice.stop();
    await store.advance(a);
    if (!mounted) return;
    setState(() {
      busy = false;
      selected = null;
      studied = false;
      audioRequested = false;
      textRevealed = false;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  Future<void> launch(LearningStage target, {required bool retry}) async {
    if (busy) return;
    setState(() => busy = true);
    final attempt = await store.start(target, retry: retry);
    if (!mounted) return;
    if (attempt == null) {
      setState(() => busy = false);
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (_) =>
            StageLesson(store: store, attempt: attempt, voice: widget.voice),
      ),
    );
  }

  Widget result() {
    final stage = a.stage;
    final list = stagesFor(stage.fieldId);
    final following = stage.order < list.length ? list[stage.order] : null;
    return Scaffold(
      appBar: GanpanAppBar(
        context: context,
        leading: CloseButton(onPressed: () => Navigator.pop(context)),
        title: const LText(UiMessages.m202),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                TweenAnimationBuilder<double>(
                  duration: Duration(milliseconds: reduce ? 0 : 450),
                  tween: Tween(begin: .7, end: 1),
                  builder: (c, v, child) =>
                      Transform.scale(scale: v, child: child),
                  child: Icon(
                    a.passed ? Icons.verified_rounded : Icons.flag_outlined,
                    size: 96,
                    color: a.passed
                        ? const Color(0xff2477c2)
                        : Theme.of(context).colorScheme.error,
                  ),
                ),
                const SizedBox(height: 24),
                LText(
                  a.passed ? UiMessages.m203 : UiMessages.m204,
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                LText(
                  stage.name,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                LText(
                  uiMessage(context, 'This attempt: {p0}% to pass', [
                    '${a.passPercent}',
                  ]),
                  raw: true,
                ),
                const SizedBox(height: 16),
                LText(
                  '${a.correct} / ${stage.questions.length} correct · ${(a.correct / stage.questions.length * 100).round()}%',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                LText(
                  a.passed
                      ? following != null
                            ? 'Unlocked: ${following.name}'
                            : UiMessages.m206
                      : uiMessage(
                          context,
                          '{p0}% is needed to pass. Completed stages stay unlocked.',
                          ['${a.passPercent}'],
                        ),
                  textAlign: TextAlign.center,
                ),
                if (a.missed.isNotEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: LText(UiMessages.m208),
                  ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: busy
                      ? null
                      : () => launch(
                          a.passed && following != null ? following : stage,
                          retry: !(a.passed && following != null),
                        ),
                  child: LText(
                    a.passed && following != null
                        ? UiMessages.m209
                        : a.passed
                        ? UiMessages.m210
                        : UiMessages.m211,
                  ),
                ),
                if (a.passed && following != null)
                  TextButton(
                    onPressed: busy ? null : () => launch(stage, retry: true),
                    child: const LText(UiMessages.m189),
                  ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const LText(UiMessages.m212),
                ),
                if (store.warning != null) LText(store.warning!),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (a.finished) return result();
    final q = a.stage.questions[a.index];
    final answer = a.answers[q.id];
    final submitted = answer != null;
    final correct = answer != null && q.optionId(answer) == q.answerId;
    final canAnswer = q.type != ExerciseType.word || studied;
    return Scaffold(
      appBar: GanpanAppBar(
        context: context,
        leading: CloseButton(onPressed: () => Navigator.pop(context)),
        title: LText('${a.index + 1} of ${a.stage.questions.length}'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: a.index / a.stage.questions.length,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          controller: scroll,
          padding: const EdgeInsets.all(20),
          child: AnimatedSwitcher(
            duration: Duration(milliseconds: reduce ? 0 : 180),
            child: Column(
              key: ValueKey('${a.id}:${a.index}'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LText(
                  a.stage.name,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                if (a.stage.type == ExerciseType.mixed)
                  LText(
                    uiMessage(context, 'This attempt: {p0}% to pass', [
                      '${a.passPercent}',
                    ]),
                    raw: true,
                  ),
                const SizedBox(height: 12),
                LText(
                  q.type == ExerciseType.sentence &&
                          Localizations.localeOf(context).languageCode == 'ko'
                      ? 'Complete the Korean phrase.\n${q.prompt.split('\n').last}'
                      : q.prompt,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 20),
                if (q.type == ExerciseType.sign)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: SignPhoto(
                      card: q.card,
                      height: (MediaQuery.sizeOf(context).height * .3).clamp(
                        160,
                        300,
                      ),
                    ),
                  ),
                if (q.type == ExerciseType.word) ...[
                  LText(
                    q.card.ko,
                    style: Theme.of(context).textTheme.headlineLarge,
                    textAlign: TextAlign.center,
                  ),
                  if (!studied && !submitted) ...[
                    const SizedBox(height: 12),
                    LText(
                      q.card.en,
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    LText(q.card.example, textAlign: TextAlign.center),
                    LText(q.card.translation, textAlign: TextAlign.center),
                    TextButton.icon(
                      onPressed: () => setState(() => studied = true),
                      icon: const Icon(Icons.check),
                      label: const LText(UiMessages.m213),
                    ),
                  ],
                ],
                if (q.type == ExerciseType.listening ||
                    q.type == ExerciseType.word ||
                    q.type == ExerciseType.sign) ...[
                  if (q.type == ExerciseType.listening)
                    ListenableBuilder(
                      listenable: widget.voice,
                      builder: (context, _) => OutlinedButton.icon(
                        onPressed: play,
                        icon: Icon(
                          widget.voice.active(q.card.ko)
                              ? Icons.stop_circle_outlined
                              : Icons.volume_up_rounded,
                        ),
                        label: const LText(UiMessages.m214),
                      ),
                    )
                  else
                    KoreanAudioButton(voice: widget.voice, text: q.card.ko),
                  ListenableBuilder(
                    listenable: widget.voice,
                    builder: (c, _) => Semantics(
                      liveRegion: true,
                      child: LText(
                        widget.voice.status,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ),
                  if (q.type == ExerciseType.listening && !submitted) ...[
                    const LText(UiMessages.m215),
                    TextButton.icon(
                      onPressed: () => setState(() => textRevealed = true),
                      icon: const Icon(Icons.accessibility_new),
                      label: const LText(UiMessages.m216),
                    ),
                    if (textRevealed) LText('Text alternative: ${q.card.ko}'),
                  ],
                ],
                if (submitted && q.type == ExerciseType.listening)
                  LText(
                    '${q.card.ko} · ${q.card.en}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                if (submitted && q.type == ExerciseType.sentence) ...[
                  LText(
                    q.card.example,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  KoreanAudioButton(
                    voice: widget.voice,
                    text: q.card.example,
                    label: UiMessages.m218,
                  ),
                  ListenableBuilder(
                    listenable: widget.voice,
                    builder: (_, _) => LText(widget.voice.status),
                  ),
                ],
                const SizedBox(height: 16),
                if (canAnswer || submitted)
                  for (final option in q.options)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Semantics(
                        selected: submitted
                            ? answer == option
                            : selected == option,
                        child: OutlinedButton(
                          key: ValueKey('option-$option'),
                          onPressed: submitted || busy
                              ? null
                              : () => setState(() => selected = option),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
                            ),
                            alignment: Alignment.centerLeft,
                            disabledForegroundColor: Theme.of(context)
                                .colorScheme
                                .onSurface,
                            backgroundColor:
                                submitted && q.optionId(option) == q.answerId
                                ? const Color(0xffdff3e7)
                                : submitted && option == answer
                                ? const Color(0xffffe5e2)
                                : selected == option
                                ? const Color(0xffe0edff)
                                : null,
                            side: BorderSide(
                              color: selected == option
                                  ? const Color(0xff2477c2)
                                  : const Color(0xffcdd8e3),
                              width: selected == option ? 2 : 1,
                            ),
                          ),
                          child: LText(option),
                        ),
                      ),
                    ),
                if (store.warning != null) LText(store.warning!),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (submitted)
                AnimatedContainer(
                  duration: Duration(milliseconds: reduce ? 0 : 160),
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: correct
                        ? const Color(0xffdff3e7)
                        : const Color(0xffffe5e2),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Semantics(
                    liveRegion: true,
                    child: LText(
                      correct
                          ? UiMessages.m219
                          : 'Not quite. Correct answer: ${q.answer}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              FilledButton(
                onPressed: busy
                    ? null
                    : submitted
                    ? next
                    : selected != null &&
                          canAnswer &&
                          (q.type != ExerciseType.listening ||
                              audioRequested ||
                              textRevealed)
                    ? check
                    : null,
                child: LText(
                  busy
                      ? UiMessages.m221
                      : submitted
                      ? UiMessages.m222
                      : UiMessages.m223,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
