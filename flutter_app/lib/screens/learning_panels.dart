import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';
import '../l10n/content_localization.dart';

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
  String category = UiMessages.m342, field = 'all', kind = 'all';
  bool readyOnly = true;
  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    final candidates = allCards
        .where((c) => store.progressFor(c.id) != null)
        .toList();
    bool ready(String id) =>
        store.isDue(id) || store.marks[id] == UiMessages.x61e62b213a;
    final fieldIds = field == 'all'
        ? null
        : learningFields.firstWhere((f) => f.id == field).cardIds;
    final cards = candidates
        .where(
          (c) =>
              (category == UiMessages.m342 || category == c.category) &&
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
                title: LText(
                  c.ko,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(wordMeaning(context, c)),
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
          eyebrow: UiMessages.m343,
          title: UiMessages.m344,
          subtitle:
              '${store.dueCards.length} due today · ${store.review.length} marked for review',
          art: 'book',
        ),
        if (candidates.isEmpty)
          const CozyEmpty(title: UiMessages.m346, message: UiMessages.m347),
        if (candidates.isNotEmpty)
          CozySurface(
            tint: due.isEmpty ? CozyColors.mint : CozyColors.peach,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LText(
                  due.isEmpty
                      ? UiMessages.m348
                      : '${due.length} little ${due.length == 1 ? 'discovery' : 'discoveries'} to revisit',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 5),
                LText(
                  due.isEmpty
                      ? UiMessages.m350
                      : '${due.where((c) => c.isSign).length} ${due.where((c) => c.isSign).length == 1 ? 'sign' : 'signs'} · ${due.where((c) => !c.isSign).length} ${due.where((c) => !c.isSign).length == 1 ? 'word' : 'words'}',
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: due.isEmpty
                      ? null
                      : () => open(
                          PhotoLesson(
                            returnToCaller: true,
                            store: store,
                            voice: widget.voice,
                            items: due,
                            title: UiMessages.m351,
                            mode: UiMessages.x61e62b213a,
                          ),
                        ),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const LText(UiMessages.m352),
                ),
              ],
            ),
          ),
        const CozySection(UiMessages.m353),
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
              label: const LText(UiMessages.m354),
              selected: readyOnly,
              onSelected: (_) => setState(() => readyOnly = true),
            ),
            ChoiceChip(
              label: const LText(UiMessages.m355),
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
              ('all', UiMessages.m356),
              ('signs', UiMessages.m357),
              ('words', UiMessages.m358),
            ])
              FilterChip(
                label: LText(option.$2),
                selected: kind == option.$1,
                onSelected: (_) => setState(() => kind = option.$1),
              ),
          ],
        ),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const LText(UiMessages.m359),
          children: [
            DropdownButtonFormField<String>(
              key: const ValueKey('review-category'),
              initialValue: category,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: ui(context, UiMessages.m360),
              ),
              items:
                  [UiMessages.m342, ...allCards.map((c) => c.category).toSet()]
                      .map((c) => DropdownMenuItem(value: c, child: LText(c)))
                      .toList(),
              onChanged: (v) => setState(() => category = v!),
            ),
            const SizedBox(height: 12),
          ],
        ),
        if (candidates.isNotEmpty && cards.isEmpty)
          const CozyEmpty(title: UiMessages.m361, message: UiMessages.m362),
        if (cards.any((c) => c.isSign)) ...[
          const CozySection(UiMessages.m363),
          rows(true),
        ],
        if (cards.any((c) => !c.isSign)) ...[
          const CozySection(UiMessages.m364),
          rows(false),
        ],
        if (cards.isNotEmpty)
          OutlinedButton.icon(
            onPressed: () => open(
              QuizPage(store: store, items: cards, title: UiMessages.m365),
            ),
            icon: const Icon(Icons.quiz_outlined),
            label: const LText(UiMessages.m366),
          ),
        const SizedBox(height: 12),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const LText(UiMessages.m367),
          children: const [
            Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: LText(UiMessages.m368),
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
        const CozySection(UiMessages.m369),
        CozySurface(
          child: LayoutBuilder(
            builder: (c, box) => Wrap(
              spacing: 14,
              runSpacing: 18,
              children: [
                for (final e in [
                  (
                    UiMessages.m257,
                    '$learned / ${allCards.length}',
                    Icons.auto_stories_rounded,
                  ),
                  (
                    UiMessages.m068,
                    '${store.known}',
                    Icons.check_circle_outline,
                  ),
                  (
                    UiMessages.m370,
                    '${store.review.length}',
                    Icons.refresh_rounded,
                  ),
                  (
                    UiMessages.m371,
                    '${store.todayCount}',
                    Icons.wb_sunny_outlined,
                  ),
                ])
                  SizedBox(
                    width: ((box.maxWidth - 14) / 2).clamp(
                      0.0,
                      double.infinity,
                    ),
                    child: CozyMetric(value: e.$2, label: e.$1, icon: e.$3),
                  ),
              ],
            ),
          ),
        ),
        const CozySection(UiMessages.m372),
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
                    LText(
                      total == 0
                          ? UiMessages.m373
                          : '${(correct / total * 100).round()}% · $correct / $total correct',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    const LText(
                      UiMessages.m375,
                      style: TextStyle(fontSize: 12, color: CozyColors.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const CozySection(UiMessages.m376),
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
                  label: ui(context, '${d.month}/${d.day}: $count cards'),
                  child: ExcludeSemantics(
                    child: Column(
                      children: [
                        LText('$count', style: const TextStyle(fontSize: 11)),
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
                          child: LText(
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
        const CozySection(UiMessages.m378),
        CozySurface(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
          child: ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const LText(UiMessages.m379),
            subtitle: LText('${store.events.length} recorded activities'),
            children: [
              if (store.events.isEmpty) const LText(UiMessages.m381),
              ...store.events.reversed
                  .take(10)
                  .map(
                    (e) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        e['result'] == UiMessages.x61e62b213a
                            ? Icons.refresh_rounded
                            : Icons.check_circle_outline,
                        color: CozyColors.blue,
                      ),
                      title: LText(
                        '${cardFor(e['card'] as String)!.ko} · ${e['result'] == 'known'
                            ? 'I know'
                            : e['result'] == 'correct'
                            ? 'Correct answer'
                            : 'Review again'}',
                      ),
                      subtitle: LText(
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
            title: const LText(UiMessages.m384),
            subtitle: LText('${store.quizzes.length} results'),
            children: [
              if (store.quizzes.isEmpty) const LText(UiMessages.m385),
              ...store.quizzes.reversed
                  .take(10)
                  .map(
                    (q) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.quiz_outlined),
                      title: LText('${q['correct']} / ${q['total']} correct'),
                      subtitle: LText((q['date'] as String).split('T').first),
                    ),
                  ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        ExpansionTile(
          tilePadding: EdgeInsets.zero,
          title: const LText(UiMessages.m386),
          children: [
            for (final category in allCards.map((c) => c.category).toSet())
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LText(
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
