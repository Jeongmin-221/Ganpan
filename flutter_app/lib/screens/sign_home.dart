import 'package:flutter/material.dart';

import '../learning_store.dart';
import '../voice_service.dart';
import '../path/curriculum.dart';
import '../path/path_store.dart';
import '../path/learning_path.dart';
import '../path/village_art.dart';
import '../path/stage_lesson.dart';
import 'collection_page.dart';
import 'native_components.dart';
import 'settings_panel.dart';
import 'learning_panels.dart';
import 'travel_page.dart';
import 'voice_page.dart';
import 'emergency_page.dart';
import 'quiz_page.dart';
import '../data/signs.dart';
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
  late final PathStore path;
  LearningStore get store => widget.store;
  @override
  void initState() {
    super.initState();
    path = PathStore(store);
    WidgetsBinding.instance.addObserver(this);
    store.addListener(syncVoice);
    syncVoice();
    path.reconcile();
  }

  void syncVoice() => voice.rate = (store.settings['speed'] as num).toDouble();
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      voice.stop();
      store.save();
      path.save();
    } else if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    store.removeListener(syncVoice);
    voice.stop();
    path.dispose();
    super.dispose();
  }

  void open(Widget page) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
  Widget scroll(String id, List<Widget> children) => SingleChildScrollView(
    key: PageStorageKey('$id-scroll'),
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
  Widget practice() => Column(
    children: [
      SavedLessons(store: store, voice: voice),
      NativeAction(
        icon: Icons.menu_book_outlined,
        title: 'Travel words',
        subtitle: 'Free practice · 26 useful words',
        onTap: () => open(HomePage(store: store, voice: voice)),
      ),
      NativeAction(
        icon: Icons.quiz_outlined,
        title: 'Quiz learned signs',
        subtitle: 'Free practice outside the learning path',
        onTap: () =>
            open(QuizPage(store: store, items: signCards, title: 'Sign quiz')),
      ),
      NativeAction(
        icon: Icons.mic_none_rounded,
        title: 'Recognition comparison',
        subtitle: 'Listen, speak and compare the text',
        onTap: () => open(VoicePage(voice: voice)),
      ),
    ],
  );
  Widget review() {
    final latest = <String, StageAttempt>{};
    for (final a in path.attempts.values) {
      if (a.finished) latest[a.stageId] = a;
    }
    return scroll('review', [
      ReviewPanel(store: store, voice: voice),
      if (latest.values.any((a) => a.missed.isNotEmpty)) ...[
        const SectionTitle('Retry missed stage questions'),
        for (final a in latest.values.where((a) => a.missed.isNotEmpty))
          NativeAction(
            icon: Icons.replay_rounded,
            title: a.stage.name,
            subtitle:
                '${a.missed.length} items to revisit · ${learningFields.firstWhere((f) => f.id == a.stage.fieldId).name}',
            onTap: () async {
              final retry = await path.start(a.stage, retry: true);
              if (mounted && retry != null) {
                open(StageLesson(store: path, attempt: retry, voice: voice));
              }
            },
          ),
      ],
    ]);
  }

  Widget my() => scroll('my', [
    NativeAction(
      icon: Icons.tune_rounded,
      title: 'Settings',
      subtitle: 'Voice, learning preferences & app information',
      onTap: () => open(SettingsPage(store: store, voice: voice)),
    ),
    const SectionTitle('Your learning path'),
    Text(
      '${path.completed.length} / ${curriculum.length} stages complete',
      style: Theme.of(context).textTheme.titleLarge,
    ),
    const SizedBox(height: 12),
    for (final f in learningFields)
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${f.name} · ${stagesFor(f.id).where((s) => path.completed.contains(s.id)).length} / ${stagesFor(f.id).length}',
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value:
                  stagesFor(f.id)
                      .where((s) => path.completed.contains(s.id))
                      .length /
                  stagesFor(f.id).length,
            ),
          ],
        ),
      ),
    Text(
      '${signCards.where((w) => store.isLearned(w.id)).length} signs · ${allCards.where((w) => !w.isSign && store.isLearned(w.id)).length} travel words learned',
    ),
    const Divider(height: 32),
    ProgressPanel(store: store),
    const SectionTitle('More practice'),
    practice(),
    TextButton(
      onPressed: () async {
        final yes = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('Reset stage progress?'),
            content: const Text(
              'Stages and attempts will be reset. Card learning, review records and preferences are retained. A local backup is kept.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Reset stages'),
              ),
            ],
          ),
        );
        if (yes == true) await path.resetConfirmed();
      },
      child: const Text('Reset stage progress'),
    ),
  ]);
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([store, path]),
    builder: (context, _) => PopScope(
      canPop: tab == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && tab != 0) setState(() => tab = 0);
      },
      child: Scaffold(
        backgroundColor: tab == 0 ? villageCream : null,
        appBar: AppBar(
          backgroundColor: tab == 0 ? villageCream : null,
          title: Text(['ganpan.', 'Collection', 'Review', 'My'][tab]),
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
                  LearningPath(store: path, voice: voice),
                  CollectionPage(store: store, voice: voice),
                  review(),
                  my(),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          backgroundColor: villageCream,
          indicatorColor: const Color(0xffdcebf2),
          selectedIndex: tab,
          onDestinationSelected: (v) => setState(() => tab = v),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.route_outlined),
              selectedIcon: Icon(Icons.route_rounded),
              label: 'Learn',
            ),
            NavigationDestination(
              icon: Icon(Icons.collections_bookmark_outlined),
              selectedIcon: Icon(Icons.collections_bookmark_rounded),
              label: 'Collection',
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
