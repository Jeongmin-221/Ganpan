import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';

import 'package:flutter/material.dart';

import '../content.dart';
import '../learning_store.dart';
import '../voice_service.dart';
import '../widgets/sign_photo.dart';
import '../widgets/cozy_widgets.dart';
import '../theme/cozy_tokens.dart';
import '../path/curriculum.dart';
import '../data/decks.dart';
import 'card_preview.dart';
import 'native_components.dart';
import 'learning_panels.dart';

class CollectionFilter extends ChangeNotifier {
  String field = 'all';
  bool learnedOnly = false;
  void select(String id, {bool? onlyLearned}) {
    field = id;
    learnedOnly = onlyLearned ?? learnedOnly;
    notifyListeners();
  }
}

class CollectionPage extends StatefulWidget {
  final LearningStore store;
  final VoiceService voice;
  final CollectionFilter? filter;
  final ValueChanged<String>? onLearnField;
  final VoidCallback? onReview;
  const CollectionPage({
    super.key,
    required this.store,
    required this.voice,
    this.filter,
    this.onLearnField,
    this.onReview,
  });
  @override
  State<CollectionPage> createState() => _CollectionPageState();
}

class _CollectionPageState extends State<CollectionPage> {
  late final CollectionFilter filter = widget.filter ?? CollectionFilter();
  final scroll = ScrollController();
  @override
  void initState() {
    super.initState();
    filter.addListener(changed);
  }

