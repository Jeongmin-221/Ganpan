import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';
import '../l10n/content_localization.dart';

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
                (!reviewOnly ||
                    book.state(w.id)[UiMessages.x61e62b213a] == true),
          )
          .toList();
      return Scaffold(
        appBar: GanpanAppBar(
          context: context,
          title: const LText(UiMessages.m451),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  CozyHeader(
                    title: UiMessages.m493,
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
                    label: const LText(UiMessages.m495),
                  ),
                  const LText(UiMessages.m496),
                  Wrap(
                    spacing: 8,
                    children: [
                      FilterChip(
                        label: const LText(UiMessages.m497),
                        selected: savedOnly,
                        onSelected: (v) => setState(() => savedOnly = v),
                      ),
                      FilterChip(
                        label: const LText(UiMessages.m256),
                        selected: reviewOnly,
                        onSelected: (v) => setState(() => reviewOnly = v),
                      ),
                    ],
                  ),
                  const CozySection(UiMessages.m498),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final entry in [
                        (TravelExerciseType.meaning, UiMessages.m499),
                        (TravelExerciseType.listening, UiMessages.m500),
                        (TravelExerciseType.expression, UiMessages.m501),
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
                          child: LText(entry.$2),
                        ),
                    ],
                  ),
                  if (book.warning != null) LText(book.warning!),
                  if (cards.isEmpty)
                    const CozyEmpty(
                      title: UiMessages.m502,
                      message: UiMessages.m503,
                      art: 'book',
                    ),
                  for (final word in cards)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: LText(word.ko),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(wordMeaning(context, word)),
                          LText(
                            book.state(word.id)['learned'] == true
                                ? UiMessages.m257
                                : UiMessages.x1016fcb2b4,
                          ),
                          if (book.state(word.id)[UiMessages.x61e62b213a] ==
                              true)
                            const LText(UiMessages.m256),
                          if (word.id.startsWith('saved:'))
                            LText(
                              'Saved ${book.saved.firstWhere((p) => p.id == word.id).savedAt.toLocal().toString().split(' ').first}',
                            ),
                          if (word.id.startsWith('saved:'))
                            TranslationCredit.forPhrase(
                              book.saved.firstWhere((p) => p.id == word.id),
                            ),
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
                                LText(
                                  word.ko,
                                  style: Theme.of(c).textTheme.headlineSmall,
                                ),
                                LText(
                                  word.en,
                                  raw: word.id.startsWith('saved:'),
                                ),
                                if (word.id.startsWith('saved:'))
                                  TranslationCredit.forPhrase(
                                    book.saved.firstWhere(
                                      (p) => p.id == word.id,
                                    ),
                                  ),
                                KoreanAudioButton(
                                  voice: widget.voice,
                                  text: word.ko,
                                ),
                                if (word.example.isNotEmpty &&
                                    word.example != word.ko) ...[
                                  LText(word.example),
                                  LText(
                                    word.translation,
                                    raw: word.id.startsWith('saved:'),
                                  ),
                                  KoreanAudioButton(
                                    voice: widget.voice,
                                    text: word.example,
                                    label: UiMessages.m242,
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
                                          content: LText(
                                            book.warning ?? UiMessages.m316,
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  child: const LText(UiMessages.m492),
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
                                          content: LText(
                                            book.warning ?? UiMessages.m316,
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                  child: const LText(UiMessages.m506),
                                ),
                                if (book.warning != null) LText(book.warning!),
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
                    child: const LText(UiMessages.m507),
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
