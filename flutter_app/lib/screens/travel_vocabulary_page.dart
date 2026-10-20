import 'package:flutter/material.dart';

import '../learning_store.dart';
import '../voice_service.dart';
import '../widgets/cozy_widgets.dart';
import '../widgets/translation_credit.dart';
import '../widgets/korean_audio_button.dart';
import '../travel/travel_store.dart';
import '../travel/travel_exercise.dart';
import 'travel_practice_page.dart';
import 'interpreter_page.dart';
import 'travel_page.dart';

class TravelVocabularyPage extends StatefulWidget {
  final LearningStore store;
  final VoiceService voice;
  const TravelVocabularyPage({
    super.key,
    required this.store,
    required this.voice,
  });
  @override
  State<TravelVocabularyPage> createState() => _TravelVocabularyState();
}

class _TravelVocabularyState extends State<TravelVocabularyPage> {
  late TravelStore book = TravelStore(widget.store.prefs, legacy: widget.store);
  bool savedOnly = false, reviewOnly = false;
  @override
  void dispose() {
    book.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: book,
    builder: (context, _) {
      final cards = book.cards
          .where(
            (w) =>
                (!savedOnly || w.id.startsWith('saved:')) &&
                (!reviewOnly || book.state(w.id)['review'] == true),
          )
          .toList();
      return Scaffold(
        appBar: AppBar(title: const Text('Travel Vocabulary')),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  CozyHeader(
                    title: 'Your travel wordbook',
                    subtitle:
                        '${travelBasics.length} basics · ${book.saved.length} saved translations',
                    art: 'book',
                  ),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => InterpreterPage(voice: widget.voice),
                        ),
                      );
                      if (mounted) {
                        book.dispose();
                        book = TravelStore(
                          widget.store.prefs,
                          legacy: widget.store,
                        );
                        setState(() {});
                      }
                    },
                    icon: const Icon(Icons.translate),
                    label: const Text('Open interpreter'),
                  ),
                  const Text(
                    'Saved expressions are machine translations you chose to keep. Verify important wording. Learning here is separate from the 28-stage path.',
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilterChip(
                        label: const Text('Saved only'),
                        selected: savedOnly,
                        onSelected: (v) => setState(() => savedOnly = v),
                      ),
                      FilterChip(
                        label: const Text('Needs review'),
                        selected: reviewOnly,
                        onSelected: (v) => setState(() => reviewOnly = v),
                      ),
                    ],
                  ),
                  const CozySection('Practice these expressions'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final entry in [
                        (TravelExerciseType.meaning, 'Meaning quiz'),
                        (TravelExerciseType.listening, 'Korean listening'),
                        (TravelExerciseType.expression, 'Expression practice'),
                      ])
                        OutlinedButton(
                          onPressed: cards.isEmpty
                              ? null
                              : () async {
                                  await widget.voice.stop();
                                  if (!context.mounted) return;
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (_) => TravelPracticePage(
                                        book: book,
                                        voice: widget.voice,
                                        items: cards,
                                        type: entry.$1,
                                      ),
                                    ),
                                  );
                                  if (mounted) setState(() {});
                                },
                          child: Text(entry.$2),
                        ),
                    ],
                  ),
                  if (book.warning != null) Text(book.warning!),
                  if (cards.isEmpty)
                    const CozyEmpty(
                      title: 'No expressions here yet',
                      message: 'Save a translation or choose another filter.',
                      art: 'book',
                    ),
                  for (final word in cards)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(word.ko),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${word.en}\n${book.state(word.id)['learned'] == true ? 'Learned' : 'Learning'}${book.state(word.id)['review'] == true ? ' · Needs review' : ''}${word.id.startsWith('saved:') ? '\nSaved ${book.saved.firstWhere((p) => p.id == word.id).savedAt.toLocal().toString().split(' ').first}' : ''}',
                          ),
                          if (word.id.startsWith('saved:'))
                            const TranslationCredit(),
                        ],
                      ),
                      trailing: KoreanAudioButton(
                        voice: widget.voice,
                        text: word.ko,
                        iconOnly: true,
                        label: 'Listen to ${word.ko}',
                      ),
                      onTap: () => showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        showDragHandle: true,
                        builder: (c) => SafeArea(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  word.ko,
                                  style: Theme.of(c).textTheme.headlineSmall,
                                ),
                                Text(word.en),
                                if (word.id.startsWith('saved:'))
                                  const TranslationCredit(),
                                KoreanAudioButton(
                                  voice: widget.voice,
                                  text: word.ko,
                                ),
                                if (word.example.isNotEmpty &&
                                    word.example != word.ko) ...[
                                  Text(word.example),
                                  Text(word.translation),
                                  KoreanAudioButton(
                                    voice: widget.voice,
                                    text: word.example,
                                    label: 'Listen to sentence',
                                  ),
                                ],
                                FilledButton(
                                  onPressed: () async {
                                    final ok = await book.mark(
                                      word.id,
                                      learned: true,
                                      review: false,
                                    );
                                    if (c.mounted && ok) Navigator.pop(c);
                                    if (c.mounted && !ok) {
                                      ScaffoldMessenger.of(c).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            book.warning ??
                                                'Could not save. Please retry.',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  child: const Text('Mark memorized'),
                                ),
                                OutlinedButton(
                                  onPressed: () async {
                                    final ok = await book.mark(
                                      word.id,
                                      learned: false,
                                      review: true,
                                    );
                                    if (c.mounted && ok) Navigator.pop(c);
                                    if (c.mounted && !ok) {
                                      ScaffoldMessenger.of(c).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            book.warning ??
                                                'Could not save. Please retry.',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  child: const Text('Review later'),
                                ),
                                if (book.warning != null) Text(book.warning!),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) =>
                            HomePage(store: widget.store, voice: widget.voice),
                      ),
                    ),
                    child: const Text('Original category practice'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
