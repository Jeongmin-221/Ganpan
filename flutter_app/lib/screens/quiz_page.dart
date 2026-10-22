import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';

import 'package:flutter/material.dart';

import '../content.dart';
import '../learning_store.dart';
import '../widgets/sign_photo.dart';

class QuizPage extends StatefulWidget {
  final LearningStore store;
  final List<Word> items;
  final String title;
  final String? sessionId;
  const QuizPage({
    super.key,
    required this.store,
    required this.items,
    this.title = UiMessages.m413,
    this.sessionId,
  });
  @override
  State<QuizPage> createState() => _QuizState();
}

class _QuizState extends State<QuizPage> {
  String? id;
  bool loading = true, busy = false;
  String? error;
  QuizSession? get quiz => widget.store.quizSessions[id];
  @override
  void initState() {
    super.initState();
    initialize();
  }

  Future<void> initialize() async {
    if (widget.sessionId != null) {
      id = widget.sessionId;
    } else {
      try {
        id = (await widget.store.beginQuiz(widget.items, widget.title)).id;
      } on ArgumentError {
        error = UiMessages.m414;
      }
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> answer(String value) async {
    if (busy) return;
    setState(() => busy = true);
    await widget.store.answerQuiz(id!, value);
    if (mounted) setState(() => busy = false);
  }

  Future<void> next() async {
    if (busy) return;
    setState(() => busy = true);
    await widget.store.nextQuiz(id!);
    if (mounted) setState(() => busy = false);
  }

  Future<void> retry() async {
    if (busy) return;
    setState(() => busy = true);
    final missed = quiz!.missed.map((id) => cardFor(id)!).toList();
    id = (await widget.store.beginQuiz(missed, UiMessages.m415)).id;
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final q = quiz;
    if (loading) {
      return Scaffold(
        appBar: GanpanAppBar(context: context, title: LText(widget.title)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (q == null) {
      return Scaffold(
        appBar: GanpanAppBar(context: context, title: LText(widget.title)),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: LText(error ?? UiMessages.m416),
        ),
      );
    }
    final c = cardFor(q.ids[q.index])!;
    final selected = q.answers[q.index];
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: GanpanAppBar(context: context, title: LText(widget.title)),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  if (widget.store.warning != null)
                    LText(widget.store.warning!),
                  if (q.completed) ...[
                    const Icon(
                      Icons.emoji_events_outlined,
                      size: 72,
                      color: Color(0xff2878c8),
                    ),
                    const SizedBox(height: 16),
                    LText(
                      '${q.correct} / ${q.ids.length} correct',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const LText(UiMessages.m417),
                    const SizedBox(height: 20),
                    if (q.missed.isNotEmpty)
                      FilledButton(
                        onPressed: busy ? null : retry,
                        child: const LText(UiMessages.m415),
                      ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () =>
                          Navigator.popUntil(context, (route) => route.isFirst),
                      child: const LText(UiMessages.m404),
                    ),
                  ] else ...[
                    LText(
                      'QUESTION ${q.index + 1} / ${q.ids.length}',
                      style: const TextStyle(
                        color: Color(0xff2878c8),
                        letterSpacing: 1.3,
                      ),
                    ),
                    const SizedBox(height: 12),
                    LinearProgressIndicator(value: q.index / q.ids.length),
                    const SizedBox(height: 20),
                    if (c.isSign)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: SignPhoto(card: c, height: 200),
                      ),
                    const SizedBox(height: 16),
                    const LText(UiMessages.m419),
                    const SizedBox(height: 16),
                    LText(
                      c.ko,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ...q.options[q.index].map(
                      (o) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            alignment: Alignment.centerLeft,
                            backgroundColor:
                                selected != null &&
                                    q.optionId(q.index, o) == c.id
                                ? const Color(0xffddf3e8)
                                : selected == o
                                ? const Color(0xffffe4df)
                                : Colors.white,
                          ),
                          onPressed: selected != null || busy
                              ? null
                              : () => answer(q.optionId(q.index, o)),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: LText(
                              o,
                              style: const TextStyle(color: Color(0xff17324d)),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (selected != null) ...[
                      const SizedBox(height: 12),
                      Semantics(
                        liveRegion: true,
                        child: LText(
                          q.isCorrectAt(q.index)
                              ? UiMessages.m219
                              : 'Not quite. Correct answer: ${c.en}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: busy ? null : next,
                        child: LText(
                          q.index == q.ids.length - 1
                              ? UiMessages.m421
                              : UiMessages.m422,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    const LText(
                      UiMessages.m423,
                      style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
