import 'package:flutter/material.dart';

import '../data/decks.dart';
import '../data/signs.dart';
import '../learning_store.dart';
import '../voice_service.dart';
import '../theme/app_theme.dart';
import 'native_components.dart';
import 'settings_panel.dart';
import 'learning_panels.dart';
import 'travel_page.dart';
import 'voice_page.dart';
import 'emergency_page.dart';
import 'photo_lesson.dart';
import 'quiz_page.dart';
export 'deck_page.dart' show SignDeckPage;
export 'card_preview.dart' show showCardPreview;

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

  void syncVoice() => voice.rate = (store.settings['speed'] as num).toDouble();
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      voice.stop();
      store.save();
    } else if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    store.removeListener(syncVoice);
    voice.stop();
    super.dispose();
  }

  void open(Widget page) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
  Widget block(Widget child) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    sliver: SliverToBoxAdapter(child: child),
  );
  Widget scroll(String id, List<Widget> slivers) => CustomScrollView(
    key: PageStorageKey('$id-scroll'),
    slivers: [
      ...slivers,
      const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
    ],
  );
  List<SignDeck> get decks {
    final list = signDecks.skip(1).toList();
    final interests = store.settings['interests'] as List;
    list.sort(
      (a, b) =>
          (interests.any((c) => b.categories.contains(c)) ? 1 : 0) -
          (interests.any((c) => a.categories.contains(c)) ? 1 : 0),
    );
    return list;
  }

  Widget grid(List<SignDeck> list) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    sliver: DeckGrid(decks: list, store: store, voice: voice),
  );
  Widget travel() => NativeAction(
    icon: Icons.menu_book_outlined,
    title: 'Travel words',
    subtitle: '26 useful words for your trip',
    onTap: () => open(HomePage(store: store, voice: voice)),
  );
  Widget home() {
    final review = allCards
        .where((c) => store.isDue(c.id) || store.marks[c.id] == 'review')
        .toList();
    return scroll('home', [
      block(
        Padding(
          padding: const EdgeInsets.only(top: 12, bottom: 12),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 16,
            runSpacing: 4,
            children: [
              Text('Today', style: Theme.of(context).textTheme.titleLarge),
              Text(
                '${store.todayCount} / ${store.settings['goal']} practiced',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
      if (store.warning != null)
        block(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              store.warning!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ),
      block(CurrentLesson(store: store, voice: voice)),
      block(
        SectionTitle(
          'Browse signs',
          trailing: TextButton(
            onPressed: () => setState(() => tab = 1),
            child: const Text('See all'),
          ),
        ),
      ),
      grid(decks),
      block(const SectionTitle('Today’s review')),
      block(
        Material(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 16,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${review.length} ready',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${store.dueCards.length} scheduled for today',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                FilledButton.tonalIcon(
                  onPressed: review.isEmpty
                      ? () => setState(() => tab = 2)
                      : () => open(
                          PhotoLesson(
                            store: store,
                            voice: voice,
                            items: review,
                            title: 'Review',
                            mode: 'review',
                          ),
                        ),
                  icon: const Icon(Icons.refresh, size: 18),
                  label: Text(review.isEmpty ? 'View review' : 'Start review'),
                ),
              ],
            ),
          ),
        ),
      ),
      block(const SizedBox(height: 12)),
      block(travel()),
    ]);
  }

  Widget learn() => scroll('learn', [
    block(
      const Padding(
        padding: EdgeInsets.only(top: 12, bottom: 12),
        child: Text(
          'Sign collections',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
      ),
    ),
    grid(signDecks),
    if (store.unfinished.isNotEmpty || store.unfinishedQuizzes.isNotEmpty) ...[
      block(const SectionTitle('Pick up where you left off')),
      block(SavedLessons(store: store, voice: voice)),
    ],
    block(const SectionTitle('Practice')),
    block(
      NativeAction(
        icon: Icons.quiz_outlined,
        title: 'Quiz learned signs',
        subtitle: 'Check meanings from photos',
        onTap: () =>
            open(QuizPage(store: store, items: signCards, title: 'Sign quiz')),
      ),
    ),
    block(
      NativeAction(
        icon: Icons.mic_none_rounded,
        title: 'Recognition comparison',
        subtitle: 'Listen, speak and compare the text',
        onTap: () => open(VoicePage(voice: voice)),
      ),
    ),
    block(const Divider()),
    block(travel()),
  ]);
  Widget my() => scroll('my', [
    block(
      NativeAction(
        icon: Icons.tune_rounded,
        title: 'Settings',
        subtitle: 'Voice, learning preferences & app information',
        onTap: () => open(SettingsPage(store: store, voice: voice)),
      ),
    ),
    block(const Divider()),
    block(ProgressPanel(store: store)),
  ]);
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => PopScope(
      canPop: tab == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && tab != 0) setState(() => tab = 0);
      },
      child: Scaffold(
        appBar: AppBar(
          title: tab == 0
              ? const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: blue,
                      child: Text(
                        '간',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'ganpan.',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                )
              : Text(['Home', 'Learn', 'Review', 'My'][tab]),
          actions: [
            if (tab == 0)
              IconButton(
                tooltip: 'My learning',
                onPressed: () => setState(() => tab = 3),
                icon: const Icon(Icons.account_circle_outlined),
              ),
            IconButton(
              tooltip: 'Emergency help',
              onPressed: () => open(EmergencyPage(voice: voice)),
              icon: const Icon(Icons.sos_rounded, color: Color(0xffb74036)),
            ),
          ],
        ),
        body: SafeArea(
          top: false,
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: IndexedStack(
                index: tab,
                children: [
                  home(),
                  learn(),
                  scroll('review', [
                    block(ReviewPanel(store: store, voice: voice)),
                  ]),
                  my(),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (value) {
            if (value != tab) setState(() => tab = value);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_stories_outlined),
              selectedIcon: Icon(Icons.auto_stories_rounded),
              label: 'Learn',
            ),
            NavigationDestination(
              icon: Icon(Icons.style_outlined),
              selectedIcon: Icon(Icons.style_rounded),
              label: 'Review',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'My',
            ),
          ],
        ),
      ),
    ),
  );
}
