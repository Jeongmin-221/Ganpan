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
  late List<Word> items = List.of(widget.items);
  final missed = <Word>[];
  int index = 0, correct = 0;
  String? selected;
  bool busy = false, heard = false, textAlternative = false;
  final scroll = ScrollController();
  bool get done => index >= items.length;
  TravelExercise get question =>
      TravelExercise(items[index], widget.type, widget.book.cards);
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
            widget.voice.status.startsWith('Korean voice requested') ||
            widget.voice.status.startsWith('Playing Korean audio') ||
            widget.voice.status == 'Audio finished.',
      );
    }
  }

  Future<void> answer(String value) async {
    if (busy || selected != null) return;
    setState(() => busy = true);
    final q = question,
        ok = await widget.book.answer(
          question.word.id,
          value == question.answer,
        );
    if (!mounted) return;
    setState(() {
      busy = false;
      if (ok) {
        selected = value;
        if (value == q.answer) {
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
        appBar: AppBar(title: const Text('Travel practice')),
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
                      title: items.isEmpty
                          ? 'No expressions to practice'
                          : 'A little progress!',
                      subtitle: '$correct / ${items.length} correct',
                      art: 'award',
                    ),
                    const Text(
                      'Each answer is saved. Wrong answers enter your review list. Memorized is your own assessment, separate from quiz results.',
                    ),
                    if (missed.isNotEmpty)
                      FilledButton(
                        onPressed: retry,
                        child: const Text('Retry missed expressions'),
                      ),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Back to vocabulary'),
                    ),
                  ] else ...[
                    Text('${index + 1} of ${items.length}'),
                    LinearProgressIndicator(value: index / items.length),
                    const SizedBox(height: 20),
                    Text(switch (widget.type) {
                      TravelExerciseType.meaning =>
                        'Choose the English meaning',
                      TravelExerciseType.listening =>
                        'Listen and choose the meaning',
                      TravelExerciseType.expression =>
                        'Choose the Korean expression',
                    }, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 16),
                    if (q?.word.id.startsWith('saved:') == true)
                      const TranslationCredit(),
                    if (widget.type == TravelExerciseType.listening) ...[
                      OutlinedButton.icon(
                        onPressed: play,
                        icon: Icon(
                          widget.voice.active(q!.word.ko)
                              ? Icons.stop_circle_outlined
                              : Icons.volume_up_outlined,
                        ),
                        label: const Text('Listen in Korean'),
                      ),
                      TextButton(
                        onPressed: () => setState(() => textAlternative = true),
                        child: const Text('Show text instead of audio'),
                      ),
                      if (textAlternative || selected != null)
                        Text(
                          q.word.ko,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                    ] else
                      Text(
                        widget.type == TravelExerciseType.expression
                            ? q!.word.translation
                            : q!.word.ko,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    if (widget.type == TravelExerciseType.meaning)
                      KoreanAudioButton(voice: widget.voice, text: q.word.ko),
                    Semantics(
                      liveRegion: true,
                      child: Text(widget.voice.status),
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
                                : option == q.answer
                                ? const Color(0xffdff3e7)
                                : option == selected
                                ? const Color(0xffffe5e2)
                                : null,
                          ),
                          child: Text(option),
                        ),
                      ),
                    if (widget.book.warning != null) Text(widget.book.warning!),
                    if (selected != null) ...[
                      const SizedBox(height: 16),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          selected == q.answer
                              ? 'Correct!'
                              : 'Not quite. Correct answer: ${q.answer}',
                        ),
                      ),
                      CozySurface(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(q.word.ko),
                            Text(q.word.en),
                            if (q.word.example.isNotEmpty) ...[
                              Text(q.word.example),
                              Text(q.word.translation),
                              KoreanAudioButton(
                                voice: widget.voice,
                                text: q.word.example,
                                label: 'Listen to sentence',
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
                              child: Text(
                                widget.book.state(q.word.id)['learned'] == true
                                    ? 'Marked memorized'
                                    : 'Mark memorized',
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: busy ? null : next,
                        child: const Text('Continue'),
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
