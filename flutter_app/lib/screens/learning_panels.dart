import 'package:flutter/material.dart';

import '../learning_store.dart';
import '../voice_service.dart';
import '../widgets/sign_photo.dart';
import '../widgets/cozy_widgets.dart';
import '../theme/cozy_tokens.dart';
import '../path/curriculum.dart';
import 'photo_lesson.dart';
import 'quiz_page.dart';
import 'card_preview.dart';

class ReviewPanel extends StatefulWidget {
  final LearningStore store;
  final VoiceService voice;
  const ReviewPanel({super.key, required this.store, required this.voice});
  @override
  State<ReviewPanel> createState() => _ReviewState();
}

class _ReviewState extends State<ReviewPanel> {
  String category = 'All', field = 'all', kind = 'all';
  bool readyOnly = true;
  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final candidates = allCards
        .where((c) => store.progress.containsKey(c.id))
        .toList();
    bool ready(String id) => store.isDue(id) || store.marks[id] == 'review';
    final fieldIds = field == 'all'
        ? null
        : learningFields.firstWhere((f) => f.id == field).cardIds;
    final cards = candidates
        .where(
          (c) =>
              (category == 'All' || category == c.category) &&
              (fieldIds == null || fieldIds.contains(c.id)) &&
              (kind == 'all' || (kind == 'signs') == c.isSign) &&
              (!readyOnly || ready(c.id)),
        )
        .toList();
    final due = cards.where((c) => ready(c.id)).toList();
    void open(Widget page) =>
        Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
    Widget rows(bool sign) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final c in cards.where((c) => c.isSign == sign))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CozySurface(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: c.isSign
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: SizedBox(
                          width: 48,
                          child: SignPhoto(
                            card: c,
                            height: 52,
                            label: false,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                          ),
                        ),
                      )
                    : Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: CozyColors.mint,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.menu_book_rounded,
                          color: CozyColors.blue,
                        ),
                      ),
                title: Text(
                  c.ko,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.en),
                    const SizedBox(height: 5),
                    CozyStatus(
                      store.statusLabel(c.id),
                      icon: ready(c.id)
                          ? Icons.refresh_rounded
                          : Icons.schedule_rounded,
                    ),
                  ],
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    showCardPreview(context, c, widget.voice, store: store),
              ),
            ),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CozyHeader(
          eyebrow: 'A LITTLE REFRESH',
          title: 'Time to remember',
          subtitle:
              '${store.dueCards.length} due today · ${store.review.length} marked for review',
          art: 'book',
        ),
        if (candidates.isEmpty)
          const CozyEmpty(
            title: 'Your next review will find you',
            message: 'Nothing to review yet. Learn a sign to start your review schedule.',
          ),
        if (candidates.isNotEmpty)
          CozySurface(
            tint: due.isEmpty ? CozyColors.mint : CozyColors.peach,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  due.isEmpty
                      ? 'You’re caught up!'
                      : '${due.length} little ${due.length == 1 ? 'discovery' : 'discoveries'} to revisit',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 5),
                Text(
                  due.isEmpty
                      ? 'Browse your upcoming reviews, or enjoy a new lesson.'
                      : '${due.where((c) => c.isSign).length} ${due.where((c) => c.isSign).length == 1 ? 'sign' : 'signs'} · ${due.where((c) => !c.isSign).length} ${due.where((c) => !c.isSign).length == 1 ? 'word' : 'words'}',
                ),
                const SizedBox(height: 12),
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
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Start review'),
                ),
              ],
            ),
          ),
        const CozySection('Your review shelf'),
        CozyFields(
          selected: field,
          onChanged: (v) => setState(() => field = v),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 6,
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
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final option in [
              ('all', 'All content'),
              ('signs', 'Signs'),
              ('words', 'Words'),
            ])
              FilterChip(
                label: Text(option.$2),
                selected: kind == option.$1,
                onSelected: (_) => setState(() => kind = option.$1),
              ),
          ],
        ),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const Text('More filters'),
          children: [
            DropdownButtonFormField<String>(
              key: const ValueKey('review-category'),
              initialValue: category,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                'All',
                ...allCards.map((c) => c.category).toSet(),
              ].map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
              onChanged: (v) => setState(() => category = v!),
            ),
            const SizedBox(height: 12),
          ],
        ),
        if (candidates.isNotEmpty && cards.isEmpty)
          const CozyEmpty(
            title: 'A clear little shelf',
            message: 'No cards match these filters. Try All learned for your upcoming reviews.',
          ),
        if (cards.any((c) => c.isSign)) ...[
          const CozySection('Signs to revisit'),
          rows(true),
        ],
        if (cards.any((c) => !c.isSign)) ...[
          const CozySection('Words to remember'),
          rows(false),
        ],
        if (cards.isNotEmpty)
          OutlinedButton.icon(
            onPressed: () => open(
              QuizPage(store: store, items: cards, title: 'Review quiz'),
            ),
            icon: const Icon(Icons.quiz_outlined),
            label: const Text('Quiz these words'),
          ),
        const SizedBox(height: 12),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const Text('How review works'),
          children: const [
            Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(
                'Known cards return after 1, 3, 7, 14 and 30 days. Review again schedules a card within 10 minutes or at your next launch. Quiz results stay separate from your self-assessment.',
              ),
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
    final total = store.quizzes.fold<int>(0, (s, q) => s + (q['total'] as int)),
        correct = store.quizzes.fold<int>(
          0,
          (s, q) => s + (q['correct'] as int),
        );
    final days = List.generate(
      7,
      (i) => store.clock().subtract(Duration(days: 6 - i)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CozySection('Learning overview'),
        CozySurface(
          child: LayoutBuilder(
            builder: (c, box) => Wrap(
              spacing: 14,
              runSpacing: 18,
              children: [
                for (final e in [
                  (
                    'Learned',
                    '$learned / ${allCards.length}',
                    Icons.auto_stories_rounded,
                  ),
                  (
                    'Marked as known',
                    '${store.known}',
                    Icons.check_circle_outline,
                  ),
                  (
                    'Need review',
                    '${store.review.length}',
                    Icons.refresh_rounded,
                  ),
                  ('Today', '${store.todayCount}', Icons.wb_sunny_outlined),
                ])
                  SizedBox(
                    width: (box.maxWidth - 14) / 2,
                    child: CozyMetric(value: e.$2, label: e.$1, icon: e.$3),
                  ),
              ],
            ),
          ),
        ),
        const CozySection('Quiz accuracy'),
        CozySurface(
          tint: CozyColors.mint,
          child: Row(
            children: [
              const Icon(Icons.checklist_rounded, color: CozyColors.blue),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      total == 0
                          ? 'No quiz results yet'
                          : '${(correct / total * 100).round()}% · $correct / $total correct',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Self-assessment and quiz accuracy are separate measures.',
                      style: TextStyle(fontSize: 12, color: CozyColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const CozySection('The last 7 days'),
        CozySurface(
          child: Row(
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
                        Text('$count', style: const TextStyle(fontSize: 11)),
                        const SizedBox(height: 7),
                        Container(
                          height: 7 + count.clamp(0, 12) * 4.0,
                          width: 16,
                          decoration: BoxDecoration(
                            color: count == 0
                                ? CozyColors.line
                                : const Color(0xff7ab69e),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 7),
                        FittedBox(
                          child: Text(
                            '${d.month}/${d.day}',
                            style: const TextStyle(fontSize: 10),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const CozySection('Your learning diary'),
        CozySurface(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text('Recent learning'),
            subtitle: Text('${store.events.length} recorded activities'),
            children: [
              if (store.events.isEmpty)
                const Text('Your first learning activity will appear here.'),
              ...store.events.reversed
                  .take(10)
                  .map(
                    (e) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        e['result'] == 'review'
                            ? Icons.refresh_rounded
                            : Icons.check_circle_outline,
                        color: CozyColors.blue,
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
            ],
          ),
        ),
        const SizedBox(height: 10),
        CozySurface(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text('Recent quizzes'),
            subtitle: Text('${store.quizzes.length} results'),
            children: [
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
          ),
        ),
        const SizedBox(height: 10),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const Text('By situation'),
          children: [
            for (final category in allCards.map((c) => c.category).toSet())
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '$category · ${allCards.where((c) => c.category == category && store.isLearned(c.id)).length} / ${allCards.where((c) => c.category == category).length}',
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value:
                          allCards
                              .where(
                                (c) =>
                                    c.category == category &&
                                    store.isLearned(c.id),
                              )
                              .length /
                          allCards.where((c) => c.category == category).length,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
