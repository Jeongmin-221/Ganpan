import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';

import 'package:flutter/material.dart';

import '../content.dart';
import '../learning_store.dart';
import '../voice_service.dart';
import 'photo_lesson.dart';
import 'quiz_page.dart';

const categoryIcons = [
  Icons.restaurant_outlined,
  Icons.train_outlined,
  Icons.hotel_outlined,
  Icons.shopping_bag_outlined,
  Icons.explore_outlined,
  Icons.waving_hand_outlined,
];

class HomePage extends StatelessWidget {
  final LearningStore store;
  final VoiceService? voice;
  const HomePage({super.key, required this.store, this.voice});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: GanpanAppBar(context: context, title: const LText(UiMessages.m479)),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const LText(
              UiMessages.m480,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            ...List.generate(categories.length, (i) {
              final category = categories[i];
              final cards = words.where((c) => c.category == category).toList();
              return Column(
                children: [
                  ListTile(
                    minVerticalPadding: 16,
                    leading: Icon(
                      categoryIcons[i],
                      color: const Color(0xff2878c8),
                    ),
                    title: LText(category),
                    subtitle: LText('${cards.length} words'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => LessonPage(
                          store: store,
                          voice: voice ?? VoiceService(),
                          items: cards,
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1),
                ],
              );
            }),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => QuizPage(store: store, items: words),
                ),
              ),
              icon: const Icon(Icons.quiz_outlined),
              label: const LText(UiMessages.m481),
            ),
          ],
        ),
      ),
    ),
  );
}

class LessonPage extends StatelessWidget {
  final LearningStore store;
  final VoiceService voice;
  final List<Word> items;
  const LessonPage({
    super.key,
    required this.store,
    required this.voice,
    required this.items,
  });
  @override
  Widget build(BuildContext context) => PhotoLesson(
    store: store,
    voice: voice,
    items: items,
    title: items.isEmpty ? UiMessages.m479 : items.first.category,
  );
}