  void changed() {
    if (mounted) {
      setState(() {});
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && scroll.hasClients) scroll.jumpTo(0);
      });
    }
  }

  @override
  void dispose() {
    filter.removeListener(changed);
    if (widget.filter == null) filter.dispose();
    scroll.dispose();
    super.dispose();
  }

  void openCard(Word w) {
    if (!widget.store.isLearned(w.id) && widget.onLearnField != null) {
      widget.onLearnField!(
        learningFields.firstWhere((f) => f.cardIds.contains(w.id)).id,
      );
    } else {
      showCardPreview(context, w, widget.voice, store: widget.store);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pool = filter.field == 'all'
        ? allContent
        : learningFields.firstWhere((f) => f.id == filter.field).cards;
    final cards = pool
        .where((w) => !filter.learnedOnly || widget.store.isLearned(w.id))
        .toList();
    final signs = cards.where((w) => w.isSign).toList(),
        words = cards.where((w) => !w.isSign).toList();
    final signPool = pool.where((w) => w.isSign).toList();
    final learned = signPool.where((w) => widget.store.isLearned(w.id)).length;
    Widget block(Widget w) => SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: w,
      ),
    );
    return CustomScrollView(
      key: const PageStorageKey('collection-scroll'),
      controller: scroll,
      slivers: [
        block(
          CozyHeader(
            eyebrow: UiMessages.m244,
            title: UiMessages.m245,
            subtitle:
                '$learned / ${signPool.length} signs learned · ${pool.where((w) => widget.store.isLearned(w.id)).length} words & signs collected',
            art: 'collection',
          ),
        ),
        block(
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => FreePracticePage(
                    store: widget.store,
                    voice: widget.voice,
                  ),
                ),
              ),
              icon: const Icon(Icons.style_outlined),
              label: const LText(UiMessages.m247),
            ),
          ),
        ),
        if (widget.onReview != null)
          block(
            CollectionReviewSection(
              store: widget.store,
              voice: widget.voice,
              onReview: widget.onReview!,
            ),
          ),
        block(
          CozyFields(
            selected: filter.field,
            onChanged: (id) => filter.select(id),
          ),
        ),
        block(
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: const LText(UiMessages.m248),
            subtitle: LText('${cards.length} items'),
            value: filter.learnedOnly,
            onChanged: (v) => filter.select(filter.field, onlyLearned: v),
          ),
        ),
        if (cards.isEmpty)
          block(
            CozyEmpty(
              title: UiMessages.m249,
              message: UiMessages.m250,
              art: 'collection',
              action: TextButton(
                onPressed: () =>
                    filter.select(filter.field, onlyLearned: false),
                child: const LText(UiMessages.m251),
              ),
            ),
          ),
        if (signs.isNotEmpty) block(const CozySection(UiMessages.m252)),
        if (signs.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            sliver: SliverLayoutBuilder(
              builder: (c, box) {
                final columns = MediaQuery.textScalerOf(c).scale(1) > 1.4
                    ? 1
                    : box.crossAxisExtent > 570
                    ? 3
                    : 2;
                return SliverList.builder(
                  itemCount: (signs.length / columns).ceil(),
                  itemBuilder: (c, row) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var j = 0; j < columns; j++) ...[
                            if (j > 0) const SizedBox(width: 10),
                            Expanded(
                              child: row * columns + j >= signs.length
                                  ? const SizedBox()
                                  : _DiscoveryTile(
                                      card: signs[row * columns + j],
                                      learned: widget.store.isLearned(
                                        signs[row * columns + j].id,
                                      ),
                                      due:
                                          widget.store.isDue(
                                            signs[row * columns + j].id,
                                          ) ||
                                          widget.store.marks[signs[row *
                                                          columns +
                                                      j]
                                                  .id] ==
                                              UiMessages.x61e62b213a,
                                      onTap: () =>
                                          openCard(signs[row * columns + j]),
                                    ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        if (words.isNotEmpty) block(const CozySection(UiMessages.m253)),
        for (final w in words)
          block(
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: CozySurface(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 3,
                ),
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    widget.store.isLearned(w.id)
                        ? Icons.bookmark_rounded
                        : Icons.lock_outline_rounded,
                    color: widget.store.isLearned(w.id)
                        ? CozyColors.blue
                        : CozyColors.muted,
                  ),
                  title: LText(
                    w.ko,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: LText(
                    widget.store.isLearned(w.id) ? w.en : UiMessages.m254,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => openCard(w),
                ),
              ),
            ),
          ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
      ],
    );
  }
}

class _DiscoveryTile extends StatelessWidget {
  final Word card;
  final bool learned, due;
  final VoidCallback onTap;
  const _DiscoveryTile({
    required this.card,
    required this.learned,
    required this.due,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: CozyColors.paper,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: const BorderSide(color: CozyColors.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      key: ValueKey('collect-${card.id}'),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            children: [
              Opacity(
                opacity: learned ? 1 : .55,
                child: SignPhoto(
                  card: card,
                  height: 118,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  label: false,
                ),
              ),
              Positioned(
                left: 8,
                bottom: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: CozyColors.paper,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: LText(
                    card.ko,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LText(card.ko, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 3),
                LText(
                  learned ? card.en : UiMessages.m255,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                CozyStatus(
                  learned
                      ? (due ? UiMessages.m256 : UiMessages.m257)
                      : UiMessages.m062,
                  learned: learned,
                  icon: learned && due ? Icons.refresh_rounded : null,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class FreePracticePage extends StatelessWidget {
  final LearningStore store;
  final VoiceService voice;
  const FreePracticePage({super.key, required this.store, required this.voice});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: GanpanAppBar(context: context, title: const LText(UiMessages.m258)),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: CustomScrollView(
            key: const PageStorageKey('free-deck-scroll'),
            slivers: [
              const SliverPadding(
                padding: EdgeInsets.fromLTRB(18, 6, 18, 0),
                sliver: SliverToBoxAdapter(
                  child: CozyHeader(
                    title: UiMessages.m259,
                    subtitle: UiMessages.m260,
                    art: 'book',
                  ),
                ),
              ),
              if (store.unfinished.isNotEmpty ||
                  store.unfinishedQuizzes.isNotEmpty)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const CozySection(UiMessages.m261),
                        SavedLessons(store: store, voice: voice),
                        const SizedBox(height: 14),
                      ],
                    ),
                  ),
                ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
                sliver: DeckGrid(decks: signDecks, store: store, voice: voice),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class CollectionReviewSection extends StatelessWidget {
  final LearningStore store;
  final VoiceService voice;
  final VoidCallback onReview;
  const CollectionReviewSection({
    super.key,
    required this.store,
    required this.voice,
    required this.onReview,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: CozySurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LText(UiMessages.reviewCollection),
          LText(
            uiMessage(context, '{p0} due · {p1} marked for review', [
              '${store.dueCards.length}',
              '${store.review.length}',
            ]),
            raw: true,
          ),
          OutlinedButton.icon(
            key: const ValueKey('collection-open-review'),
            onPressed: onReview,
            icon: const Icon(Icons.refresh_rounded),
            label: const LText(UiMessages.m313),
          ),
          ExpansionTile(
            key: const PageStorageKey('collection-review-filters'),
            tilePadding: EdgeInsets.zero,
            title: const LText(UiMessages.reviewFilters),
            children: [ReviewPanel(store: store, voice: voice)],
          ),
        ],
      ),
    ),
  );
}
