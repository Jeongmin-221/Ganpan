import 'package:flutter/material.dart';

import '../content.dart';
import '../data/decks.dart';
import '../data/signs.dart';
import '../learning_store.dart';
import '../voice_service.dart';
import '../widgets/sign_photo.dart';
import 'travel_page.dart';
import 'settings_panel.dart';
import 'voice_page.dart';
import 'emergency_page.dart';
import 'photo_lesson.dart';
import 'quiz_page.dart';
import 'learning_panels.dart';

const navy = Color(0xff17324d);
const accent = Color(0xff2878c8);

class SignHome extends StatefulWidget {
  final LearningStore store;
  const SignHome({super.key, required this.store});
  @override
  State<SignHome> createState() => _SignHomeState();
}

class _SignHomeState extends State<SignHome> with WidgetsBindingObserver {
  int tab = 0;
  final voice = VoiceService();
  LearningStore get store => widget.store;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    store.addListener(syncVoice);
    syncVoice();
  }

  void syncVoice() {
    voice.rate = (store.settings['speed'] as num).toDouble();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      voice.stop();
      store.save();
    } else if (mounted) {
      setState(() {});
    }
  }

  void open(Widget page) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    store.removeListener(syncVoice);
    voice.stop();
    super.dispose();
  }

  Widget section(String text) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 12),
    child: Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 18,
        color: navy,
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Emergency help',
            onPressed: () => open(EmergencyPage(voice: voice)),
            icon: const Icon(Icons.sos_rounded, color: Color(0xffbd4238)),
          ),
        ],
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 15,
              backgroundColor: accent,
              child: Text(
                '간',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(width: 8),
            Flexible(
              child: Text(
                'ganpan.',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.style_outlined),
            label: 'Review',
          ),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Progress'),
          NavigationDestination(
            icon: Icon(Icons.tune_outlined),
            label: 'Settings',
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              if (store.warning != null) Text(store.warning!),
              if (tab == 0) ...[
                if (store.settings['onboarded'] != true)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Welcome, explorer',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Tap a sign to reveal its meaning. Swipe right if you know it, or left to review. Buttons work too. Undo is available for 5 seconds.',
                          ),
                          TextButton(
                            onPressed: () =>
                                store.setSetting('onboarded', true),
                            child: const Text('Got it'),
                          ),
                        ],
                      ),
                    ),
                  ),
                const Text(
                  'A LITTLE CORNER OF KOREA',
                  style: TextStyle(
                    color: accent,
                    fontSize: 10,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Korean, around you.',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: navy,
                  ),
                ),
                const SizedBox(height: 20),
                if (store.unfinished.isNotEmpty) ...[
                  ...store.unfinished
                      .take(3)
                      .map(
                        (s) => Card(
                          child: ListTile(
                            leading: const Icon(Icons.play_circle_outline),
                            title: const Text('Continue learning'),
                            subtitle: Text(
                              '${s.title} · ${s.index} / ${s.ids.length} complete',
                            ),
                            onTap: () => open(
                              PhotoLesson(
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
                  const SizedBox(height: 12),
                ],
                ...store.unfinishedQuizzes
                    .take(2)
                    .map(
                      (q) => Card(
                        child: ListTile(
                          leading: const Icon(Icons.quiz_outlined),
                          title: const Text('Continue quiz'),
                          subtitle: Text(
                            '${q.title} · question ${q.index + 1} / ${q.ids.length}',
                          ),
                          onTap: () => open(
                            QuizPage(
                              store: store,
                              items: const [],
                              sessionId: q.id,
                              title: q.title,
                            ),
                          ),
                        ),
                      ),
                    ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.today_outlined),
                    title: Text(
                      '${store.todayCount} / ${store.settings['goal']} cards today',
                    ),
                    subtitle: Text(
                      '${store.dueCards.length} due for review · ${store.known} marked as known',
                    ),
                  ),
                ),
                ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: ColoredBox(
                    color: navy,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SignPhoto(card: signCards.first, height: 190),
                        Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'TODAY’S LESSON',
                                style: TextStyle(
                                  color: Color(0xffc4d6e5),
                                  fontSize: 10,
                                  letterSpacing: 1.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Your first day in Korea',
                                style: TextStyle(
                                  fontSize: 23,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                '10 everyday signs · about 3 min',
                                style: TextStyle(color: Color(0xffc4d6e5)),
                              ),
                              const SizedBox(height: 16),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: navy,
                                  minimumSize: const Size(double.infinity, 50),
                                ),
                                onPressed: () => open(
                                  PhotoLesson(
                                    store: store,
                                    voice: voice,
                                    items: signCards,
                                  ),
                                ),
                                child: const Text('Start learning'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.refresh, color: accent),
                    title: const Text('A little refresher?'),
                    subtitle: Text(
                      '${signCards.where((c) => store.marks[c.id] == 'review' || store.isDue(c.id)).length} signs to revisit',
                    ),
                    trailing: TextButton(
                      onPressed: () => setState(() => tab = 1),
                      child: const Text('Review now'),
                    ),
                  ),
                ),
                section('Explore your everyday'),
                SizedBox(
                  height: 268 * MediaQuery.textScalerOf(context).scale(1),
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: signDecks.length - 1,
                    separatorBuilder: (_, _) => const SizedBox(width: 12),
                    itemBuilder: (context, i) {
                      final sorted = signDecks.skip(1).toList()
                        ..sort((a, b) {
                          final selected = store.settings['interests'] as List;
                          return (selected.any((c) => b.categories.contains(c))
                                  ? 1
                                  : 0) -
                              (selected.any((c) => a.categories.contains(c))
                                  ? 1
                                  : 0);
                        });
                      final d = sorted[i];
                      return SizedBox(
                        width: 172,
                        child: Card(
                          margin: EdgeInsets.zero,
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                            onTap: () => open(
                              SignDeckPage(store: store, voice: voice, deck: d),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SignPhoto(
                                  card: d.cards.first,
                                  height: 118,
                                  label: false,
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        d.subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          color: accent,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        d.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${d.cards.length} signs',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Colors.blueGrey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                section('Practice & travel'),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.quiz_outlined, color: accent),
                    title: const Text('Quiz learned signs'),
                    subtitle: const Text('Recognize meanings from sign photos'),
                    onTap: () => open(
                      QuizPage(
                        store: store,
                        items: signCards,
                        title: 'Sign quiz',
                      ),
                    ),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.mic_none, color: accent),
                    title: const Text('Recognition comparison'),
                    subtitle: const Text('Listen, speak, compare the text'),
                    onTap: () => open(VoicePage(voice: voice)),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.menu_book_outlined,
                      color: accent,
                    ),
                    title: const Text('Travel words & practice'),
                    subtitle: const Text('26 words · quizzes · pronunciation'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => open(HomePage(store: store, voice: voice)),
                  ),
                ),
              ],
              if (tab == 1) ReviewPanel(store: store, voice: voice),
              if (tab == 2) ProgressPanel(store: store),
              if (tab == 3) SettingsPanel(store: store, voice: voice),
            ],
          ),
        ),
      ),
    ),
  );
}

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
      appBar: AppBar(title: const Text('Explore a lesson')),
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
            child: Text('Start ${deck.cards.length}-card lesson'),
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
                  child: SignPhoto(card: deck.cards.first, height: 230),
                ),
              const SizedBox(height: 20),
              Text(
                deck.subtitle.toUpperCase(),
                style: const TextStyle(
                  color: accent,
                  fontSize: 11,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                deck.name,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: navy,
                ),
              ),
              const SizedBox(height: 12),
              Text(deck.description),
              const SizedBox(height: 16),
              Text('${deck.cards.length} signs · offline examples'),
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
                      Text('$count / ${deck.cards.length} marked as known'),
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
              const Text(
                'Words you’ll recognize',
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
                            title: 'Sign quiz',
                          ),
                        ),
                      )
                    : null,
                icon: const Icon(Icons.quiz_outlined),
                label: const Text('Quiz learned signs'),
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
                  title: Text(c.ko),
                  subtitle: Text(c.en),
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

Future<void> showCardPreview(
  BuildContext context,
  Word card,
  VoiceService voice,
) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (card.isSign) SignPhoto(card: card),
            const SizedBox(height: 16),
            Text(
              '${card.ko} · ${card.en}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            Text(card.note),
            const SizedBox(height: 12),
            Text(card.example),
            Text(card.translation),
            TextButton(
              onPressed: () => voice.say(card.ko),
              child: const Text('Listen'),
            ),
          ],
        ),
      ),
    ),
  );
  await voice.stop();
}
