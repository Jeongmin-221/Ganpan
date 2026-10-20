import 'package:flutter/material.dart';

import '../learning_store.dart';
import '../voice_service.dart';
import '../widgets/sign_photo.dart';
import 'photo_lesson.dart';
import 'quiz_page.dart';
import 'sign_home.dart' show showCardPreview;

class ReviewPanel extends StatefulWidget {
  final LearningStore store;
  final VoiceService voice;
  const ReviewPanel({super.key, required this.store, required this.voice});
  @override
  State<ReviewPanel> createState() => _ReviewState();
}

class _ReviewState extends State<ReviewPanel> {
  String category = 'All';
  bool dueOnly = false;
  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final candidates = allCards
        .where((c) => store.progress.containsKey(c.id))
        .toList();
    final cards = candidates
        .where(
          (c) =>
              (category == 'All' || c.category == category) &&
              (!dueOnly || store.isDue(c.id)),
        )
        .toList();
    final ready = cards
        .where((c) => store.isDue(c.id) || store.marks[c.id] == 'review')
        .toList();
    void open(Widget p) =>
        Navigator.push(context, MaterialPageRoute<void>(builder: (_) => p));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'A little refresher',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: Color(0xff17324d),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          '${store.dueCards.length} cards due today · ${store.review.length} marked for review',
        ),
        const SizedBox(height: 12),
        const Text(
          'Known cards are scheduled for 1, 3, 7, 14, then 30 days. Review again: within 10 minutes or at the next launch.',
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: ready.isEmpty
              ? null
              : () => open(
                  PhotoLesson(
                    store: store,
                    voice: widget.voice,
                    items: ready,
                    title: 'A little refresher',
                    mode: 'review',
                  ),
                ),
          icon: const Icon(Icons.refresh),
          label: const Text('Start review'),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ['All', ...allCards.map((c) => c.category).toSet()]
              .map(
                (c) => ChoiceChip(
                  label: Text(c),
                  selected: category == c,
                  onSelected: (_) => setState(() => category = c),
                ),
              )
              .toList(),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Due today only'),
          value: dueOnly,
          onChanged: (v) => setState(() => dueOnly = v),
        ),
        if (candidates.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'Nothing to review yet. Learn a sign to start your review schedule.',
            ),
          ),
        if (candidates.isNotEmpty && cards.isEmpty)
          const Text('No cards match this filter.'),
        ...cards.map(
          (c) => Card(
            child: ListTile(
              minVerticalPadding: 12,
              leading: c.isSign
                  ? SizedBox(
                      width: 48,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SignPhoto(card: c, height: 48, label: false),
                      ),
                    )
                  : const Icon(Icons.menu_book_outlined),
              title: Text('${c.ko} · ${c.en}'),
              subtitle: Text(
                '${c.isSign ? 'Sign' : 'Travel word'} · ${store.statusLabel(c.id)}',
              ),
              onTap: () => showCardPreview(context, c, widget.voice),
            ),
          ),
        ),
        if (cards.isNotEmpty)
          OutlinedButton(
            onPressed: () => open(
              QuizPage(store: store, items: cards, title: 'Review quiz'),
            ),
            child: const Text('Quiz these words'),
          ),
      ],
    );
  }
}

class ProgressPanel extends StatelessWidget {
  final LearningStore store;
  const ProgressPanel({super.key, required this.store});
  @override
  Widget build(BuildContext context) {
    final learned = allCards.where((c) => store.isLearned(c.id)).length;
    final total = store.quizzes.fold<int>(0, (s, q) => s + (q['total'] as int));
    final correct = store.quizzes.fold<int>(
      0,
      (s, q) => s + (q['correct'] as int),
    );
    final days = List.generate(
      7,
      (i) => store.clock().subtract(Duration(days: 6 - i)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your little milestones',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: Color(0xff17324d),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$learned / ${allCards.length} cards learned',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                LinearProgressIndicator(value: learned / allCards.length),
                const SizedBox(height: 16),
                Text(
                  '${store.known} marked as known · ${store.review.length} need review',
                ),
                const SizedBox(height: 8),
                Text(
                  '${store.todayCount} cards practiced today · ${store.dueCards.length} due',
                ),
                const SizedBox(height: 16),
                Text(
                  total == 0
                      ? 'No quiz results yet'
                      : 'Quiz accuracy: ${(correct / total * 100).round()}% ($correct / $total)',
                ),
                const Text(
                  'Self-assessment and quiz accuracy are separate measures.',
                  style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'The last 7 days',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: days.map((d) {
            final count = store.events
                .where(
                  (e) =>
                      LearningStore.dayOf(
                        DateTime.parse(e['at'] as String).toLocal(),
                      ) ==
                      LearningStore.dayOf(d),
                )
                .map((e) => e['card'])
                .toSet()
                .length;
            return Expanded(
              child: Column(
                children: [
                  Text('$count', style: const TextStyle(fontSize: 12)),
                  const SizedBox(height: 8),
                  Container(
                    height: 8 + count.clamp(0, 12) * 5.0,
                    width: 22,
                    decoration: BoxDecoration(
                      color: const Color(0xff2878c8),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${d.month}/${d.day}',
                    style: const TextStyle(fontSize: 10),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
        const Text(
          'By situation',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        ...allCards.map((c) => c.category).toSet().map((cat) {
          final list = allCards.where((c) => c.category == cat);
          final count = list.where((c) => store.isLearned(c.id)).length;
          return ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(cat),
            subtitle: LinearProgressIndicator(value: count / list.length),
            trailing: Text('$count / ${list.length}'),
          );
        }),
        const SizedBox(height: 24),
        const Text(
          'Recent learning',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        if (store.events.isEmpty)
          const Text('Your first learning activity will appear here.'),
        ...store.events.reversed
            .take(10)
            .map(
              (e) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${cardFor(e['card'] as String)!.ko} · ${e['result'] == 'known' ? 'I know' : 'Review again'}',
                ),
                subtitle: Text(
                  '${e['mode']} · ${LearningStore.dayOf(DateTime.parse(e['at'] as String).toLocal())}',
                ),
              ),
            ),
        const SizedBox(height: 16),
        const Text(
          'Recent quizzes',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        ...store.quizzes.reversed
            .take(10)
            .map(
              (q) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${q['correct']} / ${q['total']} correct'),
                subtitle: Text((q['date'] as String).split('T').first),
              ),
            ),
      ],
    );
  }
}
