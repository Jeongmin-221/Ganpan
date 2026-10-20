import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

import '../content.dart';
import '../learning_store.dart';
import '../voice_service.dart';
import '../widgets/sign_photo.dart';
import '../widgets/cozy_widgets.dart';
import '../theme/cozy_tokens.dart';
import 'voice_page.dart';

class PhotoLesson extends StatefulWidget {
  final LearningStore store;
  final VoiceService voice;
  final List<Word> items;
  final String title, mode;
  final String? sessionId;
  const PhotoLesson({
    super.key,
    required this.store,
    required this.voice,
    required this.items,
    this.title = 'Sign lesson',
    this.mode = 'learn',
    this.sessionId,
  });
  @override
  State<PhotoLesson> createState() => _PhotoLessonState();
}

class _PhotoLessonState extends State<PhotoLesson> {
  String? sessionId;
  bool revealed = false, busy = false, ready = false;
  double drag = 0;
  Timer? timer;
  final cardScroll = ScrollController();
  StudySession? get session => widget.store.sessions[sessionId];
  List<Word> get cards =>
      session?.ids.map((id) => cardFor(id)!).toList() ?? widget.items;
  int get index => session?.index ?? 0;
  bool get undoAvailable =>
      sessionId != null && widget.store.canUndo(sessionId!);
  @override
  void initState() {
    super.initState();
    initialize();
  }

  Future<void> initialize() async {
    if (widget.sessionId != null) {
      sessionId = widget.sessionId;
    } else if (widget.items.isNotEmpty) {
      sessionId = (await widget.store.begin(
        widget.items,
        widget.title,
        mode: widget.mode,
      )).id;
    }
    if (mounted) setState(() => ready = true);
  }

  @override
  void dispose() {
    timer?.cancel();
    cardScroll.dispose();
    widget.store.expireUndo();
    widget.voice.stop();
    super.dispose();
  }

  Future<void> judge(bool known) async {
    if (busy || session == null || session!.completed) return;
    timer?.cancel();
    widget.store.expireUndo();
    final reduce =
        MediaQuery.disableAnimationsOf(context) ||
        widget.store.settings['reduceMotion'] == true;
    setState(() {
      busy = true;
      drag = known ? 420 : -420;
    });
    await widget.voice.stop();
    await Future<void>.delayed(
      reduce ? Duration.zero : const Duration(milliseconds: 180),
    );
    if (!mounted) return;
    await widget.store.judgeSession(sessionId!, known ? 'known' : 'review');
    if (!mounted) return;
    if (!reduce) HapticFeedback.selectionClick();
    if (cardScroll.hasClients) cardScroll.jumpTo(0);
    timer?.cancel();
    setState(() {
      revealed = false;
      drag = 0;
      busy = false;
    });
    timer = Timer(const Duration(seconds: 5), () {
      widget.store.expireUndo();
      if (mounted) setState(() {});
    });
  }

