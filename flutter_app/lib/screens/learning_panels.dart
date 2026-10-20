import 'package:flutter/material.dart';

import '../learning_store.dart';
import '../voice_service.dart';
import '../widgets/sign_photo.dart';
import '../theme/app_theme.dart';
import 'photo_lesson.dart';
import 'quiz_page.dart';
import 'card_preview.dart';
import 'native_components.dart' show SectionTitle;

class ReviewPanel extends StatefulWidget {
  final LearningStore store;
  final VoiceService voice;
  const ReviewPanel({super.key, required this.store, required this.voice});
  @override
  State<ReviewPanel> createState() => _ReviewState();
}

class _ReviewState extends State<ReviewPanel> {
  String category = 'All';
  bool readyOnly = true;
  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final candidates = allCards
        .where((c) => store.progress.containsKey(c.id))
        .toList();
    bool ready(String id) => store.isDue(id) || store.marks[id] == 'review';
    final cards = candidates
        .where(
          (c) =>
              (category == 'All' || category == c.category) &&
              (!readyOnly || ready(c.id)),
        )
        .toList();
    final due = cards.where((c) => ready(c.id)).toList();
    void open(Widget page) =>
        Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(
          '${store.dueCards.length} due today',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        Text(
          '${store.review.length} marked for review',
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Ready'),
              selected: readyOnly,
              onSelected: (_) => setState(() => readyOnly = true),
            ),
            ChoiceChip(
              label: const Text('All learned'),
              selected: !readyOnly,
              onSelected: (_) => setState(() => readyOnly = false),
            ),
          ],
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          key: const ValueKey('review-category'),
          initialValue: category,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Category'),
          items: [
            'All',
            ...allCards.map((c) => c.category).toSet(),
          ].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
          onChanged: (value) {
            if (value != null) setState(() => category = value);
          },
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: due.isEmpty
              ? null
              : () => open(
                  PhotoLesson(
                    store: store,
                    voice: widget.voice,
                    items: due,
                    title: 'Review',
                    mode: 'review',
                  ),
                ),
          icon: const Icon(Icons.play_arrow_rounded, size: 20),
          label: const Text('Start review'),
        ),
        const SizedBox(height: 20),
        if (candidates.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.task_alt_rounded, color: blue, size: 32),
                SizedBox(height: 12),
                Text(
                  'Nothing to review yet. Learn a sign to start your review schedule.',
                ),
              ],
            ),
          )
        else if (cards.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Text(
              'You’re caught up. Switch to All learned to see upcoming reviews.',
            ),
          ),
        ...cards.map(
          (c) => Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                minVerticalPadding: 12,
                leading: c.isSign
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: SizedBox(
                          width: 48,
                          child: SignPhoto(
                            card: c,
                            height: 48,
                            label: false,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                          ),
                        ),
                      )
                    : const Icon(Icons.menu_book_outlined),
                title: Text(
                  c.ko,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text('${c.en}\n${store.statusLabel(c.id)}'),
                trailing: const Icon(Icons.chevron_right, size: 20),
                onTap: () => showCardPreview(context, c, widget.voice),
              ),
              const Divider(height: 1),
            ],
          ),
        ),
        if (cards.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: OutlinedButton.icon(
              onPressed: () => open(
                QuizPage(store: store, items: cards, title: 'Review quiz'),
              ),
              icon: const Icon(Icons.quiz_outlined, size: 20),
              label: const Text('Quiz these words'),
            ),
          ),
        const SizedBox(height: 20),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          childrenPadding: const EdgeInsets.only(bottom: 16),
          title: const Text('How review works'),
          children: const [
            Text(
              'Known cards return after 1, 3, 7, 14 and 30 days. Review again schedules a card within 10 minutes or at your next launch. Quiz results stay separate from your self-assessment.',
            ),
          ],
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
        const SectionTitle('Learning overview'),
        LayoutBuilder(
          builder: (context, c) => Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final entry in [
                ('Learned', '$learned / ${allCards.length}'),
                ('Marked as known', '${store.known}'),
                ('Need review', '${store.review.length}'),
                ('Today', '${store.todayCount}'),
              ])
                SizedBox(
                  width: (c.maxWidth - 12) / 2,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.$1,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            entry.$2,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SectionTitle('Quiz accuracy'),
        Text(
          total == 0
              ? 'No quiz results yet'
              : '${(correct / total * 100).round()}% · $correct / $total correct',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        const Text(
          'Self-assessment and quiz accuracy are separate measures.',
          style: TextStyle(fontSize: 12, color: Color(0xff657382)),
        ),
        const SectionTitle('The last 7 days'),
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
              child: Semantics(
                label: '${d.month}/${d.day}: $count cards',
                child: ExcludeSemantics(
                  child: Column(
                    children: [
                      Text('$count', style: const TextStyle(fontSize: 12)),
                      const SizedBox(height: 8),
                      Container(
                        height: 8 + count.clamp(0, 12) * 5.0,
                        width: 18,
                        decoration: BoxDecoration(
                          color: blue,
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
                ),
              ),
            );
          }).toList(),
        ),
        const SectionTitle('By situation'),
        ...allCards.map((c) => c.category).toSet().map((category) {
          final cards = allCards.where((c) => c.category == category);
          final count = cards.where((c) => store.isLearned(c.id)).length;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(child: Text(category)),
                    Text(
                      '$count / ${cards.length}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: count / cards.length,
                  minHeight: 3,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          );
        }),
        const SectionTitle('Recent learning'),
        if (store.events.isEmpty)
          const Text('Your first learning activity will appear here.'),
        ...store.events.reversed
            .take(10)
            .map(
              (e) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  (e['result'] == 'known' || e['result'] == 'correct')
                      ? Icons.check_circle_outline
                      : Icons.refresh,
                  color: blue,
                ),
                title: Text(
                  '${cardFor(e['card'] as String)!.ko} · ${e['result'] == 'known'
                      ? 'I know'
                      : e['result'] == 'correct'
                      ? 'Correct answer'
                      : 'Review again'}',
                ),
                subtitle: Text(
                  '${e['mode']} · ${LearningStore.dayOf(DateTime.parse(e['at'] as String).toLocal())}',
                ),
              ),
            ),
        const SectionTitle('Recent quizzes'),
        if (store.quizzes.isEmpty)
          const Text('Your quiz results will appear here.'),
        ...store.quizzes.reversed
            .take(10)
            .map(
              (q) => ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.quiz_outlined),
                title: Text('${q['correct']} / ${q['total']} correct'),
                subtitle: Text((q['date'] as String).split('T').first),
              ),
            ),
      ],
    );
  }
}
