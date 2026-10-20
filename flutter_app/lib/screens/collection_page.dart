import 'package:flutter/material.dart';

import '../content.dart';
import '../learning_store.dart';
import '../voice_service.dart';
import '../widgets/sign_photo.dart';
import '../path/curriculum.dart';
import 'card_preview.dart';
import 'native_components.dart';
import '../data/decks.dart';

class CollectionPage extends StatefulWidget {
  final LearningStore store;
  final VoiceService voice;
  const CollectionPage({super.key, required this.store, required this.voice});
  @override
  State<CollectionPage> createState() => _CollectionPageState();
}

class _CollectionPageState extends State<CollectionPage> {
  String field = 'all';
  bool learnedOnly = true;
  @override
  Widget build(BuildContext context) {
    final cards =
        (field == 'all'
                ? allContent
                : learningFields.firstWhere((f) => f.id == field).cards)
            .where((w) => !learnedOnly || widget.store.isLearned(w.id))
            .toList();
    final signs = cards.where((w) => w.isSign).toList();
    final words = cards.where((w) => !w.isSign).toList();
    Widget block(Widget w) => SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: w,
      ),
    );
    void preview(Word w) => showCardPreview(context, w, widget.voice);
    return CustomScrollView(
      key: const PageStorageKey('collection-scroll'),
      slivers: [
        block(
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              if (widget.store.unfinished.isNotEmpty ||
                  widget.store.unfinishedQuizzes.isNotEmpty) ...[
                const SectionTitle('Continue free practice'),
                SavedLessons(store: widget.store, voice: widget.voice),
              ],
              Text(
                'Your Korean collection',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: field,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Field'),
                items: [
                  const DropdownMenuItem(
                    value: 'all',
                    child: Text('All fields'),
                  ),
                  ...learningFields.map(
                    (f) => DropdownMenuItem(value: f.id, child: Text(f.name)),
                  ),
                ],
                onChanged: (v) => setState(() => field = v!),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Learned content only'),
                subtitle: Text('${cards.length} items'),
                value: learnedOnly,
                onChanged: (v) => setState(() => learnedOnly = v),
              ),
              if (cards.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      const Icon(Icons.collections_bookmark_outlined, size: 40),
                      const SizedBox(height: 12),
                      const Text(
                        'Your collection grows as you learn. Or explore freely below.',
                      ),
                      TextButton(
                        onPressed: () => setState(() => learnedOnly = false),
                        child: const Text('Explore all content'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (signs.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverLayoutBuilder(
              builder: (c, constraints) {
                final columns = MediaQuery.textScalerOf(c).scale(1) > 1.4
                    ? 1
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
                            if (j > 0) const SizedBox(width: 12),
                            Expanded(
                              child: row * columns + j >= signs.length
                                  ? const SizedBox()
                                  : _CollectedSign(
                                      card: signs[row * columns + j],
                                      status: widget.store.statusLabel(
                                        signs[row * columns + j].id,
                                      ),
                                      onTap: () =>
                                          preview(signs[row * columns + j]),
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
        for (final w in words)
          block(
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${w.ko} · ${w.en}'),
              subtitle: Text(widget.store.statusLabel(w.id)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => preview(w),
            ),
          ),
        block(
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: const Text('Free practice decks'),
            subtitle: const Text('Photo cards, swipe judgments and Undo'),
            children: [
              SizedBox(
                height: 480,
                child: CustomScrollView(
                  key: const PageStorageKey('free-deck-scroll'),
                  slivers: [
                    DeckGrid(
                      decks: signDecks,
                      store: widget.store,
                      voice: widget.voice,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
      ],
    );
  }
}

class _CollectedSign extends StatelessWidget {
  final Word card;
  final String status;
  final VoidCallback onTap;
  const _CollectedSign({
    required this.card,
    required this.status,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    borderRadius: BorderRadius.circular(18),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SignPhoto(
            card: card,
            height: 110,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            label: false,
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(card.ko, style: Theme.of(context).textTheme.titleMedium),
                Text(card.en),
                const SizedBox(height: 6),
                Text(status, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
