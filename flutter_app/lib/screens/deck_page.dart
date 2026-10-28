import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';
import '../l10n/content_localization.dart';

import 'package:flutter/material.dart';

import '../data/decks.dart';
import '../learning_store.dart';
import '../voice_service.dart';
import '../widgets/sign_photo.dart';
import '../theme/app_theme.dart';
import 'photo_lesson.dart';
import 'quiz_page.dart';
import 'card_preview.dart';

class SignDeckPage extends StatelessWidget {
  final LearningStore store;
  final VoiceService voice;
  final SignDeck deck;
  const SignDeckPage({
    super.key,
    required this.store,
    required this.voice,
    required this.deck,
  });
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => buildDeck(context),
  );
  Widget buildDeck(BuildContext context) {
    return Scaffold(
      appBar: GanpanAppBar(context: context, title: LText(deck.subtitle)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: FilledButton(
            onPressed: deck.cards.isEmpty
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => PhotoLesson(
                        store: store,
                        voice: voice,
                        items: deck.cards,
                        title: deck.name,
                      ),
                    ),
                  ),
            child: LText('Start ${deck.cards.length}-card lesson'),
          ),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (deck.cards.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: SignPhoto(card: deck.cards.first, height: 190),
                ),
              const SizedBox(height: 20),
              LText(
                ui(context, deck.subtitle).toUpperCase(),
                style: const TextStyle(
                  color: blue,
                  fontSize: 11,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 10),
              LText(
                deck.name,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              const SizedBox(height: 12),
              LText(deck.description),
              const SizedBox(height: 16),
              LText('${deck.cards.length} signs · offline examples'),
              const SizedBox(height: 12),
              ListenableBuilder(
                listenable: store,
                builder: (_, _) {
                  final count = deck.cards
                      .where((c) => store.marks[c.id] == 'known')
                      .length;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LText('$count / ${deck.cards.length} marked as known'),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: deck.cards.isEmpty
                            ? 0
                            : count / deck.cards.length,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),
              const LText(
                UiMessages.m265,
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
              ),
              OutlinedButton.icon(
                onPressed: deck.cards.any((c) => store.isLearned(c.id))
                    ? () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => QuizPage(
                            store: store,
                            items: deck.cards,
                            title: UiMessages.m266,
                          ),
                        ),
                      )
                    : null,
                icon: const Icon(Icons.quiz_outlined),
                label: const LText(UiMessages.m267),
              ),
              ...deck.cards.map(
                (c) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: SizedBox(
                    width: 52,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SignPhoto(card: c, height: 52, label: false),
                    ),
                  ),
                  title: LText(c.ko),
                  subtitle: Text(wordMeaning(context, c)),
                  onTap: () => showCardPreview(context, c, voice),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
