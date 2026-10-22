import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';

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
import 'review_page.dart';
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
  int tab = 2;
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

  void syncVoice() {
    voice.rate = (store.settings['speed'] as num).toDouble();
    voice.volume = (store.settings['volume'] as num).toDouble();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      voice.handleAppLifecycleState(state);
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
    FocusManager.instance.primaryFocus?.unfocus();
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
        title: UiMessages.m317,
        subtitle: UiMessages.m450,
        onTap: () => selectTab(3),
      ),
      NativeAction(
        icon: Icons.menu_book_outlined,
        title: UiMessages.m451,
        subtitle: UiMessages.m452,
        onTap: () => open(TravelVocabularyPage(store: store, voice: voice)),
      ),
      NativeAction(
        icon: Icons.quiz_outlined,
        title: UiMessages.m267,
        subtitle: UiMessages.m453,
        onTap: () => open(
          QuizPage(store: store, items: signCards, title: UiMessages.m266),
        ),
      ),
      NativeAction(
        icon: Icons.mic_none_rounded,
        title: UiMessages.m454,
        subtitle: UiMessages.m455,
        onTap: () => open(VoicePage(voice: voice)),
      ),
    ],
  );
  void openReview() => open(ReviewPage(store: store, path: path, voice: voice));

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
    if (mounted) selectTab(0);
  }

  Future<void> resetStages() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const LText(UiMessages.m458),
        content: const LText(UiMessages.m459),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const LText(UiMessages.m269),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const LText(UiMessages.m460),
          ),
        ],
      ),
    );
    if (yes == true) await path.resetConfirmed();
  }

  Widget my() => scroll('my', [
    const CozyHeader(
      eyebrow: UiMessages.m461,
      title: UiMessages.m462,
      subtitle: UiMessages.m463,
      art: 'award',
    ),
    CozySurface(
      tint: CozyColors.mint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LText(
            '${path.completed.length} / ${curriculum.length} stages complete',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: path.completed.length / curriculum.length,
          ),
          const SizedBox(height: 10),
          LText(
            '${signCards.where((w) => store.isLearned(w.id)).length} signs · ${allCards.where((w) => !w.isSign && store.isLearned(w.id)).length} travel words learned',
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => open(
              SettingsPage(
                store: store,
                voice: voice,
                onResetStages: resetStages,
              ),
            ),
            icon: const Icon(Icons.tune_rounded),
            label: const LText(UiMessages.m424),
          ),
        ],
      ),
    ),
    const CozySection(UiMessages.myLearning),
    const CozySection(UiMessages.m466),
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
                        LText(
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
                  LText(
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
      title: const LText(UiMessages.m467),
      subtitle: LText('${path.completed.length} milestones'),
      children: [
        if (path.completed.isEmpty)
          const CozyEmpty(
            title: UiMessages.m468,
            message: UiMessages.m469,
            art: 'award',
          ),
        for (final s in curriculum.where((s) => path.completed.contains(s.id)))
          ListTile(
            leading: const Icon(
              Icons.verified_rounded,
              color: Color(0xff5d9d84),
            ),
            title: LText(s.name),
            subtitle: LText(
              learningFields.firstWhere((f) => f.id == s.fieldId).name,
            ),
          ),
      ],
    ),
    ProgressPanel(store: store),
    const CozySection(UiMessages.m470),
    CozySurface(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      child: practice(),
    ),
    const SizedBox(height: 16),
    SettingsPanel(
      store: store,
      voice: voice,
      onResetStages: resetStages,
      showHeader: false,
    ),
  ]);
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([store, path]),
    builder: (context, _) => PopScope(
      canPop: tab == 2,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && tab != 2) selectTab(2);
      },
      child: Scaffold(
        backgroundColor: CozyColors.cream,
        appBar: GanpanAppBar(
          context: context,
          backgroundColor: CozyColors.cream,
          title: LText(
            [
              UiMessages.m474,
              UiMessages.m475,
              'ganpan.',
              UiMessages.m317,
              UiMessages.m476,
            ][tab],
          ),
          actions: [
            if (tab == 2)
              IconButton(
                tooltip: ui(context, UiMessages.m477),
                onPressed: () => selectTab(4),
                icon: const Icon(Icons.account_circle_outlined),
              ),
            IconButton(
              tooltip: ui(context, UiMessages.m273),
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
                  CollectionPage(
                    store: store,
                    voice: voice,
                    filter: collectionFilter,
                    onLearnField: learnField,
                    onReview: openReview,
                  ),
                  HomeDashboard(
                    path: path,
                    voice: voice,
                    onContinue: continueLearning,
                    onVocabulary: () {
                      collectionFilter.select(path.fieldId, onlyLearned: true);
                      selectTab(1);
                    },
                    onReview: openReview,
                  ),
                  InterpreterPage(
                    voice: voice,
                    embedded: true,
                    active: tab == 3,
                  ),
                  my(),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: LayoutBuilder(
          builder: (c, constraints) {
            final large =
                MediaQuery.textScalerOf(c).scale(1) > 1.4 ||
                constraints.maxWidth < 360;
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
                        LText(
                          [
                            UiMessages.m474,
                            UiMessages.m475,
                            UiMessages.m478,
                            UiMessages.m317,
                            UiMessages.m476,
                          ][tab],
                          style: Theme.of(c).textTheme.labelLarge,
                        ),
                      NavigationBar(
                        selectedIndex: tab,
                        onDestinationSelected: selectTab,
                        labelBehavior: large
                            ? NavigationDestinationLabelBehavior.alwaysHide
                            : NavigationDestinationLabelBehavior.alwaysShow,
                        height: large ? 64 : 72,
                        destinations: [
                          NavigationDestination(
                            icon: const Icon(Icons.route_outlined),
                            selectedIcon: const Icon(Icons.route_rounded),
                            label: ui(context, UiMessages.m474),
                          ),
                          NavigationDestination(
                            icon: const Icon(
                              Icons.collections_bookmark_outlined,
                            ),
                            selectedIcon: const Icon(
                              Icons.collections_bookmark_rounded,
                            ),
                            label: ui(context, UiMessages.m475),
                          ),
                          NavigationDestination(
                            icon: AnimatedContainer(
                              duration: Duration(
                                milliseconds: MediaQuery.disableAnimationsOf(c)
                                    ? 0
                                    : 180,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: CozyColors.blue.withValues(
                                  alpha: tab == 2 ? .2 : .09,
                                ),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                tab == 2
                                    ? Icons.home_rounded
                                    : Icons.home_outlined,
                                color: CozyColors.blue,
                              ),
                            ),
                            label: ui(context, UiMessages.m478),
                          ),
                          NavigationDestination(
                            icon: const Icon(Icons.translate_outlined),
                            selectedIcon: const Icon(Icons.translate_rounded),
                            label: ui(context, UiMessages.m317),
                          ),
                          NavigationDestination(
                            icon: const Icon(Icons.person_outline_rounded),
                            selectedIcon: const Icon(Icons.person_rounded),
                            label: ui(context, UiMessages.m476),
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
