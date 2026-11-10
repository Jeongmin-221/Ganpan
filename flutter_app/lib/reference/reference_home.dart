import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/travel_catalog.dart';
import '../learning_store.dart';
import '../l10n/localization.dart';
import '../l10n/content_localization.dart';
import '../reading/reading_position.dart';
import '../voice_navigation.dart';
import '../voice_service.dart';
import '../widgets/emergency_access.dart';
import '../widgets/route_entry_boundary.dart';
import '../theme/category_theme.dart';
import 'reference_catalog.dart';
import 'reference_lesson.dart';
import 'reference_lesson_grid.dart';
import 'reference_settings.dart';
import 'reference_tools.dart';
import 'reference_widgets.dart';

/// Main five-tab shell. Native stores remain the source of learning records.
class ReferenceHome extends StatefulWidget {
  final LearningStore store;
  final VoiceService voice;
  const ReferenceHome({super.key, required this.store, required this.voice});
  @override
  State<ReferenceHome> createState() => _ReferenceHomeState();
}

class _ReferenceHomeState extends State<ReferenceHome>
    with WidgetsBindingObserver {
  int tab = 2;
  int savedRequest = 0;
  bool opening = false;
  final learnKey = GlobalKey<ReferenceLearnState>();
  late final fallbackReading = ReadingPositionStore(widget.store.prefs);
  ReadingPositionStore get reading =>
      ReadingScope.of(context) ?? fallbackReading;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.store.addListener(syncVoice);
    syncVoice();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    voiceNavigation.services.add(widget.voice);
  }

  void syncVoice() {
    widget.voice.rate = (widget.store.settings['speed'] as num).toDouble();
    widget.voice.volume = (widget.store.settings['volume'] as num).toDouble();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      widget.voice.handleAppLifecycleState(state);
      widget.store.save();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.store.removeListener(syncVoice);
    voiceNavigation.services.remove(widget.voice);
    fallbackReading.dispose();
    super.dispose();
  }

  void select(int value) {
    widget.voice.stop();
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => tab = value);
  }

  Future<void> open(Widget page) async {
    if (opening) return;
    opening = true;
    Future<void>? pushed;
    try {
      await widget.voice.stop();
      if (!mounted) return;
      if (page is ReferenceLessonGrid) {
        CategoryThemeScope.read(context)?.select(page.category.id);
        learnKey.currentState?.move(R.index(page.category));
      }
      pushed = Navigator.push<void>(
        context,
        MaterialPageRoute<void>(builder: (_) => page),
      );
    } finally {
      opening = false;
    }
    await pushed;
  }

  /// Opens the category's card grid. Continuing or opening a sign's card
  /// also opens that card on top, so Back always returns to the grid.
  void lesson(
    TravelCategory c, {
    ReadingPosition? resume,
    String? signId,
    bool detail = true,
  }) {
    final entryPoint = NavigationInputScope.capture(context);
    final home = ModalRoute.of(context);
    Navigator.of(context).popUntil((route) => route == home || route.isFirst);
    select(0);
    CategoryThemeScope.read(context)?.select(c.id);
    learnKey.currentState?.move(R.index(c));
    open(
      ReferenceLessonGrid(
        category: c,
        store: widget.store,
        voice: widget.voice,
        reading: reading,
        resume: detail
            ? () => ReferenceLesson(
                category: c,
                store: widget.store,
                voice: widget.voice,
                reading: reading,
                initialStep: signId == null ? resume?.step ?? 0 : 0,
                initialSignId: signId,
                initialOffset: resume?.offset ?? 0,
                entryPoint: entryPoint,
              )
            : null,
      ),
    );
  }

  void translator() => open(
    ReferenceTranslator(
      store: widget.store,
      voice: widget.voice,
      onShowSaved: () {
        if (!mounted) return;
        // Snackbars can outlive the translator route after Back is pressed.
        final home = ModalRoute.of(context);
        Navigator.of(context)
            .popUntil((route) => route == home || route.isFirst);
        setState(() {
          tab = 1;
          savedRequest++;
        });
      },
    ),
  );
  void camera() => open(
    ReferenceCamera(
      onSigns: () {
        Navigator.pop(context);
        select(3);
      },
      onTranslate: () {
        Navigator.pop(context);
        translator();
      },
    ),
  );
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.store, reading]),
    builder: (context, _) => PopScope(
      canPop: tab == 2,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) select(2);
      },
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: RViewport(
            child: Column(
              children: [
                if (tab == 2)
                  RHeader('Home', trailing: const LanguageMenu(home: true))
                else
                  RHeader(['Learn', 'Words', 'Home', 'Signs', 'Settings'][tab]),
                Expanded(
                  child: IndexedStack(
                    index: tab,
                    children: [
                      ReferenceLearn(
                        key: learnKey,
                        initialCategory: R.index(
                          CategoryThemeScope.read(context)?.visual.category ??
                              travelCategories.first,
                        ),
                        reading: reading,
                        onStart: (c) => lesson(c, detail: false),
                      ),
                      ReferenceWords(
                        store: widget.store,
                        voice: widget.voice,
                        onTranslate: translator,
                        onLearn: () => select(0),
                        openSavedRequest: savedRequest,
                      ),
                      _HomeBody(
                        store: widget.store,
                        reading: reading,
                        onLearn: () => select(0),
                        onContinue: () {
                          final category = homeCategory(reading);
                          if (category == null) {
                            select(0);
                            return;
                          }
                          lesson(
                            category,
                            resume: reading.forCategory(category.id),
                          );
                        },
                        onReview: () => select(1),
                        onTranslate: translator,
                        onScan: camera,
                      ),
                      ReferenceSigns(
                        store: widget.store,
                        voice: widget.voice,
                        onLearn: lesson,
                      ),
                      ReferenceSettings(
                        store: widget.store,
                        voice: widget.voice,
                      ),
                    ],
                  ),
                ),
                _MainNav(selected: tab, onSelect: select),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// The category Home offers to continue. Once a category's cards are all
/// collected, Home moves on to the next category that is not finished yet.
TravelCategory? homeCategory(ReadingPositionStore reading) {
  final study = reading.integrated;
  final current = travelCatalog.category(
    study.lastCategory ?? reading.value?.categoryId ?? '',
  );
  if (current == null) return null;
  bool finished(TravelCategory c) =>
      study.cards(c.id).isNotEmpty &&
      study.earned(c.id).length >= study.cards(c.id).length;
  if (!finished(current)) return current;
  final list = travelCatalog.categories;
  final start = list.indexWhere((c) => c.id == current.id);
  for (var step = 1; step < list.length; step++) {
    final next = list[(start + step) % list.length];
    if (!finished(next)) return next;
  }
  return current;
}

class _MainNav extends StatelessWidget {
  final int selected;
  final ValueChanged<int> onSelect;
  const _MainNav({required this.selected, required this.onSelect});
  @override
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(
      minHeight: 76 + (MediaQuery.textScalerOf(context).scale(11) - 11) * 2,
    ),
    padding: const EdgeInsets.fromLTRB(4, 6, 4, 12),
    decoration: const BoxDecoration(
      color: Color(0xe6ffffff),
      border: Border(top: BorderSide(color: Color(0x66e1e7de))),
    ),
    child: LayoutBuilder(
      builder: (context, bounds) {
        const titles = ['Learn', 'Words', 'Home', 'Signs', 'Settings'];
        final labels = titles.map((title) => rLabel(context, title)).toList();
        final preferred = <double>[];
        for (var i = 0; i < labels.length; i++) {
          final painter = TextPainter(
            text: TextSpan(
              text: labels[i],
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontFamilyFallback: const ['Noto Sans KR'],
                fontSize: 11,
                fontWeight: selected == i ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            textDirection: Directionality.of(context),
            textScaler: MediaQuery.textScalerOf(context),
            locale: Localizations.localeOf(context),
          )..layout();
          preferred.add((painter.width + 8).clamp(52, double.infinity));
          painter.dispose();
        }
        final available = bounds.maxWidth.isFinite
            ? math.max(0.0, bounds.maxWidth)
            : 0.0;
        final total = preferred.fold(0.0, (a, b) => a + b);
        final equal = preferred.every((width) => width <= available / 5);
        final widths = [
          for (final width in preferred)
            if (equal || available <= 240)
              // The first Android frame can report a near-zero width. Any
              // width below five 48dp targets is shared equally, never negative.
              available / 5
            else if (total <= available)
              width + (available - total) / 5
            else
              // Preserve all five touch targets; only abbreviate visible text
              // when full labels at the requested font size cannot all fit.
              48 + (width - 48) * (available - 240) / (total - 240),
        ];
        return Row(
          children: [
            for (var i = 0; i < 5; i++)
              SizedBox(
                width: widths[i],
                child: Semantics(
                  selected: selected == i,
                  button: true,
                  label: labels[i],
                  excludeSemantics: true,
                  onTap: () => onSelect(i),
                  child: InkWell(
                    key: ValueKey('reference-tab-$i'),
                    onTap: () => onSelect(i),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 52,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: selected == i
                                  ? R.soft
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Ri(
                              'nav${['Learn', 'Words', 'Home', 'Signs', 'Settings'][i]}',
                              size: 22,
                              color: selected == i
                                  ? R.blue
                                  : const Color(0xff5b6b80),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Rt(
                            labels[i],
                            raw: true,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            size: 11,
                            align: TextAlign.center,
                            color: selected == i
                                ? R.blue
                                : const Color(0xff5b6b80),
                            weight: selected == i
                                ? FontWeight.w800
                                : FontWeight.w600,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

class _HomeBody extends StatelessWidget {
  final LearningStore store;
  final ReadingPositionStore reading;
  final VoidCallback onLearn, onContinue, onReview, onTranslate, onScan;
  const _HomeBody({
    required this.store,
    required this.reading,
    required this.onLearn,
    required this.onContinue,
    required this.onReview,
    required this.onTranslate,
    required this.onScan,
  });
  @override
  Widget build(BuildContext context) {
    final visual = CategoryThemeScope.visualOf(context);
    final position = reading.value;
    final study = reading.integrated;
    final category = homeCategory(reading);
    return ListView(
      primary: false,
      key: const PageStorageKey('reference-home'),
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      children: [
        Rt(
          category == null ? 'Start learning' : 'Continue learning',
          size: 20,
          weight: FontWeight.w800,
        ),
        const SizedBox(height: 12),
        RSurface(
          key: const ValueKey('home-learning-card'),
          color: Colors.white.withValues(alpha: .76),
          radius: 24,
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Rt(
                categoryName(context, category ?? visual.category),
                raw: true,
                size: 24,
                weight: FontWeight.w800,
              ),
              const SizedBox(height: 6),
              if (category != null)
                Rt(
                  uiKey(
                    context,
                    'uProgress',
                    args: ['${(study.progress(category.id) * 100).round()}'],
                  ),
                  raw: true,
                  size: 13,
                  color: R.muted,
                ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: study.progress(category?.id ?? visual.id),
                minHeight: 4,
              ),
              const SizedBox(height: 6),
              Rt(
                uiKey(
                  context,
                  'uCompletedCount',
                  args: [
                    '${study.completed(category?.id ?? visual.id).length}',
                    '${study.cards(category?.id ?? visual.id).length}',
                  ],
                ),
                raw: true,
                size: 12,
                color: R.muted,
              ),
              const SizedBox(height: 16),
              RButton(
                key: const ValueKey('home-continue'),
                onTap: category == null ? onLearn : onContinue,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Rt(
                        category == null ? 'Start' : 'Resume',
                        color: Colors.white,
                        size: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Ri('arrow', color: Colors.white, size: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (reading.saveFailed)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: RButton(
              color: R.redSoft,
              onTap: position == null ? null : () => reading.record(position),
              child: const Rt(
                'Could not save your reading position. Please retry.',
                color: R.red,
                size: 12,
              ),
            ),
          ),
        const SizedBox(height: 16),
        _LearningStats(store: store, reading: reading, onReview: onReview),
        const SizedBox(height: 28),
        const Rt('Travel tools', size: 18, weight: FontWeight.w800),
        const SizedBox(height: 12),
        RSurface(
          key: const ValueKey('home-travel-tools'),
          radius: 20,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _TravelTool(
                    key: const ValueKey('home-interpreter'),
                    title: 'Translator',
                    icon: 'translate',
                    color: R.soft,
                    onTap: onTranslate,
                  ),
                ),
                const VerticalDivider(
                  width: 1,
                  indent: 16,
                  endIndent: 16,
                  color: R.line,
                ),
                Expanded(
                  child: _TravelTool(
                    key: const ValueKey('home-camera'),
                    title: 'Sign camera',
                    icon: 'scan',
                    subtitle: 'Coming soon',
                    color: R.tints[2],
                    onTap: onScan,
                  ),
                ),
                const VerticalDivider(
                  width: 1,
                  indent: 16,
                  endIndent: 16,
                  color: R.line,
                ),
                Expanded(
                  child: _TravelTool(
                    key: const ValueKey('home-emergency'),
                    title: 'Emergency help',
                    icon: 'phone',
                    color: R.redSoft,
                    foreground: R.red,
                    onTap: EmergencyAccess.of(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _LearningStats extends StatelessWidget {
  final LearningStore store;
  final ReadingPositionStore reading;
  final VoidCallback onReview;
  const _LearningStats({
    required this.store,
    required this.reading,
    required this.onReview,
  });
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final stacked =
          bounds.maxWidth < 328 ||
          MediaQuery.textScalerOf(context).scale(22) > 28;
      Widget statistic(
        String title,
        Widget value,
        String icon, {
        VoidCallback? tap,
      }) => RSurface(
        radius: 18,
        child: InkWell(
          onTap: tap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: R.soft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Ri(icon, size: 20, color: R.blue),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Rt(
                        title,
                        size: 12,
                        color: R.muted,
                        weight: FontWeight.w600,
                      ),
                      const SizedBox(height: 4),
                      value,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      return Flex(
        direction: stacked ? Axis.vertical : Axis.horizontal,
        crossAxisAlignment: stacked
            ? CrossAxisAlignment.stretch
            : CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            flex: stacked ? 0 : 1,
            fit: FlexFit.tight,
            child: statistic(
              'Daily goal',
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text:
                          '${store.todayCount + reading.collection.todayCount + reading.integrated.todayCount}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    TextSpan(
                      text: '/${store.settings['goal']}',
                      style: const TextStyle(fontSize: 15, color: R.muted),
                    ),
                  ],
                ),
                key: const ValueKey('home-goal-value'),
                maxLines: 1,
                softWrap: false,
              ),
              'check',
            ),
          ),
          SizedBox(width: stacked ? 0 : 12, height: stacked ? 8 : 0),
          Flexible(
            flex: stacked ? 0 : 1,
            fit: FlexFit.tight,
            child: statistic(
              'Review',
              Rt(
                '${store.dueCards.length}',
                key: const ValueKey('home-review-value'),
                raw: true,
                maxLines: 1,
                softWrap: false,
                size: 22,
              ),
              'review',
              tap: onReview,
            ),
          ),
        ],
      );
    },
  );
}

class _TravelTool extends StatelessWidget {
  final String title, icon;
  final String? subtitle;
  final Color color, foreground;
  final VoidCallback? onTap;
  const _TravelTool({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
    this.subtitle,
    this.foreground = R.blue,
  });
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Ri(icon, color: foreground),
          ),
          const SizedBox(height: 8),
          Rt(title, size: 12, align: TextAlign.center),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Rt(
              subtitle!,
              size: 10,
              weight: FontWeight.w400,
              color: R.muted,
              align: TextAlign.center,
            ),
          ],
        ],
      ),
    ),
  );
}
