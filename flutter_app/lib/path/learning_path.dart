import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../voice_service.dart';
import 'curriculum.dart';
import 'path_store.dart';
import 'stage_lesson.dart';
import 'village_art.dart';

IconData stageIcon(ExerciseType type) => switch (type) {
  ExerciseType.sign => Icons.storefront_rounded,
  ExerciseType.word => Icons.translate_rounded,
  ExerciseType.listening => Icons.headphones_rounded,
  ExerciseType.sentence => Icons.forum_rounded,
  ExerciseType.mixed => Icons.emoji_events_rounded,
};

class LearningPath extends StatefulWidget {
  final PathStore store;
  final VoiceService voice;
  const LearningPath({super.key, required this.store, required this.voice});
  @override
  State<LearningPath> createState() => _LearningPathState();
}

class _LearningPathState extends State<LearningPath> {
  final scroll = ScrollController();
  bool opening = false, initial = true;
  String? lastField;
  double rowExtent = 130, chapterExtent = 42, firstChapterExtent = 70;
  double centerY(int i) =>
      firstChapterExtent +
      rowExtent * i +
      (i >= 2 ? chapterExtent : 0) +
      rowExtent * .58;
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  void focusStage() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.hasClients) return;
      final i = widget.store.next(widget.store.fieldId).order - 1;
      scroll.animateTo(
        (i < 2 ? 0.0 : centerY(i) - scroll.position.viewportDimension * .38)
            .clamp(0, scroll.position.maxScrollExtent),
        duration: Duration(
          milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 260,
        ),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> open(LearningStage s) async {
    if (widget.store.status(s) == StageStatus.locked) {
      final previous = stageById(s.prerequisite!);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: LText(
              'Complete “${previous.name}” with at least 80% to unlock this stage.',
            ),
            behavior: SnackBarBehavior.floating,
          ),
        );
      return;
    }
    if (widget.store.recoveryRequired) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: LText(widget.store.warning!)));
      return;
    }
    if (opening) return;
    opening = true;
    final a = await widget.store.start(s);
    if (!mounted) return;
    opening = false;
    if (a != null) {
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) =>
              StageLesson(store: widget.store, attempt: a, voice: widget.voice),
        ),
      );
    }
    if (mounted) {
      setState(() {});
      focusStage();
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, viewport) => ListenableBuilder(
      listenable: widget.store,
      builder: (c, _) {
        final store = widget.store;
        final theme = VillageTheme.forField(store.fieldId);
        final field = learningFields.firstWhere((f) => f.id == store.fieldId);
        final stages = stagesFor(field.id);
        final current = store.next(field.id);
        final count = stages
            .where((s) => store.completed.contains(s.id))
            .length;
        final scale = MediaQuery.textScalerOf(context).scale(1);
        firstChapterExtent = 70 + 130 * (scale - 1).clamp(0, 4);
        rowExtent = 128 + 140 * (scale - 1).clamp(0, 4);
        chapterExtent = 38 + 24 * (scale - 1).clamp(0, 4);
        final availableWidth = viewport.maxWidth;
        double heightOf(String text, TextStyle style, double width) {
          final tp = TextPainter(
            text: TextSpan(
              text: ui(context, text),
              style: DefaultTextStyle.of(context).style.merge(style),
            ),
            textDirection: TextDirection.ltr,
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: math.max(48, width));
          return tp.height;
        }

        final labelWidths = [
          for (var i = 0; i < stages.length; i++)
            nodeX(i, availableWidth) < availableWidth * .5
                ? availableWidth - nodeX(i, availableWidth) - 73
                : nodeX(i, availableWidth) - 77,
        ];
        for (var i = 0; i < stages.length; i++) {
          final h =
              heightOf(
                stages[i].name,
                const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  height: 1.2,
                ),
                labelWidths[i],
              ) +
              heightOf(
                UiMessages.m180,
                const TextStyle(fontSize: 11, height: 1.25),
                labelWidths[i],
              ) +
              16;
          rowExtent = math.max(rowExtent, h / .78 + 10);
        }
        firstChapterExtent = math.max(
          firstChapterExtent,
          heightOf(
                UiMessages.m181,
                const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
                availableWidth - 102,
              ) +
              heightOf(
                theme.chapter,
                const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
                availableWidth - 102,
              ) +
              16,
        );
        chapterExtent = math.max(
          chapterExtent,
          heightOf(
                UiMessages.m182,
                const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                availableWidth - 110,
              ) +
              12,
        );
        if (initial || lastField != field.id) {
          initial = false;
          lastField = field.id;
          focusStage();
        }
        return ColoredBox(
          color: villageCream,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<String>(
                      key: ValueKey(field.id),
                      initialValue: field.id,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: ui(context, UiMessages.m183),
                        fillColor: Colors.white.withValues(alpha: .8),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        prefixIcon: Icon(
                          Icons.explore_rounded,
                          color: theme.accent,
                        ),
                      ),
                      items: learningFields
                          .map(
                            (f) => DropdownMenuItem(
                              value: f.id,
                              child: LText(
                                f.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (id) async {
                        if (id == null) return;
                        await store.selectField(id);
                        focusStage();
                      },
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: count / stages.length,
                              minHeight: 7,
                              backgroundColor: const Color(0xffe8e0cb),
                              color: const Color(0xff63ac92),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: LText(
                            '$count / ${stages.length} stages',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: villageInk,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (store.warning != null)
                      LText(
                        store.warning!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (c, constraints) {
                    final width = constraints.maxWidth;
                    final centers = [
                      for (var i = 0; i < stages.length; i++)
                        Offset(nodeX(i, width), centerY(i)),
                    ];
                    return SingleChildScrollView(
                      key: const PageStorageKey('learn-scroll'),
                      controller: scroll,
                      child: RepaintBoundary(
                        child: SizedBox(
                          height: centerY(stages.length - 1) + rowExtent * .55,
                          width: width,
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: IgnorePointer(
                                  child: CustomPaint(
                                    painter: _VillageRoad(
                                      centers,
                                      stages.map(store.status).toList(),
                                      theme,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 0,
                                left: 18,
                                right: 14,
                                height: firstChapterExtent,
                                child: _ChapterHeader(theme: theme),
                              ),
                              Positioned(
                                top: firstChapterExtent + rowExtent * 2,
                                left: 18,
                                right: 18,
                                height: chapterExtent,
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: theme.soft,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: LText(
                                        '02',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w900,
                                          color: theme.accent,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 9),
                                    Expanded(
                                      child: LText(
                                        UiMessages.m182,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: theme.accent,
                                        ),
                                      ),
                                    ),
                                    const Icon(
                                      Icons.auto_awesome_rounded,
                                      size: 16,
                                      color: Color(0xffcb9d42),
                                    ),
                                  ],
                                ),
                              ),
                              for (var i = 0; i < stages.length; i++) ...[
                                if (scale < 1.5)
                                  Positioned(
                                    top: centers[i].dy + 22,
                                    left: centers[i].dx < width * .5 ? 4 : null,
                                    right: centers[i].dx >= width * .5
                                        ? 4
                                        : null,
                                    child: VillageScene(
                                      fieldId: field.id,
                                      variant: i + 1,
                                      size: width < 350 ? 45 : 58,
                                    ),
                                  ),
                                Positioned(
                                  top: centers[i].dy - 44,
                                  left: centers[i].dx - 44,
                                  width: 88,
                                  height: 88,
                                  child: VillageStageButton(
                                    key: ValueKey('node-${stages[i].id}'),
                                    stage: stages[i],
                                    status: store.status(stages[i]),
                                    current: current.id == stages[i].id,
                                    theme: theme,
                                    onTap: () => open(stages[i]),
                                  ),
                                ),
                                if (current.id == stages[i].id)
                                  Positioned(
                                    top: centers[i].dy - 73,
                                    left: centers[i].dx - 48,
                                    width: 96,
                                    child: _StartBubble(
                                      label: count == stages.length
                                          ? 'REVISIT'
                                          : store.status(stages[i]) ==
                                                StageStatus.inProgress
                                          ? 'CONTINUE'
                                          : 'START',
                                    ),
                                  ),
                                Positioned(
                                  top: centers[i].dy - rowExtent * .39,
                                  left: centers[i].dx < width * .5
                                      ? centers[i].dx + 53
                                      : 16,
                                  right: centers[i].dx < width * .5
                                      ? 12
                                      : width - centers[i].dx + 53,
                                  height: rowExtent * .78,
                                  child: Center(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        color: villageCream.withValues(
                                          alpha: .94,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 5,
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              centers[i].dx < width * .5
                                              ? CrossAxisAlignment.start
                                              : CrossAxisAlignment.end,
                                          children: [
                                            LText(
                                              stages[i].name,
                                              textAlign:
                                                  centers[i].dx < width * .5
                                                  ? TextAlign.left
                                                  : TextAlign.right,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w800,
                                                height: 1.2,
                                                color: villageInk,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            LText(
                                              switch (store.status(stages[i])) {
                                                StageStatus.completed =>
                                                  UiMessages.m184,
                                                StageStatus.locked =>
                                                  UiMessages.m185,
                                                StageStatus.inProgress =>
                                                  UiMessages.m180,
                                                StageStatus.available =>
                                                  '${stages[i].questions.length} little challenges',
                                              },
                                              textAlign:
                                                  centers[i].dx < width * .5
                                                  ? TextAlign.left
                                                  : TextAlign.right,
                                              style: TextStyle(
                                                fontSize: 11,
                                                height: 1.25,
                                                color:
                                                    store.status(stages[i]) ==
                                                        StageStatus.completed
                                                    ? const Color(0xff347867)
                                                    : const Color(0xff62706c),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

double nodeX(int i, double width) => width * [.28, .73, .65, .27, .69][i % 5];

class _ChapterHeader extends StatelessWidget {
  final VillageTheme theme;
  const _ChapterHeader({required this.theme});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LText(
              UiMessages.m181,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.2,
                color: theme.accent,
              ),
            ),
            const SizedBox(height: 4),
            LText(
              theme.chapter,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                height: 1.15,
                color: villageInk,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(width: 6),
      VillageScene(fieldId: theme.fieldId, size: 64),
    ],
  );
}

class _StartBubble extends StatelessWidget {
  final String label;
  const _StartBubble({required this.label});
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: villageBlue,
          borderRadius: BorderRadius.circular(10),
        ),
        child: LText(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w900,
            letterSpacing: .8,
          ),
        ),
      ),
      CustomPaint(size: const Size(12, 6), painter: _BubbleTail()),
    ],
  );
}

class _BubbleTail extends CustomPainter {
  @override
  void paint(Canvas c, Size s) => c.drawPath(
    Path()
      ..moveTo(0, 0)
      ..lineTo(s.width, 0)
      ..lineTo(s.width / 2, s.height)
      ..close(),
    Paint()..color = villageBlue,
  );
  @override
  bool shouldRepaint(_BubbleTail old) => false;
}

class VillageStageButton extends StatefulWidget {
  final LearningStage stage;
  final StageStatus status;
  final bool current;
  final VillageTheme theme;
  final VoidCallback onTap;
  const VillageStageButton({
    super.key,
    required this.stage,
    required this.status,
    required this.current,
    required this.theme,
    required this.onTap,
  });
  @override
  State<VillageStageButton> createState() => _VillageStageButtonState();
}

class _VillageStageButtonState extends State<VillageStageButton> {
  bool pressed = false;
  @override
  Widget build(BuildContext context) {
    final done = widget.status == StageStatus.completed,
        locked = widget.status == StageStatus.locked;
    final color = done
        ? const Color(0xff72bca3)
        : locked
        ? widget.theme.soft
        : const Color(0xff348ed5);
    final bottom = done
        ? const Color(0xff418d77)
        : locked
        ? Color.lerp(widget.theme.accent, Colors.white, .48)!
        : const Color(0xff1c63a2);
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Semantics(
      label: ui(
        context,
        'Stage ${widget.stage.order}. ${widget.stage.name}. ${widget.status.name}',
      ),
      hint: ui(
        context,
        locked
            ? UiMessages.m188
            : done
            ? UiMessages.m189
            : UiMessages.m190,
      ),
      button: true,
      onTap: widget.onTap,
      excludeSemantics: true,
      child: Listener(
        onPointerDown: (_) => setState(() => pressed = true),
        onPointerUp: (_) => setState(() => pressed = false),
        onPointerCancel: (_) => setState(() => pressed = false),
        child: TweenAnimationBuilder<double>(
          key: ValueKey('${widget.status}:${widget.current}'),
          tween: Tween(begin: 0, end: 1),
          duration: Duration(milliseconds: reduce ? 0 : 460),
          builder: (c, t, child) => Transform.scale(
            scale:
                1 + (widget.current || done ? math.sin(t * math.pi) * .06 : 0),
            child: child,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              if (widget.current)
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xffd7eaf5),
                      border: Border.all(
                        color: const Color(0xffafd2ec),
                        width: 2,
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 6,
                right: 6,
                top: 9,
                bottom: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: bottom,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: bottom.withValues(alpha: .17),
                        blurRadius: 6,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedPositioned(
                duration: Duration(milliseconds: reduce ? 0 : 100),
                curve: Curves.easeOut,
                top: pressed ? 10 : 3,
                left: 6,
                right: 6,
                height: 76,
                child: FilledButton(
                  key: ValueKey('stage-${widget.stage.id}'),
                  onPressed: widget.onTap,
                  style: FilledButton.styleFrom(
                    backgroundColor: color,
                    foregroundColor: locked
                        ? const Color(0xff73847f)
                        : done
                        ? const Color(0xff174e44)
                        : Colors.white,
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    shape: CircleBorder(
                      side: BorderSide(
                        color: Colors.white.withValues(
                          alpha: locked ? .45 : .32,
                        ),
                        width: 2,
                      ),
                    ),
                    elevation: 0,
                  ),
                  child: Icon(stageIcon(widget.stage.type), size: 32),
                ),
              ),
              if (locked || done)
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: done
                          ? const Color(0xffedf8d8)
                          : const Color(0xfff5eee0),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: done
                            ? const Color(0xff78a365)
                            : const Color(0xffbcc6b7),
                      ),
                    ),
                    child: Icon(
                      done ? Icons.check_rounded : Icons.lock_rounded,
                      size: 14,
                      color: done
                          ? const Color(0xff327663)
                          : const Color(0xff6a7a70),
                    ),
                  ),
                ),
              if (done)
                const Positioned(
                  top: -5,
                  left: -8,
                  width: 104,
                  height: 88,
                  child: IgnorePointer(
                    child: CustomPaint(painter: _CompletionStars()),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompletionStars extends CustomPainter {
  const _CompletionStars();
  @override
  void paint(Canvas canvas, Size s) {
    paintVillageStar(canvas, const Offset(7, 18), 6, const Color(0xffe8b84e));
    paintVillageStar(canvas, const Offset(94, 8), 5, const Color(0xffe8b84e));
  }

  @override
  bool shouldRepaint(_CompletionStars old) => false;
}

class _VillageRoad extends CustomPainter {
  final List<Offset> centers;
  final List<StageStatus> states;
  final VillageTheme theme;
  _VillageRoad(this.centers, this.states, this.theme);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    // Sparse, anchored garden details, not randomly scattered emoji.
    for (var i = 0; i < centers.length; i++) {
      final p = Offset(i.isEven ? size.width - 16 : 18, centers[i].dy - 48);
      canvas.drawOval(
        Rect.fromCenter(center: p, width: 18, height: 7),
        Paint()..color = const Color(0xffd4dfb8),
      );
      canvas.drawLine(
        p,
        p + const Offset(-3, -12),
        Paint()
          ..color = const Color(0xffa4bb8b)
          ..strokeWidth = 2,
      );
      canvas.drawCircle(
        p + const Offset(-3, -14),
        3,
        Paint()
          ..color = i.isEven
              ? const Color(0xffeac18c)
              : const Color(0xffb9cda4),
      );
    }
    for (var i = 0; i < centers.length - 1; i++) {
      final a = centers[i], b = centers[i + 1];
      final dy = b.dy - a.dy;
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(a.dx, a.dy + dy * .52, b.dx, b.dy - dy * .52, b.dx, b.dy);
      final done = states[i] == StageStatus.completed;
      canvas.drawPath(
        path,
        paint
          ..strokeWidth = 25
          ..color = done ? const Color(0xff91c4ab) : const Color(0xffe2d7bf),
      );
      canvas.drawPath(
        path,
        paint
          ..strokeWidth = 18
          ..color = done ? const Color(0xffb9dec7) : const Color(0xfff0e5cc),
      );
      for (final metric in path.computeMetrics()) {
        for (double d = 10; d < metric.length; d += 20) {
          canvas.drawPath(
            metric.extractPath(d, math.min(d + 5, metric.length)),
            paint
              ..strokeWidth = 3
              ..color = Colors.white.withValues(alpha: .8),
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_VillageRoad old) =>
      old.theme.fieldId != theme.fieldId ||
      !_same(old.centers, centers) ||
      !_same(old.states, states);
  bool _same<T>(List<T> a, List<T> b) =>
      a.length == b.length &&
      List.generate(a.length, (i) => a[i] == b[i]).every((e) => e);
}
