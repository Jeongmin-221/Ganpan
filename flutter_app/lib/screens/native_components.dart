import 'package:flutter/material.dart';

import '../data/decks.dart';
import '../learning_store.dart';
import '../voice_service.dart';
import '../theme/app_theme.dart';
import '../widgets/sign_photo.dart';
import 'deck_page.dart';
import 'photo_lesson.dart';
import 'quiz_page.dart';

class SectionTitle extends StatelessWidget {
  final String title;
  final Widget? trailing;
  const SectionTitle(this.title, {super.key, this.trailing});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 12),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}

class NativeAction extends StatelessWidget {
  final IconData icon;
  final String title, subtitle;
  final VoidCallback onTap;
  const NativeAction({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: EdgeInsets.zero,
    minVerticalPadding: 10,
    leading: DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primaryContainer
            .withValues(alpha: .45),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(11),
        child: Icon(icon, color: blue, size: 22),
      ),
    ),
    title: Text(title),
    subtitle: subtitle.isEmpty ? null : Text(subtitle),
    trailing: const Icon(Icons.chevron_right, size: 20),
    onTap: onTap,
  );
}

class DeckGrid extends StatelessWidget {
  final List<SignDeck> decks;
  final LearningStore store;
  final VoiceService voice;
  const DeckGrid({
    super.key,
    required this.decks,
    required this.store,
    required this.voice,
  });
  @override
  Widget build(BuildContext context) => SliverLayoutBuilder(
    builder: (context, c) {
      final width = (c.crossAxisExtent - 12) / 2;
      final photoHeight = (width * .6).clamp(82.0, 130.0);
      final height =
          photoHeight + 32 + 64 * MediaQuery.textScalerOf(context).scale(1);
      return SliverGrid(
        delegate: SliverChildBuilderDelegate((context, i) {
          final deck = decks[i];
          final known = deck.cards
              .where((c) => store.marks[c.id] == 'known')
              .length;
          return Material(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: Theme.of(context).colorScheme.outlineVariant
                    .withValues(alpha: .5),
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: ValueKey('deck-${deck.id}'),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) =>
                      SignDeckPage(store: store, voice: voice, deck: deck),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SignPhoto(
                    card: deck.cards.first,
                    height: photoHeight,
                    label: false,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          deck.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${deck.cards.length} signs · $known known',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }, childCount: decks.length),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          mainAxisExtent: height,
        ),
      );
    },
  );
}

class CurrentLesson extends StatelessWidget {
  final LearningStore store;
  final VoiceService voice;
  const CurrentLesson({super.key, required this.store, required this.voice});
  @override
  Widget build(BuildContext context) {
    final saved = store.unfinished.isEmpty ? null : store.unfinished.first;
    final deck = signDecks.first;
    final cards = saved?.ids.map((id) => cardFor(id)!).toList() ?? deck.cards;
    final position = saved?.index ?? 0;
    final title = saved?.title ?? deck.name;
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: 64,
                    child: cards[position].isSign
                        ? SignPhoto(
                            card: cards[position],
                            height: 64,
                            label: false,
                            fit: BoxFit.cover,
                            alignment: Alignment.topCenter,
                          )
                        : const SizedBox(
                            height: 64,
                            child: Icon(Icons.menu_book_outlined, color: blue),
                          ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        saved == null
                            ? '${cards.length} signs · about ${(cards.length / 3).ceil()} min'
                            : '$position of ${cards.length} completed',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: position / cards.length,
              minHeight: 4,
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: const ValueKey('current-lesson-action'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => PhotoLesson(
                      store: store,
                      voice: voice,
                      items: saved == null ? cards : const [],
                      sessionId: saved?.id,
                      title: title,
                    ),
                  ),
                ),
                icon: const Icon(Icons.play_arrow_rounded, size: 20),
                label: Text(
                  saved == null ? 'Start learning' : 'Continue learning',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SavedLessons extends StatelessWidget {
  final LearningStore store;
  final VoiceService voice;
  const SavedLessons({super.key, required this.store, required this.voice});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      ...store.unfinished.map(
        (s) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.play_circle_outline, color: blue),
          title: Text(s.title),
          subtitle: Text('${s.index} / ${s.ids.length} complete'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => PhotoLesson(
                store: store,
                voice: voice,
                items: const [],
                sessionId: s.id,
                title: s.title,
              ),
            ),
          ),
        ),
      ),
      ...store.unfinishedQuizzes.map(
        (q) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.quiz_outlined, color: blue),
          title: Text(q.title),
          subtitle: Text('Question ${q.index + 1} / ${q.ids.length}'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => QuizPage(
                store: store,
                items: const [],
                sessionId: q.id,
                title: q.title,
              ),
            ),
          ),
        ),
      ),
    ],
  );
}
