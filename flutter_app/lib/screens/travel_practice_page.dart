import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';
import '../l10n/content_localization.dart';

import 'package:flutter/material.dart';

import '../content.dart';
import '../travel/travel_store.dart';
import '../travel/travel_exercise.dart';
import '../voice_service.dart';
import '../voice_navigation.dart';
import '../widgets/cozy_widgets.dart';
import '../widgets/translation_credit.dart';
import '../widgets/korean_audio_button.dart';

class TravelPracticePage extends StatefulWidget {
  final TravelStore book;
  final VoiceService voice;
  final List<Word> items;
  final TravelExerciseType type;
  const TravelPracticePage({
    super.key,
    required this.book,
    required this.voice,
    required this.items,
    required this.type,
  });
  @override
  State<TravelPracticePage> createState() => _TravelPracticeState();
}

class _TravelPracticeState extends State<TravelPracticePage> {
  late List<Word> items = widget.items
      .where(
        (word) =>
            widget.type != TravelExerciseType.expression ||
            (word.example.trim().isNotEmpty &&
                word.translation.trim().isNotEmpty),
      )
      .toList();
  final missed = <Word>[];
  int index = 0, correct = 0;
  String? selected;
  bool busy = false, heard = false, textAlternative = false;
  final scroll = ScrollController();
  bool get done => index >= items.length;
  TravelExercise get question =>
      TravelExercise(items[index], widget.type, widget.book.cards);
  String choiceLabel(BuildContext context, TravelExercise q, String source) {
    final id = q.optionId(source);
    final word = q.choices.firstWhere((word) => word.id == id);
    return widget.type == TravelExerciseType.expression
        ? word.example
        : wordMeaning(context, word);
  }

  @override
  void dispose() {
    scroll.dispose();
    stopVoiceOnExit(widget.voice);
    super.dispose();
  }

  Future<void> play() async {
    final before = index;
    await widget.voice.say(items[index].ko);
    if (mounted && before == index) {
      setState(
        () => heard =
            heard ||
            widget.voice.status.startsWith(UiMessages.m200) ||
            widget.voice.status.startsWith(UiMessages.m201) ||
            widget.voice.status == UiMessages.m088,
      );
    }
  }

  Future<void> answer(String value) async {
    if (busy || selected != null) return;
    setState(() => busy = true);
    final q = question,
        ok = await widget.book.answer(
          question.word.id,
          question.optionId(value) == question.answerId,
        );
    if (!mounted) return;
    setState(() {
      busy = false;
      if (ok) {
        selected = value;
        if (q.optionId(value) == q.answerId) {
          correct++;
        } else {
          missed.add(q.word);
        }
      }
    });
  }

  Future<void> next() async {
    if (busy || selected == null) return;
    setState(() => busy = true);
    await widget.voice.stop();
    if (!mounted) return;
    setState(() {
      index++;
      selected = null;
      heard = false;
      textAlternative = false;
      busy = false;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  void retry() {
    widget.voice.stop();
    setState(() {
      items = List.of(missed);
      missed.clear();
      index = correct = 0;
      selected = null;
      heard = textAlternative = false;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.voice,
    builder: (context, _) {
      final q = done ? null : question;
      final canAnswer =
          widget.type != TravelExerciseType.listening ||
          heard ||
          textAlternative;
      return Scaffold(
        appBar: GanpanAppBar(
          context: context,
          title: const LText(UiMessages.m482),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                controller: scroll,
                padding: const EdgeInsets.all(20),
                children: [
                  if (done) ...[
                    CozyHeader(
                      title: items.isEmpty ? UiMessages.m483 : UiMessages.m484,
                      subtitle: '$correct / ${items.length} correct',
                      art: 'award',
                    ),
                    const LText(UiMessages.m485),
                    if (missed.isNotEmpty)
                      FilledButton(
                        onPressed: retry,
                        child: const LText(UiMessages.m486),
                      ),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const LText(UiMessages.m487),
                    ),
                  ] else ...[
                    LText('${index + 1} of ${items.length}'),
                    LinearProgressIndicator(value: index / items.length),
                    const SizedBox(height: 20),
                    LText(switch (widget.type) {
                      TravelExerciseType.meaning => UiMessages.m488,
                      TravelExerciseType.listening => UiMessages.m489,
                      TravelExerciseType.expression => UiMessages.m490,
                    }, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 16),
                    if (q?.word.id.startsWith('saved:') == true)
                      TranslationCredit(
                        engine: widget.book.saved
                            .where((p) => p.id == q!.word.id)
                            .firstOrNull
                            ?.engine,
                        origin: widget.book.saved
                            .where((p) => p.id == q!.word.id)
                            .firstOrNull
                            ?.origin,
                      ),
                    if (widget.type == TravelExerciseType.listening) ...[
                      OutlinedButton.icon(
                        onPressed: play,
                        icon: Icon(
                          widget.voice.active(q!.word.ko)
                              ? Icons.stop_circle_outlined
                              : Icons.volume_up_outlined,
                        ),
                        label: const LText(UiMessages.m214),
                      ),
                      TextButton(
                        onPressed: () => setState(() => textAlternative = true),
                        child: const LText(UiMessages.m216),
                      ),
                      if (textAlternative || selected != null)
                        LText(
                          q.word.ko,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                    ] else
                      Text(
                        widget.type == TravelExerciseType.expression
                            ? exampleMeaning(context, q!.word)
                            : q!.word.ko,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    if (widget.type == TravelExerciseType.meaning)
                      KoreanAudioButton(voice: widget.voice, text: q.word.ko),
                    Semantics(
                      liveRegion: true,
                      child: LText(widget.voice.status),
                    ),
                    for (final option in q.options)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: OutlinedButton(
                          onPressed: busy || selected != null || !canAnswer
                              ? null
                              : () => answer(option),
                          style: OutlinedButton.styleFrom(
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.all(16),
                            backgroundColor: selected == null
                                ? null
                                : q.optionId(option) == q.answerId
                                ? const Color(0xffdff3e7)
                                : option == selected
                                ? const Color(0xffffe5e2)
                                : null,
                          ),
                          child: Text(choiceLabel(context, q, option)),
                        ),
                      ),
                    if (widget.book.warning != null)
                      LText(widget.book.warning!),
                    if (selected != null) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        liveRegion: true,
                        child: LText(
                          q.optionId(selected!) == q.answerId
                              ? UiMessages.m219
                              : uiMessage(
                                  context,
                                  'Not quite. Correct answer: {p0}',
                                  [
                                    q.word.id.startsWith('saved:')
                                        ? q.answer
                                        : ui(context, q.answer),
                                  ],
                                ),
                          raw: true,
                        ),
                      ),
                      CozySurface(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            LText(q.word.ko),
                            Text(wordMeaning(context, q.word)),
                            if (q.word.example.isNotEmpty) ...[
                              LText(q.word.example),
                              Text(exampleMeaning(context, q.word)),
                              KoreanAudioButton(
                                voice: widget.voice,
                                text: q.word.example,
                                label: UiMessages.m242,
                              ),
                            ],
                            OutlinedButton(
                              onPressed: busy
                                  ? null
                                  : () async {
                                      setState(() => busy = true);
                                      await widget.book.mark(
                                        q.word.id,
                                        learned: true,
                                        review: false,
                                      );
                                      if (mounted) setState(() => busy = false);
                                    },
                              child: LText(
                                widget.book.state(q.word.id)['learned'] == true
                                    ? UiMessages.m491
                                    : UiMessages.m492,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: busy ? null : next,
                        child: const LText(UiMessages.m222),
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
