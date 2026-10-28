import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';

import 'package:flutter/material.dart';

import '../learning_store.dart';
import '../voice_service.dart';
import '../voice_navigation.dart';
import '../data/travel_catalog.dart';
import '../widgets/travel_content.dart';
import '../reading/reading_position.dart';
import 'category_pages.dart';
import 'travel_tools_home.dart';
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
import 'quiz_page.dart';
import 'review_page.dart';
import '../data/signs.dart';
export 'deck_page.dart' show SignDeckPage;
export 'card_preview.dart' show showCardPreview;

/// Nested detail routes own their headers; the five roots share one header.
class _TabHeaderObserver extends NavigatorObserver {
  final VoidCallback changed;
  _TabHeaderObserver(this.changed);
  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    WidgetsBinding.instance.addPostFrameCallback((_) => changed());
  }
}

class SignHome extends StatefulWidget {
  final LearningStore store;
  final VoiceService? voice;
  const SignHome({super.key, required this.store, this.voice});
  @override
  State<SignHome> createState() => _SignHomeState();
}

class _SignHomeState extends State<SignHome> with WidgetsBindingObserver {
  int tab = 2;
  final visitedTabs = <int>{2};
  bool continuing = false;
  final collectionFilter = CollectionFilter();
  late final VoiceService voice = widget.voice ?? VoiceService();
  late final localReading = ReadingPositionStore(store.prefs);
  ReadingPositionStore get reading => ReadingScope.of(context) ?? localReading;
  final categoryNavigators = <int, GlobalKey<NavigatorState>>{
    0: GlobalKey<NavigatorState>(),
    1: GlobalKey<NavigatorState>(),
    3: GlobalKey<NavigatorState>(),
  };
  late final categoryObservers = {
    for (final index in categoryNavigators.keys)
      index: VoiceNavigationObserver()..services.add(voice),
  };
  late final headerObservers = {
    for (final index in categoryNavigators.keys)
      index: _TabHeaderObserver(() {
        if (mounted) setState(() {});
      }),
  };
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
    if (widget.voice == null) {
      voice.dispose();
    } else {
      voice.stop();
    }
    localReading.dispose();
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
    setState(() {
      visitedTabs.add(value);
      tab = value;
    });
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
        onTap: () => open(InterpreterPage(voice: voice)),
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
    if (mounted) openStagePractice();
  }

  void openStagePractice() => open(
    TravelPageFrame(
      title: 'Stage practice',
      child: LearningPath(store: path, voice: voice),
    ),
  );

  void openCollection() => open(
    TravelPageFrame(
      title: 'Learning collection',
      child: CollectionPage(
        store: store,
        voice: voice,
        filter: collectionFilter,
        onLearnField: learnField,
        onReview: openReview,
      ),
    ),
  );

  void openDashboard() => open(
    TravelPageFrame(
      title: 'Learning history',
      child: HomeDashboard(
        path: path,
        voice: voice,
        onContinue: continueLearning,
        onVocabulary: openCollection,
        onReview: openReview,
      ),
    ),
  );

  Future<void> learnCategory(
    TravelCategory category, {
    ReadingPosition? resume,
  }) async {
    selectTab(0);
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final navigator = categoryNavigators[0]!.currentState!;
    navigator.popUntil((route) => route.isFirst);
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => CategoryLessonPage(
          categoryId: category.id,
          initialStep: resume?.step ?? 0,
          initialSignId: resume?.signId,
          initialOffset: resume?.offset,
          store: store,
          voice: voice,
        ),
      ),
    );
  }

  Widget categoryTab(int index, ContentArea area) => Navigator(
    key: categoryNavigators[index],
    observers: [categoryObservers[index]!, headerObservers[index]!],
    onGenerateRoute: (_) => MaterialPageRoute<void>(
      builder: (_) => CategoryIndexPage(
        area: area,
        store: store,
        voice: voice,
        showHeader: false,
        extras: [
          if (area == ContentArea.learn)
            OutlinedButton.icon(
              key: const ValueKey('open-stage-practice'),
              onPressed: openStagePractice,
              icon: const Icon(Icons.route_outlined),
              label: const LText('Stage practice'),
            ),
          if (area == ContentArea.vocabulary) ...[
            OutlinedButton.icon(
              onPressed: () =>
                  open(TravelVocabularyPage(store: store, voice: voice)),
              icon: const Icon(Icons.bookmarks_outlined),
              label: const LText('Saved translations & practice'),
            ),
            TextButton(
              key: const ValueKey('open-learning-collection'),
              onPressed: openCollection,
              child: const LText('Learning collection'),
            ),
          ],
          if (area == ContentArea.signs)
            OutlinedButton.icon(
              onPressed: openCollection,
              icon: const Icon(Icons.style_outlined),
              label: const LText('Free practice decks'),
            ),
        ],
      ),
    ),
  );

  Widget retainedTab(int index, Widget child) => Offstage(
    key: ValueKey('tab-$index'),
    offstage: tab != index,
    child: TickerMode(
      enabled: tab == index,
      child: RepaintBoundary(child: child),
    ),
  );

  Widget settings() => MainSettingsView(
    store: store,
    voice: voice,
    onResetStages: resetStages,
    learningActions: [
      NativeAction(
        icon: Icons.history,
        title: 'Learning history',
        subtitle: '',
        onTap: () =>
            open(TravelPageFrame(title: 'Learning history', child: my())),
      ),
      NativeAction(
        icon: Icons.dashboard_outlined,
        title: 'Learning dashboard',
        subtitle: '',
        onTap: openDashboard,
      ),
      NativeAction(
        icon: Icons.route_outlined,
        title: 'Stage practice',
        subtitle: '',
        onTap: openStagePractice,
      ),
      NativeAction(
        icon: Icons.collections_bookmark_outlined,
        title: 'Learning collection',
        subtitle: '',
        onTap: openCollection,
      ),
      NativeAction(
        icon: Icons.replay,
        title: 'Review list and filters',
        subtitle: '',
        onTap: openReview,
      ),
      SavedLessons(store: store, voice: voice),
    ],
  );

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
        if (!didPop && tab != 2) {
          final navigator = categoryNavigators[tab]?.currentState;
          if (navigator?.canPop() ?? false) {
            navigator!.pop();
          } else {
            selectTab(2);
          }
        }
      },
      child: Scaffold(
        backgroundColor: CozyColors.cream,
        appBar: (categoryNavigators[tab]?.currentState?.canPop() ?? false)
            ? null
            : GanpanAppBar(
                context: context,
                backgroundColor: CozyColors.cream,
                title: LText(
                  ['Learn', 'Vocabulary', 'ganpan.', 'Signs', 'Settings'][tab],
                ),
              ),
        body: SafeArea(
          top: false,
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Stack(
                key: const ValueKey('main-tab-body'),
                fit: StackFit.expand,
                children: [
                  if (visitedTabs.contains(0))
                    retainedTab(0, categoryTab(0, ContentArea.learn)),
                  if (visitedTabs.contains(1))
                    retainedTab(1, categoryTab(1, ContentArea.vocabulary)),
                  retainedTab(
                    2,
                    TravelToolsHome(
                      onInterpreter: () => open(InterpreterPage(voice: voice)),
                      reading: reading,
                      onContinue: () {
                        final resume = reading.value;
                        final category = resume == null
                            ? null
                            : travelCatalog.category(resume.categoryId);
                        if (category == null) {
                          selectTab(0);
                        } else {
                          learnCategory(category, resume: resume);
                        }
                      },
                      onSigns: () => selectTab(3),
                      onLearn: () => selectTab(0),
                      onCategory: learnCategory,
                    ),
                  ),
                  if (visitedTabs.contains(3))
                    retainedTab(3, categoryTab(3, ContentArea.signs)),
                  if (visitedTabs.contains(4)) retainedTab(4, settings()),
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
                            'Vocabulary',
                            UiMessages.m478,
                            'Signs',
                            'Settings',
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
                            label: ui(context, 'Vocabulary'),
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
                            icon: const Icon(Icons.photo_library_outlined),
                            selectedIcon: const Icon(
                              Icons.photo_library_rounded,
                            ),
                            label: ui(context, 'Signs'),
                          ),
                          NavigationDestination(
                            icon: const Icon(Icons.settings_outlined),
                            selectedIcon: const Icon(Icons.settings_rounded),
                            label: ui(context, 'Settings'),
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
