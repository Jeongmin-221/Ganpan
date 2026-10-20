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
    this.title = 'Word quiz',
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
        error = 'Learn a card first, then return to quiz the meanings you have practiced.';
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
    id = (await widget.store.beginQuiz(missed, 'Retry missed questions')).id;
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final q = quiz;
    if (loading) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (q == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(error ?? 'This saved quiz is unavailable.'),
        ),
      );
    }
    final c = cardFor(q.ids[q.index])!;
    final selected = q.answers[q.index];
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (widget.store.warning != null) Text(widget.store.warning!),
                if (q.completed) ...[
                  const Icon(
                    Icons.emoji_events_outlined,
                    size: 72,
                    color: Color(0xff2878c8),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${q.correct} / ${q.ids.length} correct',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Quiz result saved separately from self-assessment. Missed cards need review. A correct retry schedules a later review; it does not permanently mark a card as known.',
                  ),
                  const SizedBox(height: 20),
                  if (q.missed.isNotEmpty)
                    FilledButton(
                      onPressed: busy ? null : retry,
                      child: const Text('Retry missed questions'),
                    ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () =>
                        Navigator.popUntil(context, (route) => route.isFirst),
                    child: const Text('Back to home'),
                  ),
                ] else ...[
                  Text(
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
                  const Text('What does this sign or word mean?'),
                  const SizedBox(height: 16),
                  Text(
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
                          backgroundColor: selected != null && o == c.en
                              ? const Color(0xffddf3e8)
                              : selected == o
                              ? const Color(0xffffe4df)
                              : Colors.white,
                        ),
                        onPressed: selected != null || busy
                            ? null
                            : () => answer(o),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Text(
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
                      child: Text(
                        selected == c.en
                            ? 'Correct!'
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
                      child: Text(
                        q.index == q.ids.length - 1
                            ? 'See results'
                            : 'Next question',
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Text(
                    'Your question order and answers are saved. You can continue from Home.',
                    style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
