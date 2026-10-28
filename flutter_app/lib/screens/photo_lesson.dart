import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';
import '../l10n/content_localization.dart';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';

import '../content.dart';
import '../learning_store.dart';
import '../voice_service.dart';
import '../voice_navigation.dart';
import '../widgets/korean_audio_button.dart';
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
  final bool returnToCaller;
  const PhotoLesson({
    super.key,
    required this.store,
    required this.voice,
    required this.items,
    this.title = UiMessages.m391,
    this.mode = 'learn',
    this.sessionId,
    this.returnToCaller = false,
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
  void finishNavigation() {
    if (widget.returnToCaller) {
      Navigator.pop(context);
    } else {
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }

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
    stopVoiceOnExit(widget.voice);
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
        appBar: GanpanAppBar(context: context, title: LText(widget.title)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: GanpanAppBar(
          context: context,
          leading: IconButton(
            tooltip: ui(context, UiMessages.m392),
            onPressed: busy ? null : finishNavigation,
            icon: const Icon(Icons.close_rounded),
          ),
          title: LText(
            empty
                ? widget.title
                : done
                ? UiMessages.m393
                : '${index + 1} of ${cards.length}',
          ),
          actions: [
            if (c != null)
              IconButton(
                tooltip: ui(context, UiMessages.m394),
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
                            label: const LText(UiMessages.m395),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: busy ? null : () => judge(true),
                            icon: const Icon(Icons.check_rounded, size: 20),
                            label: LText(
                              c.isSign ? UiMessages.m396 : UiMessages.m397,
                            ),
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
                              child: LText(
                                UiMessages.m398,
                                style: TextStyle(fontSize: 13),
                              ),
                            ),
                            TextButton(
                              onPressed: busy ? null : undo,
                              child: const LText(UiMessages.m399),
                            ),
                          ],
                        ),
                      ),
                    ),
                  if (widget.store.warning != null)
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: LText(
                        widget.store.warning!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  Expanded(
                    child: empty
                        ? const Center(child: LText(UiMessages.m400))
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
                              LText(
                                UiMessages.m401,
                                textAlign: TextAlign.center,
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall,
                              ),
                              const SizedBox(height: 12),
                              LText(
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
                                    label: LText(
                                      '${session!.results.where((r) => r['result'] == 'known').length} known',
                                    ),
                                  ),
                                  Chip(
                                    avatar: const Icon(Icons.refresh, size: 18),
                                    label: LText(
                                      '${session!.results.where((r) => r['result'] == 'review').length} to review',
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              Center(
                                child: FilledButton(
                                  onPressed: finishNavigation,
                                  child: const LText(UiMessages.m404),
                                ),
                              ),
                            ],
                          )
                        : ListView(
                            controller: cardScroll,
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                            children: [
                              LText(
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
                                                      child: LText(
                                                        widget.mode ==
                                                                UiMessages
                                                                    .x61e62b213a
                                                            ? UiMessages.m405
                                                            : UiMessages.m406,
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
                                                child: LText(
                                                  drag > 0
                                                      ? UiMessages.m407
                                                      : UiMessages.m408,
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
                                                        child: LText(
                                                          c.ko,
                                                          style:
                                                              Theme.of(context)
                                                                  .textTheme
                                                                  .headlineLarge,
                                                        ),
                                                      ),
                                                      KoreanAudioButton(
                                                        voice: widget.voice,
                                                        text: c.ko,
                                                        label: UiMessages.m409,
                                                        iconOnly: true,
                                                      ),
                                                    ],
                                                  ),
                                                  if (revealed) ...[
                                                    if (widget
                                                            .store
                                                            .settings['roman'] ==
                                                        true)
                                                      LText(
                                                        c.roman,
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .bodySmall,
                                                      ),
                                                    const SizedBox(height: 12),
                                                    LText(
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
                                                      Text(
                                                        contentText(
                                                          context,
                                                          c.id,
                                                          'note',
                                                          c.note,
                                                        ),
                                                      ),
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
                                                            LText(
                                                              UiMessages.m410,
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
                                                            LText(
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
                                                            LText(
                                                              c.translation,
                                                              style:
                                                                  Theme.of(
                                                                        context,
                                                                      )
                                                                      .textTheme
                                                                      .bodySmall,
                                                            ),
                                                            KoreanAudioButton(
                                                              voice:
                                                                  widget.voice,
                                                              text: c.example,
                                                              label: UiMessages
                                                                  .m242,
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
                                                        label: const LText(
                                                          UiMessages.m411,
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
                                const LText(
                                  UiMessages.m412,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xff657382),
                                  ),
                                ),
                              ListenableBuilder(
                                listenable: widget.voice,
                                builder: (_, _) =>
                                    widget.voice.status == UiMessages.m075 ||
                                        widget.voice.status == UiMessages.m105
                                    ? const SizedBox.shrink()
                                    : Padding(
                                        padding: const EdgeInsets.only(top: 12),
                                        child: LText(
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
