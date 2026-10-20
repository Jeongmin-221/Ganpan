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
    appBar: AppBar(title: const Text('Travel words')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'A little extra for your trip.',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            const Text(
              'Useful words beyond the signs. Your progress is saved separately for each card.',
            ),
            const SizedBox(height: 20),
            ...List.generate(categories.length, (i) {
              final category = categories[i];
              final cards = words.where((c) => c.category == category).toList();
              return Card(
                child: ListTile(
                  minVerticalPadding: 16,
                  leading: Icon(
                    categoryIcons[i],
                    color: const Color(0xff2878c8),
                  ),
                  title: Text(category),
                  subtitle: Text('${cards.length} words'),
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
              label: const Text('Quiz learned travel words'),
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
    title: items.isEmpty ? 'Travel words' : items.first.category,
  );
}
