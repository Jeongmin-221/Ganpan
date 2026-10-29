import 'package:flutter/material.dart';

import '../data/travel_catalog.dart';
import '../learning_store.dart';
import '../l10n/localization.dart';
import '../l10n/content_localization.dart';
import '../reading/reading_position.dart';
import '../voice_navigation.dart';
import '../voice_service.dart';
import 'reference_catalog.dart';
import 'reference_lesson.dart';
import 'reference_settings.dart';
import 'reference_tools.dart';
import 'reference_widgets.dart';

/// The supplied HTML is the visual source. Native stores remain the data source.
class ReferenceHome extends StatefulWidget {
  final LearningStore store;
  final VoiceService voice;
  const ReferenceHome({super.key, required this.store, required this.voice});
  @override
  State<ReferenceHome> createState() => _ReferenceHomeState();
}

class _ReferenceHomeState extends State<ReferenceHome>
    with WidgetsBindingObserver {
  int tab = 2, category = 0;
  final learned = GlobalKey<ReferenceLearnState>();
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
          initialStep: signId == null ? resume?.step ?? 0 : 1,
          initialSignId: signId ?? resume?.signId,
          initialOffset: resume?.offset ?? 0,
        ),
      );
  void showCategory(TravelCategory c) {
    final i = R.index(c);
    setState(() {
      tab = 0;
      category = i;
    });
    learned.currentState?.move(i);
  }

  void translator() =>
      open(ReferenceTranslator(store: widget.store, voice: widget.voice));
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
        backgroundColor: R.ground,
        body: SafeArea(
          child: RViewport(
            child: Column(
              children: [
                if (tab == 2)
                  RHeader(
                    '안녕하세요!',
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
                        key: learned,
                        initialCategory: category,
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
                      ),
                      _HomeBody(
                        store: widget.store,
                        reading: reading,
                        onCategory: showCategory,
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
      color: Colors.white,
      border: Border(top: BorderSide(color: R.line)),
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
  final ValueChanged<TravelCategory> onCategory;
  const _HomeBody({
    required this.store,
    required this.reading,
    required this.onLearn,
    required this.onContinue,
    required this.onReview,
    required this.onTranslate,
    required this.onScan,
    required this.onCategory,
  });
  @override
  Widget build(BuildContext context) {
    final position = reading.value;
    final c = position == null
        ? null
        : travelCatalog.category(position.categoryId);
    final small = MediaQuery.sizeOf(context).width < 360;
    return ListView(
      primary: false,
      key: const PageStorageKey('reference-home'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        if (c == null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
            decoration: BoxDecoration(
              color: R.blue,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Rt(
                  'WELCOME',
                  size: 12,
                  weight: FontWeight.w700,
                  color: Colors.white,
                  spacing: 1,
                ),
                const SizedBox(height: 12),
                Rt(
                  uiKey(context, 'rHomeSignIntro'),
                  raw: true,
                  size: 22,
                  weight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.25,
                ),
                const SizedBox(height: 12),
                const Rt(
                  'Pick a topic. Each one goes Words → Signs → Sentences → Dialogue.',
                  size: 14,
                  weight: FontWeight.w400,
                  color: Colors.white,
                  height: 1.5,
                ),
                const SizedBox(height: 12),
                RButton(
                  key: const ValueKey('home-continue'),
                  onTap: onLearn,
                  color: Colors.white,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Flexible(
                        child: Rt(
                          'Start learning',
                          size: 16,
                          weight: FontWeight.w800,
                          color: R.blue,
                          align: TextAlign.center,
                        ),
                      ),
                      SizedBox(width: 8),
                      Ri('arrow', size: 20, color: R.blue),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          Material(
            color: R.blue,
            borderRadius: BorderRadius.circular(24),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              key: const ValueKey('home-continue'),
              onTap: onContinue,
              child: Stack(
                children: [
                  Positioned(
                    right: -40,
                    top: -40,
                    child: Container(
                      width: 170,
                      height: 170,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: .1),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 40,
                    top: 70,
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: .08),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 64,
                              height: 64,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Ri(R.icon(c), size: 32, color: R.blue),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Rt(
                                    categoryName(context, c),
                                    raw: true,
                                    size: 22,
                                    weight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                  Rt(
                                    R.korean[R.index(c)],
                                    raw: true,
                                    size: 15,
                                    weight: FontWeight.w600,
                                    color: Colors.white.withValues(alpha: .9),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Rt(
                            uiKey(
                              context,
                              'rReadingStage',
                              args: [rStepLabel(context, position!.step)],
                            ),
                            raw: true,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            for (var i = 0; i < 4; i++) ...[
                              if (i > 0) const SizedBox(width: 8),
                              Expanded(
                                child: Semantics(
                                  key: ValueKey('home-position-$i'),
                                  container: true,
                                  label: rStepLabel(context, i),
                                  selected: i == position.step,
                                  child: Column(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: i == position.step
                                              ? Colors.white
                                              : Colors.white.withValues(
                                                  alpha: .1,
                                                ),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Ri(
                                          R.stepIcons[i],
                                          size: 22,
                                          color: i == position.step
                                              ? R.blue
                                              : Colors.white,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Container(
                                        height: 5,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(
                                            3,
                                          ),
                                          color: Colors.white.withValues(
                                            alpha: i == position.step
                                                ? .65
                                                : .22,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Container(
                            width: 56,
                            height: 56,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Ri('play', size: 22, color: R.blue),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (reading.saveFailed)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Rt(
              'Could not save your reading position. Please retry.',
              color: R.red,
              size: 12,
            ),
          ),
        const SizedBox(height: 18),
        if (c != null) ...[
          LayoutBuilder(
            builder: (context, bounds) {
              final goal = TextSpan(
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
              );
              double measure(InlineSpan text) {
                final painter = TextPainter(
                  text: text,
                  textDirection: Directionality.of(context),
                  textScaler: MediaQuery.textScalerOf(context),
                  locale: Localizations.localeOf(context),
                )..layout();
                final width = painter.width;
                painter.dispose();
                return width;
              }

              final goalWidth = measure(
                TextSpan(
                  style: DefaultTextStyle.of(context).style,
                  children: [goal],
                ),
              );
              final reviewWidth = measure(
                TextSpan(
                  text: '${store.dueCards.length}',
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontFamilyFallback: ['Noto Sans KR'],
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              );
              // Half-card minus border/padding, icon and gap. Review also has
              // an 18dp chevron. A small guard covers fractional glyph bounds.
              final valueSpace = (bounds.maxWidth - 12) / 2 - 30 - 52 - 12;
              final stacked =
                  bounds.maxWidth < 328 ||
                  MediaQuery.textScalerOf(context).scale(22) > 28 ||
                  goalWidth + 1 > valueSpace ||
                  reviewWidth + 1 > valueSpace - 18;
              return Flex(
                direction: stacked ? Axis.vertical : Axis.horizontal,
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: stacked
                    ? CrossAxisAlignment.stretch
                    : CrossAxisAlignment.center,
                children: [
                  Flexible(
                    flex: stacked ? 0 : 1,
                    fit: FlexFit.tight,
                    child: RSurface(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          SizedBox(
                            width: 52,
                            height: 52,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                SizedBox(
                                  width: 48,
                                  height: 48,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 6,
                                    value:
                                        (store.todayCount /
                                                (store.settings['goal'] as int))
                                            .clamp(0, 1),
                                    backgroundColor: R.soft,
                                    color: R.blue,
                                  ),
                                ),
                                const Ri('check', color: R.blue, size: 20),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text.rich(
                              goal,
                              key: const ValueKey('home-goal-value'),
                              maxLines: 1,
                              softWrap: false,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: stacked ? 0 : 12, height: stacked ? 12 : 0),
                  Flexible(
                    flex: stacked ? 0 : 1,
                    fit: FlexFit.tight,
                    child: RSurface(
                      child: InkWell(
                        onTap: onReview,
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Row(
                            children: [
                              Container(
                                width: 52,
                                height: 52,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: const Color(0xfffff1d6),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Ri(
                                  'review',
                                  size: 26,
                                  color: Color(0xff8a4b00),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Rt(
                                  '${store.dueCards.length}',
                                  key: const ValueKey('home-review-value'),
                                  raw: true,
                                  maxLines: 1,
                                  softWrap: false,
                                  size: 22,
                                  weight: FontWeight.w800,
                                ),
                              ),
                              const Ri('right', size: 18, color: R.muted),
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
          const SizedBox(height: 18),
        ],
        if (c == null) ...[
          const Rt('Travel tools', size: 17, weight: FontWeight.w800),
          const SizedBox(height: 10),
        ],
        if (small) ...[
          _compactTool(
            'Translator',
            'Korean ⇄ English',
            'translate',
            onTranslate,
            teal: true,
            key: const ValueKey('home-interpreter'),
          ),
          const SizedBox(height: 10),
          _compactTool(
            'Sign camera',
            'Coming soon',
            'scan',
            onScan,
            key: const ValueKey('home-camera'),
          ),
        ] else
          Row(
            children: [
              Expanded(
                child: RButton(
                  key: const ValueKey('home-interpreter'),
                  onTap: onTranslate,
                  color: R.teal,
                  height: 128,
                  radius: 20,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Rt(
                              '가',
                              raw: true,
                              size: 20,
                              weight: FontWeight.w800,
                              color: R.teal,
                            ),
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6),
                            child: Ri(
                              'swap',
                              size: 20,
                              color: Color(0xffbfeaec),
                            ),
                          ),
                          Container(
                            width: 40,
                            height: 40,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: .18),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Rt(
                              'A',
                              raw: true,
                              size: 20,
                              weight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      const Rt(
                        'Translate',
                        size: 16,
                        weight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DashedSurface(
                  radius: 20,
                  child: RButton(
                    key: const ValueKey('home-camera'),
                    onTap: onScan,
                    color: Colors.white,
                    height: 128,
                    radius: 20,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Ri('scan', size: 44, color: Color(0xff5b6b80)),
                            CircleAvatar(
                              radius: 15,
                              backgroundColor: Color(0xffebeff4),
                              child: Ri(
                                'clock',
                                size: 16,
                                color: Color(0xff3e4c5e),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        const Rt('Scan', size: 16, weight: FontWeight.w800),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        const SizedBox(height: 18),
        if (c == null) ...[
          const Rt('All topics', size: 17, weight: FontWeight.w800),
          const SizedBox(height: 10),
        ],
        LayoutBuilder(
          builder: (context, bounds) {
            final columns = small && c == null ? 2 : 4;
            final width = (bounds.maxWidth - (columns - 1) * 10) / columns;
            return Wrap(
              spacing: 10,
              runSpacing: 14,
              children: [
                for (final item in travelCategories)
                  SizedBox(
                    width: width,
                    child: InkWell(
                      onTap: () => onCategory(item),
                      borderRadius: BorderRadius.circular(14),
                      child: columns == 2
                          ? RSurface(
                              padding: const EdgeInsets.all(8),
                              radius: 14,
                              child: Row(
                                children: [
                                  rCategoryIcon(
                                    item,
                                    size: 34,
                                    iconSize: 20,
                                    radius: 10,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Rt(
                                      item.id == 'cafe' ? 'Café' : item.name,
                                      size: 13,
                                      height: 1.2,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              children: [
                                rCategoryIcon(
                                  item,
                                  size: 64,
                                  iconSize: 30,
                                  radius: 20,
                                ),
                                const SizedBox(height: 6),
                                Rt(
                                  item.id == 'cafe' ? 'Café' : item.name,
                                  size: 11,
                                  align: TextAlign.center,
                                  height: 1.2,
                                ),
                              ],
                            ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _compactTool(
    String title,
    String subtitle,
    String icon,
    VoidCallback action, {
    bool teal = false,
    Key? key,
  }) => RSurface(
    key: key,
    color: teal ? R.tealSoft : Colors.white,
    border: teal ? R.tealSoft : R.outline,
    radius: 16,
    child: InkWell(
      onTap: action,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: teal ? R.teal : const Color(0xffebeff4),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Ri(icon, color: teal ? Colors.white : R.muted),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Rt(title, weight: FontWeight.w800),
                  Rt(
                    subtitle,
                    size: 12,
                    color: R.muted,
                    weight: FontWeight.w400,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class DashedSurface extends StatelessWidget {
  final Widget child;
  final double radius;
  const DashedSurface({super.key, required this.child, this.radius = 18});
  @override
  Widget build(BuildContext context) =>
      CustomPaint(foregroundPainter: _Dashes(radius), child: child);
}

class _Dashes extends CustomPainter {
  final double radius;
  const _Dashes(this.radius);
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)),
      );
    final paint = Paint()
      ..color = const Color(0xffb9c6d8)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 7) {
        canvas.drawPath(m.extractPath(d, (d + 4).clamp(0, m.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_Dashes old) => old.radius != radius;
}
