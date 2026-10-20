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
            widget.voice.status.startsWith('Korean voice requested') ||
            widget.voice.status == 'Audio finished.' ||
            widget.voice.status.startsWith('Playing Korean audio'),
      );
    }
  }

  Future<void> check() async {
    if (busy || selected == null) return;
    setState(() => busy = true);
    final accepted = await store.submit(a, selected!);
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
      appBar: AppBar(
        leading: CloseButton(onPressed: () => Navigator.pop(context)),
        title: const Text('Stage result'),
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
                Text(
                  a.passed ? 'Stage complete!' : 'Keep going — try again',
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  stage.name,
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  '${a.correct} / ${stage.questions.length} correct · ${(a.correct / stage.questions.length * 100).round()}%',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  a.passed
                      ? following != null
                            ? 'Unlocked: ${following.name}'
                            : 'You completed this field. Revisit any stage to practice.'
                      : '80% is needed to pass. Your completed stages stay unlocked.',
                  textAlign: TextAlign.center,
                ),
                if (a.missed.isNotEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Text('Missed content is also available in Review.'),
                  ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: busy
                      ? null
                      : () => launch(
                          a.passed && following != null ? following : stage,
                          retry: !(a.passed && following != null),
                        ),
                  child: Text(
                    a.passed && following != null
                        ? 'Next stage'
                        : a.passed
                        ? 'Practice again'
                        : 'Try again',
                  ),
                ),
                if (a.passed && following != null)
                  TextButton(
                    onPressed: busy ? null : () => launch(stage, retry: true),
                    child: const Text('Practice this stage again'),
                  ),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Back to path'),
                ),
                if (store.warning != null) Text(store.warning!),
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
    final correct = answer == q.answer;
    final canAnswer = q.type != ExerciseType.word || studied;
    return Scaffold(
      appBar: AppBar(
        leading: CloseButton(onPressed: () => Navigator.pop(context)),
        title: Text('${a.index + 1} of ${a.stage.questions.length}'),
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
                Text(
                  a.stage.name,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 12),
                Text(q.prompt, style: Theme.of(context).textTheme.titleLarge),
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
                  Text(
                    q.card.ko,
                    style: Theme.of(context).textTheme.headlineLarge,
                    textAlign: TextAlign.center,
                  ),
                  if (!studied && !submitted) ...[
                    const SizedBox(height: 12),
                    Text(
                      q.card.en,
                      style: Theme.of(context).textTheme.titleLarge,
                      textAlign: TextAlign.center,
                    ),
                    Text(q.card.example, textAlign: TextAlign.center),
                    Text(q.card.translation, textAlign: TextAlign.center),
                    TextButton.icon(
                      onPressed: () => setState(() => studied = true),
                      icon: const Icon(Icons.check),
                      label: const Text('Ready to check'),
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
                        label: const Text('Listen in Korean'),
                      ),
                    )
                  else
                    KoreanAudioButton(voice: widget.voice, text: q.card.ko),
                  ListenableBuilder(
                    listenable: widget.voice,
                    builder: (c, _) => Semantics(
                      liveRegion: true,
                      child: Text(
                        widget.voice.status,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ),
                  if (q.type == ExerciseType.listening && !submitted) ...[
                    const Text(
                      'Listen before answering, or choose the text alternative. Text is never revealed automatically.',
                    ),
                    TextButton.icon(
                      onPressed: () => setState(() => textRevealed = true),
                      icon: const Icon(Icons.accessibility_new),
                      label: const Text('Show text instead of audio'),
                    ),
                    if (textRevealed) Text('Text alternative: ${q.card.ko}'),
                  ],
                ],
                if (submitted && q.type == ExerciseType.listening)
                  Text(
                    '${q.card.ko} · ${q.card.en}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                if (submitted && q.type == ExerciseType.sentence) ...[
                  Text(
                    q.card.example,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  KoreanAudioButton(
                    voice: widget.voice,
                    text: q.card.example,
                    label: 'Listen to completed sentence',
                  ),
                  ListenableBuilder(
                    listenable: widget.voice,
                    builder: (_, _) => Text(widget.voice.status),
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
                            backgroundColor: submitted && option == q.answer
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
                          child: Text(option),
                        ),
                      ),
                    ),
                if (store.warning != null) Text(store.warning!),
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
                    child: Text(
                      correct
                          ? 'Correct!'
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
                child: Text(
                  busy
                      ? 'Saving…'
                      : submitted
                      ? 'Continue'
                      : 'Check answer',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
