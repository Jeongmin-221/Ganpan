import 'package:flutter/material.dart';

import '../learning_store.dart';
import '../voice_service.dart';
import '../voice_navigation.dart';
import '../path/curriculum.dart';
import '../path/path_store.dart';
import '../path/learning_path.dart';
import '../path/village_art.dart';
import '../path/dashboard_facts.dart';
import '../theme/cozy_tokens.dart';
import '../widgets/cozy_widgets.dart';
import 'home_dashboard.dart';
import '../path/stage_lesson.dart';
import 'collection_page.dart';
import 'native_components.dart';
import 'settings_panel.dart';
import 'learning_panels.dart';
import 'travel_vocabulary_page.dart';
import 'interpreter_page.dart';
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
  bool continuing = false;
  final collectionFilter = CollectionFilter();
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Navigator.of(context).widget.observers.contains(voiceNavigation)) {
      voiceNavigation.services.add(voice);
    }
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
    voiceNavigation.services.remove(voice);
    voice.dispose();
    path.dispose();
    collectionFilter.dispose();
    super.dispose();
  }

  void open(Widget page) {
    voice.stop();
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
  }

  void selectTab(int value) {
    voice.stop();
    setState(() => tab = value);
  }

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
        icon: Icons.translate_rounded,
        title: 'Interpreter',
        subtitle: 'Korean ↔ English · Android on-device',
        onTap: () => open(InterpreterPage(voice: voice)),
      ),
      NativeAction(
        icon: Icons.menu_book_outlined,
        title: 'Travel Vocabulary',
        subtitle: '30 basics and your saved expressions',
        onTap: () => open(TravelVocabularyPage(store: store, voice: voice)),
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

  Future<void> continueLearning() async {
    if (continuing) return;
    continuing = true;
    await voice.stop();
    final facts = DashboardFacts(path);
    final previous = path.attempts[path.active[facts.current.id]];
    final a = await path.start(
      facts.current,
      retry: facts.fieldComplete || previous?.finished == true,
    );
    if (!mounted) return;
    if (a != null) {
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => StageLesson(store: path, attempt: a, voice: voice),
        ),
      );
    }
    continuing = false;
  }

  Future<void> learnField(String id) async {
    await path.selectField(id);
    if (mounted) selectTab(1);
  }

  Future<void> resetStages() async {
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
  }

  Widget my() => scroll('my', [
    const CozyHeader(
      eyebrow: 'MY GANPAN',
      title: 'Your Korean journey',
      subtitle: 'Little steps. Real discoveries. Saved on this device.',
      art: 'award',
    ),
    CozySurface(
      tint: CozyColors.mint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${path.completed.length} / ${curriculum.length} stages complete',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: path.completed.length / curriculum.length,
          ),
          const SizedBox(height: 10),
          Text(
            '${signCards.where((w) => store.isLearned(w.id)).length} signs · ${allCards.where((w) => !w.isSign && store.isLearned(w.id)).length} travel words learned',
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => open(SettingsPage(store: store, voice: voice)),
            icon: const Icon(Icons.tune_rounded),
            label: const Text('Settings'),
          ),
        ],
      ),
    ),
    const CozySection('Your learning path'),
    CozySurface(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      child: Column(
        children: [
          for (final f in learningFields)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                children: [
                  VillageScene(fieldId: f.id, size: 42),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          f.name,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 5),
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
                  const SizedBox(width: 10),
                  Text(
                    '${stagesFor(f.id).where((s) => path.completed.contains(s.id)).length}/${stagesFor(f.id).length}',
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ],
              ),
            ),
        ],
      ),
    ),
    const SizedBox(height: 10),
    ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: const Text('Completed stages'),
      subtitle: Text('${path.completed.length} milestones'),
      children: [
        if (path.completed.isEmpty)
          const CozyEmpty(
            title: 'Your first milestone is ahead',
            message: 'Pass a stage to see it in your journey.',
            art: 'award',
          ),
        for (final s in curriculum.where((s) => path.completed.contains(s.id)))
          ListTile(
            leading: const Icon(
              Icons.verified_rounded,
              color: Color(0xff5d9d84),
            ),
            title: Text(s.name),
            subtitle: Text(
              learningFields.firstWhere((f) => f.id == s.fieldId).name,
            ),
          ),
      ],
    ),
    ProgressPanel(store: store),
    const CozySection('Your toolkit'),
    CozySurface(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      child: practice(),
    ),
    const CozySection('On this device'),
    const ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.info_outline_rounded),
      title: Text('About Ganpan'),
      subtitle: Text(
        'AI sign examples · Local learning records · No account or cloud sync',
      ),
    ),
    TextButton(
      onPressed: resetStages,
      child: const Text('Reset stage progress'),
    ),
  ]);
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([store, path]),
    builder: (context, _) => PopScope(
      canPop: tab == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && tab != 0) selectTab(0);
      },
      child: Scaffold(
        backgroundColor: CozyColors.cream,
        appBar: AppBar(
          backgroundColor: CozyColors.cream,
          title: Text(['ganpan.', 'Learn', 'Collection', 'Review', 'My'][tab]),
          actions: [
            if (tab == 0)
              IconButton(
                tooltip: 'My learning',
                onPressed: () => selectTab(4),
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
                  HomeDashboard(
                    path: path,
                    voice: voice,
                    onContinue: continueLearning,
                    onVocabulary: () {
                      collectionFilter.select(path.fieldId, onlyLearned: true);
                      selectTab(2);
                    },
                    onReview: () => selectTab(3),
                  ),
                  LearningPath(store: path, voice: voice),
                  CollectionPage(
                    store: store,
                    voice: voice,
                    filter: collectionFilter,
                    onLearnField: learnField,
                  ),
                  review(),
                  my(),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: LayoutBuilder(
          builder: (c, constraints) {
            final large = MediaQuery.textScalerOf(c).scale(1) > 1.4;
            return ColoredBox(
              color: CozyColors.cream,
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (large)
                        Text(
                          ['Home', 'Learn', 'Collection', 'Review', 'My'][tab],
                          style: Theme.of(c).textTheme.labelLarge,
                        ),
                      NavigationBar(
                        selectedIndex: tab,
                        onDestinationSelected: selectTab,
                        labelBehavior: large
                            ? NavigationDestinationLabelBehavior.alwaysHide
                            : NavigationDestinationLabelBehavior.alwaysShow,
                        height: large ? 64 : 72,
                        destinations: const [
                          NavigationDestination(
                            icon: Icon(Icons.home_outlined),
                            selectedIcon: Icon(Icons.home_rounded),
                            label: 'Home',
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.route_outlined),
                            selectedIcon: Icon(Icons.route_rounded),
                            label: 'Learn',
                          ),
                          NavigationDestination(
                            icon: Icon(Icons.collections_bookmark_outlined),
                            selectedIcon: Icon(
                              Icons.collections_bookmark_rounded,
                            ),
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
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );
}
