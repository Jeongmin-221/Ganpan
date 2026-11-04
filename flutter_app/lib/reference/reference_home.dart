import 'package:flutter/material.dart';

import '../data/travel_catalog.dart';
import '../learning_store.dart';
import '../l10n/localization.dart';
import '../l10n/content_localization.dart';
import '../reading/reading_position.dart';
import '../voice_navigation.dart';
import '../voice_service.dart';
import '../widgets/emergency_access.dart';
import '../theme/category_theme.dart';
import 'reference_catalog.dart';
import 'reference_lesson.dart';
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
    await widget.voice.stop();
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }

  void lesson(TravelCategory c, {ReadingPosition? resume, String? signId}) =>
      open(
        ReferenceLesson(
          category: c,
          store: widget.store,
          voice: widget.voice,
          reading: reading,
          initialStep: signId == null ? resume?.step ?? 0 : 0,
          initialSignId: signId ?? resume?.signId,
          initialOffset: resume?.offset ?? 0,
        ),
      );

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
                  RHeader(
                    'Home',
                    trailing: RButton(
                      key: const ValueKey('home-language'),
                      height: 44,
                      radius: 999,
                      label: uiKey(
                        context,
                        'rDisplayLanguageSelected',
                        args: [
                          languageNames[localeId(
                            Localizations.localeOf(context),
                          )]!,
                        ],
                      ),
                      rawLabel: true,
                      color: Colors.white,
                      border: R.line,
                      onTap: () => select(4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Ri('globe', size: 16),
                          if (MediaQuery.sizeOf(context).width >= 360) ...[
                            const SizedBox(width: 6),
                            Rt(
                              languageCodes[localeId(
                                Localizations.localeOf(context),
                              )]!,
                              raw: true,
                              size: 13,
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                else
                  RHeader(['Learn', 'Words', 'Home', 'Signs', 'Settings'][tab]),
                Expanded(
                  child: IndexedStack(
                    index: tab,
                    children: [
                      ReferenceLearn(
                        initialCategory: R.index(
                          CategoryThemeScope.read(context)?.visual.category ??
                              travelCategories.first,
                        ),
                        reading: reading,
                        onStart: (c) => lesson(
                          c,
                          resume: reading.value?.categoryId == c.id
                              ? reading.value
                              : null,
                        ),
                      ),
                      ReferenceWords(
                        store: widget.store,
                        voice: widget.voice,
                        onTranslate: translator,
                        openSavedRequest: savedRequest,
                      ),
                      _HomeBody(
                        store: widget.store,
                        reading: reading,
                        onLearn: () => select(0),
                        onContinue: () {
                          final p = reading.value;
                          if (p == null) {
                            select(0);
                            return;
                          }
                          lesson(
                            travelCatalog.category(p.categoryId)!,
                            resume: p,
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
        final total = preferred.fold(0.0, (a, b) => a + b);
        final equal = preferred.every((width) => width <= bounds.maxWidth / 5);
        final widths = [
          for (final width in preferred)
            if (equal)
              bounds.maxWidth / 5
            else if (total <= bounds.maxWidth)
              width + (bounds.maxWidth - total) / 5
            else
              // Preserve all five touch targets; only abbreviate visible text
              // when full labels at the requested font size cannot all fit.
              48 + (width - 48) * (bounds.maxWidth - 240) / (total - 240),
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
    final category = position == null
        ? null
        : travelCatalog.category(position.categoryId);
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
          color: visual.soft.withValues(alpha: .92),
          border: Colors.transparent,
          radius: 24,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Rt(
                    uiKey(
                      context,
                      'rActiveScenery',
                      args: [categoryName(context, visual.category)],
                    ),
                    raw: true,
                    size: 13,
                    color: visual.accent,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (category == null) ...[
                      Rt(
                        uiKey(context, 'rHomeChooseTopic'),
                        raw: true,
                        size: 18,
                      ),
                      const SizedBox(height: 16),
                    ] else ...[
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Rt(
                                  categoryName(context, category),
                                  raw: true,
                                  size: 24,
                                  weight: FontWeight.w800,
                                ),
                                const SizedBox(height: 4),
                                Rt(
                                  R.korean[R.index(category)],
                                  raw: true,
                                  size: 14,
                                  color: R.accents[R.index(category)],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Rt(
                        uiKey(
                          context,
                          'rReadingStage',
                          args: [rStepLabel(context, position!.step)],
                        ),
                        raw: true,
                        size: 13,
                        color: R.muted,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          for (var i = 0; i < 3; i++) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(
                              child: Semantics(
                                key: ValueKey('home-position-$i'),
                                container: true,
                                label: rStepLabel(context, i),
                                hint:
                                    reading
                                        .completedPhases(position.categoryId)
                                        .contains(i)
                                    ? uiKey(context, 'sReadComplete')
                                    : null,
                                selected: i == position.step,
                                child: ExcludeSemantics(
                                  child: Container(
                                    height: 40,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: i == position.step
                                          ? R.blue
                                          : Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Ri(
                                      reading
                                              .completedPhases(
                                                position.categoryId,
                                              )
                                              .contains(i)
                                          ? 'check'
                                          : R.stepIcons[i],
                                      size: 20,
                                      color: i == position.step
                                          ? Colors.white
                                          : R.muted,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                    RButton(
                      key: const ValueKey('home-continue'),
                      onTap: category == null ? onLearn : onContinue,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Rt(
                              category == null ? 'Start' : 'Resume',
                              color: Colors.white,
                              size: 16,
                              align: TextAlign.center,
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
        _LearningStats(store: store, onReview: onReview),
        const SizedBox(height: 28),
        const Rt('Travel tools', size: 18, weight: FontWeight.w800),
        const SizedBox(height: 12),
        _TravelTool(
          key: const ValueKey('home-interpreter'),
          title: 'Translator',
          icon: 'translate',
          color: R.soft,
          onTap: onTranslate,
        ),
        const SizedBox(height: 8),
        _TravelTool(
          key: const ValueKey('home-camera'),
          title: 'Sign camera',
          icon: 'scan',
          subtitle: 'Coming soon',
          color: R.tints[2],
          onTap: onScan,
        ),
        const SizedBox(height: 8),
        _TravelTool(
          key: const ValueKey('home-emergency'),
          title: 'Emergency help',
          icon: 'phone',
          color: R.redSoft,
          foreground: R.red,
          onTap: EmergencyAccess.of(context),
        ),
      ],
    );
  }
}

class _LearningStats extends StatelessWidget {
  final LearningStore store;
  final VoidCallback onReview;
  const _LearningStats({required this.store, required this.onReview});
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
                      text: '${store.todayCount}',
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
  Widget build(BuildContext context) => RSurface(
    radius: 18,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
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
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Rt(title, size: 15),
                  if (subtitle != null)
                    Rt(
                      subtitle!,
                      size: 12,
                      weight: FontWeight.w400,
                      color: R.muted,
                    ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            const Ri('right', size: 18, color: R.muted),
          ],
        ),
      ),
    ),
  );
}
