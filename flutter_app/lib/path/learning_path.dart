import 'package:flutter/material.dart';

import '../voice_service.dart';
import 'curriculum.dart';
import 'path_store.dart';
import 'stage_lesson.dart';

IconData stageIcon(ExerciseType type) => switch (type) {
  ExerciseType.sign => Icons.storefront_rounded,
  ExerciseType.word => Icons.translate_rounded,
  ExerciseType.listening => Icons.headphones_rounded,
  ExerciseType.sentence => Icons.short_text_rounded,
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
  bool opening = false;
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  Future<void> open(LearningStage s) async {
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
      focusStage(200.0 + 260 * (MediaQuery.textScalerOf(context).scale(1) - 1));
    }
  }

  void focusStage(double extent) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scroll.hasClients) return;
      final index = widget.store.next(widget.store.fieldId).order - 1;
      scroll.animateTo(
        (index * extent).clamp(0, scroll.position.maxScrollExtent),
        duration: Duration(
          milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 250,
        ),
        curve: Curves.easeOut,
      );
    });
  }

  bool initial = true;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.store,
    builder: (c, _) {
      final store = widget.store;
      final field = learningFields.firstWhere((f) => f.id == store.fieldId);
      final stages = stagesFor(field.id);
      final current = store.next(field.id);
      final count = stages.where((s) => store.completed.contains(s.id)).length;
      final extent =
          200.0 + 260 * (MediaQuery.textScalerOf(context).scale(1) - 1);
      if (initial) {
        initial = false;
        focusStage(extent);
      }
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  key: ValueKey(field.id),
                  initialValue: field.id,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Your learning field',
                  ),
                  items: learningFields
                      .map(
                        (f) => DropdownMenuItem(
                          value: f.id,
                          child: Text(
                            f.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (id) async {
                    if (id == null) return;
                    await store.selectField(id);
                    focusStage(extent);
                  },
                ),
                const SizedBox(height: 12),
                Text(
                  '$count / ${stages.length} stages complete',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: count / stages.length,
                  borderRadius: BorderRadius.circular(8),
                ),
                if (store.warning != null)
                  Text(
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
              builder: (c, constraints) => SingleChildScrollView(
                key: const PageStorageKey('learn-scroll'),
                controller: scroll,
                padding: const EdgeInsets.only(top: 12, bottom: 30),
                child: CustomPaint(
                  painter: _PathPainter(count: stages.length, extent: extent),
                  child: Column(
                    children: [
                      for (var i = 0; i < stages.length; i++)
                        SizedBox(
                          height: extent,
                          child: Align(
                            alignment: Alignment(_offset(i), 0),
                            child: SizedBox(
                              width: 190,
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (stages[i].id == current.id)
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 6),
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: const Color(0xffe1eeff),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: const Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 4,
                                          ),
                                          child: Text(
                                            'YOUR NEXT STEP',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: Color(0xff185e9b),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  Semantics(
                                    label:
                                        'Stage ${i + 1}. ${stages[i].name}. ${store.status(stages[i]).name}',
                                    button: true,
                                    enabled:
                                        !store.recoveryRequired &&
                                        store.status(stages[i]) !=
                                            StageStatus.locked,
                                    onTap:
                                        store.recoveryRequired ||
                                            store.status(stages[i]) ==
                                                StageStatus.locked
                                        ? null
                                        : () => open(stages[i]),
                                    excludeSemantics: true,
                                    child: AnimatedScale(
                                      scale: stages[i].id == current.id
                                          ? 1.06
                                          : 1,
                                      duration: Duration(
                                        milliseconds:
                                            MediaQuery.disableAnimationsOf(
                                              context,
                                            )
                                            ? 0
                                            : 180,
                                      ),
                                      child: SizedBox(
                                        width: 76,
                                        height: 76,
                                        child: FilledButton(
                                          key: ValueKey(
                                            'stage-${stages[i].id}',
                                          ),
                                          style: FilledButton.styleFrom(
                                            shape: const CircleBorder(),
                                            padding: EdgeInsets.zero,
                                            backgroundColor:
                                                store.status(stages[i]) ==
                                                    StageStatus.completed
                                                ? const Color(0xff1e8477)
                                                : const Color(0xff287ac6),
                                            disabledBackgroundColor:
                                                const Color(0xffe0e6ee),
                                            elevation:
                                                store.status(stages[i]) ==
                                                    StageStatus.locked
                                                ? 0
                                                : 3,
                                          ),
                                          onPressed:
                                              store.recoveryRequired ||
                                                  store.status(stages[i]) ==
                                                      StageStatus.locked
                                              ? null
                                              : () => open(stages[i]),
                                          child: Icon(
                                            store.status(stages[i]) ==
                                                    StageStatus.completed
                                                ? Icons.check_rounded
                                                : store.status(stages[i]) ==
                                                      StageStatus.locked
                                                ? Icons.lock_outline_rounded
                                                : stageIcon(stages[i].type),
                                            size: 32,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    stages[i].name,
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge,
                                  ),
                                  Text(
                                    store.status(stages[i]) ==
                                            StageStatus.inProgress
                                        ? 'Continue'
                                        : store.status(stages[i]) ==
                                              StageStatus.completed
                                        ? 'Completed · practice again'
                                        : store.status(stages[i]) ==
                                              StageStatus.locked
                                        ? 'Complete the previous stage'
                                        : '${stages[i].questions.length} questions',
                                    textAlign: TextAlign.center,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ),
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
  );
}

double _offset(int i) => [0.0, -.65, -.35, .65, .3][i % 5];

class _PathPainter extends CustomPainter {
  final int count;
  final double extent;
  _PathPainter({required this.count, required this.extent});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xffdce7f3)
      ..strokeWidth = 8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    double x(int i) => size.width / 2 + _offset(i) * (size.width - 190) / 2;
    for (var i = 0; i < count - 1; i++) {
      final y = extent * i + extent / 2;
      canvas.drawPath(
        Path()
          ..moveTo(x(i), y)
          ..cubicTo(
            x(i),
            y + extent * .55,
            x(i + 1),
            y + extent * .45,
            x(i + 1),
            y + extent,
          ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_PathPainter old) =>
      old.count != count || old.extent != extent;
}