  Future<void> undo() async {
    if (busy || !undoAvailable) return;
    setState(() => busy = true);
    timer?.cancel();
    await widget.voice.stop();
    await widget.store.undoSession(sessionId!);
    if (cardScroll.hasClients) cardScroll.jumpTo(0);
    if (mounted) {
      setState(() {
        busy = false;
        revealed = false;
        drag = 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final empty = cards.isEmpty;
    final done = !empty && index >= cards.length;
    final c = empty || done ? null : cards[index];
    final reduce =
        MediaQuery.disableAnimationsOf(context) ||
        widget.store.settings['reduceMotion'] == true;
    final duration = Duration(milliseconds: reduce ? 0 : 180);
    if (!ready) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Save and exit',
            onPressed: busy
                ? null
                : () => Navigator.popUntil(context, (route) => route.isFirst),
            icon: const Icon(Icons.close_rounded),
          ),
          title: Text(
            empty
                ? widget.title
                : done
                ? 'Lesson complete'
                : '${index + 1} of ${cards.length}',
          ),
          actions: [
            if (c != null)
              IconButton(
                tooltip: 'Practice this sentence',
                onPressed: busy
                    ? null
                    : () async {
                        await widget.voice.stop();
                        if (context.mounted) {
                          await Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => VoicePage(
                                voice: widget.voice,
                                initialCard: c.id,
                              ),
                            ),
                          );
                        }
                      },
                icon: const Icon(Icons.mic_none_rounded),
              ),
          ],
          bottom: empty
              ? null
              : PreferredSize(
                  preferredSize: const Size.fromHeight(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: LinearProgressIndicator(
                      value: index / cards.length,
                      minHeight: 3,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
        ),
        bottomNavigationBar: c == null
            ? null
            : SafeArea(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surface,
                    border: Border(
                      top: BorderSide(
                        color: Theme.of(context).colorScheme.outlineVariant
                            .withValues(alpha: .5),
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: busy ? null : () => judge(false),
                            icon: const Icon(Icons.refresh, size: 20),
                            label: const Text('Review again'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: busy ? null : () => judge(true),
                            icon: const Icon(Icons.check_rounded, size: 20),
                            label: Text(c.isSign ? 'I know' : 'I know this'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        body: SafeArea(
          top: false,
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: Column(
                children: [
                  if (undoAvailable)
                    Material(
                      color: Theme.of(context).colorScheme.secondaryContainer
                          .withValues(alpha: .5),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 16, right: 8),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Judgment saved · 5s to undo',
                                style: TextStyle(fontSize: 13),
                              ),
                            ),
                            TextButton(
                              onPressed: busy ? null : undo,
                              child: const Text('Undo'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (widget.store.warning != null)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        widget.store.warning!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  Expanded(
                    child: empty
                        ? const Center(child: Text('No cards in this lesson.'))
                        : done
                        ? ListView(
                            padding: const EdgeInsets.all(24),
                            children: [
                              const SizedBox(height: 24),
                              const Icon(
                                Icons.task_alt_rounded,
                                size: 56,
                                color: Color(0xff2c7a55),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'A little win today.',
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '${cards.length} cards practiced',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 20),
                              Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 16,
                                runSpacing: 8,
                                children: [
                                  Chip(
                                    avatar: const Icon(Icons.check, size: 18),
                                    label: Text(
                                      '${session!.results.where((r) => r['result'] == 'known').length} known',
                                    ),
                                  ),
                                  Chip(
                                    avatar: const Icon(Icons.refresh, size: 18),
                                    label: Text(
                                      '${session!.results.where((r) => r['result'] == 'review').length} to review',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              Center(
                                child: FilledButton(
                                  onPressed: () => Navigator.popUntil(
                                    context,
                                    (route) => route.isFirst,
                                  ),
                                  child: const Text('Done'),
                                ),
                              ),
                            ],
                          )
                        : ListView(
                            controller: cardScroll,
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                            children: [
                              Text(
                                c!.isSign ? c.context : c.category,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              const SizedBox(height: 12),
                              GestureDetector(
                                key: const ValueKey('learning-card'),
                                onTap: busy
                                    ? null
                                    : () => setState(() => revealed = true),
                                onHorizontalDragUpdate: busy
                                    ? null
                                    : (details) => setState(
                                        () => drag += details.delta.dx,
                                      ),
                                onHorizontalDragCancel: () =>
                                    setState(() => drag = 0),
                                onHorizontalDragEnd: busy
                                    ? null
                                    : (details) {
                                        if (drag.abs() > 85 ||
                                            details.velocity.pixelsPerSecond.dx
                                                    .abs() >
                                                650) {
                                          judge(
                                            drag == 0
                                                ? details
                                                          .velocity
                                                          .pixelsPerSecond
                                                          .dx >
                                                      0
                                                : drag > 0,
                                          );
                                        } else {
                                          setState(() => drag = 0);
                                        }
                                      },
                                child: AnimatedContainer(
                                  duration: duration,
                                  transform: Matrix4.translationValues(
                                    drag,
                                    0,
                                    0,
                                  )..rotateZ(drag / 2400),
                                  child: AnimatedSwitcher(
                                    duration: duration,
                                    transitionBuilder: (child, animation) =>
                                        FadeTransition(
                                          opacity: animation,
                                          child: SlideTransition(
                                            position: Tween(
                                              begin: const Offset(.035, 0),
                                              end: Offset.zero,
                                            ).animate(animation),
                                            child: child,
                                          ),
                                        ),
                                    child: Material(
                                      key: ValueKey('$sessionId-$index'),
                                      color: Theme.of(context)
                                          .colorScheme
                                          .surfaceContainerLowest,
                                      borderRadius: BorderRadius.circular(20),
                                      clipBehavior: Clip.antiAlias,
                                      child: AnimatedSize(
                                        duration: duration,
                                        alignment: Alignment.topCenter,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            if (!c.isSign)
                                              Padding(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                      16,
                                                      16,
                                                      16,
                                                      0,
                                                    ),
                                                child: Row(
                                                  children: [
                                                    const CozyArt(
                                                      kind: 'book',
                                                      size: 42,
                                                    ),
                                                    const SizedBox(width: 12),
                                                    Expanded(
                                                      child: Text(
                                                        widget.mode == 'review'
                                                            ? 'A little memory check'
                                                            : 'A word for your journey',
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .labelLarge,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            if (c.isSign)
                                              SignPhoto(
                                                card: c,
                                                height:
                                                    (MediaQuery.sizeOf(context)
                                                                .height *
                                                            .42)
                                                        .clamp(230.0, 370.0),
                                              ),
                                            if (drag.abs() > 20)
                                              Padding(
                                                padding:
                                                    const EdgeInsets.fromLTRB(
                                                      16,
                                                      12,
                                                      16,
                                                      0,
                                                    ),
                                                child: Text(
                                                  drag > 0
                                                      ? 'I KNOW →'
                                                      : '← REVIEW AGAIN',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w700,
                                                    color: drag > 0
                                                        ? const Color(
                                                            0xff2c7a55,
                                                          )
                                                        : const Color(
                                                            0xffa45e08,
                                                          ),
                                                  ),
                                                ),
                                              ),
                                            Padding(
                                              padding: const EdgeInsets.all(16),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          c.ko,
                                                          style:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .headlineLarge,
                                                        ),
                                                      ),
                                                      IconButton(
                                                        tooltip:
                                                            'Listen to word',
                                                        onPressed: busy
                                                            ? null
                                                            : () => widget.voice
                                                                  .say(c.ko),
                                                        icon: const Icon(
                                                          Icons
                                                              .volume_up_outlined,
                                                          color: blue,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  if (revealed) ...[
                                                    if (widget
                                                            .store
                                                            .settings['roman'] ==
                                                        true)
                                                      Text(
                                                        c.roman,
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .bodySmall,
                                                      ),
                                                    const SizedBox(height: 12),
                                                    Text(
                                                      c.en,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .titleLarge
                                                          ?.copyWith(
                                                            color: blue,
                                                          ),
                                                    ),
                                                    if (c.note.isNotEmpty) ...[
                                                      const SizedBox(
                                                        height: 12,
                                                      ),
                                                      Text(c.note),
                                                    ],
                                                    const SizedBox(height: 20),
                                                    DecoratedBox(
                                                      decoration: BoxDecoration(
                                                        color: CozyColors.mint,
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              12,
                                                            ),
                                                      ),
                                                      child: Padding(
                                                        padding:
                                                            const EdgeInsets.all(
                                                              14,
                                                            ),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                              'Try saying',
                                                              style:
                                                                  Theme.of(
                                                                        context,
                                                                      )
                                                                      .textTheme
                                                                      .labelSmall
                                                                      ?.copyWith(
                                                                        color:
                                                                            blue,
                                                                      ),
                                                            ),
                                                            const SizedBox(
                                                              height: 8,
                                                            ),
                                                            Text(
                                                              c.example,
                                                              style:
                                                                  Theme.of(
                                                                        context,
                                                                      )
                                                                      .textTheme
                                                                      .titleMedium,
                                                            ),
                                                            const SizedBox(
                                                              height: 6,
                                                            ),
                                                            Text(
                                                              c.translation,
                                                              style:
                                                                  Theme.of(
                                                                        context,
                                                                      )
                                                                      .textTheme
                                                                      .bodySmall,
                                                            ),
                                                            TextButton.icon(
                                                              onPressed: () =>
                                                                  widget.voice
                                                                      .say(
                                                                        c.example,
                                                                      ),
                                                              icon: const Icon(
                                                                Icons
                                                                    .volume_up_outlined,
                                                                size: 18,
                                                              ),
                                                              label: const Text(
                                                                'Listen to sentence',
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                  ] else
                                                    Center(
                                                      child: TextButton.icon(
                                                        onPressed: busy
                                                            ? null
                                                            : () => setState(
                                                                () => revealed =
                                                                    true,
                                                              ),
                                                        icon: const Icon(
                                                          Icons
                                                              .touch_app_outlined,
                                                          size: 20,
                                                        ),
                                                        label: const Text(
                                                          'Reveal meaning',
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              if (!revealed)
                                const Text(
                                  'Swipe right to remember · left to review',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xff657382),
                                  ),
                                ),
                              ListenableBuilder(
                                listenable: widget.voice,
                                builder: (_, _) =>
                                    widget.voice.status ==
                                            'Korean audio uses your device voice.' ||
                                        widget.voice.status ==
                                            'Audio and microphone stopped.'
                                    ? const SizedBox.shrink()
                                    : Padding(
                                        padding: const EdgeInsets.only(top: 12),
                                        child: Text(
                                          widget.voice.status,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
