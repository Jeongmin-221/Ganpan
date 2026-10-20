import 'dart:async';

import 'package:flutter/material.dart';

import '../content.dart';
import '../learning_store.dart';
import '../voice_service.dart';
import '../widgets/sign_photo.dart';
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
    if (!ready) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.title)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final c = empty || done ? null : cards[index];
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(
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
                icon: const Icon(Icons.mic_none),
              ),
            IconButton(
              tooltip: 'Save and exit',
              onPressed: busy
                  ? null
                  : () => Navigator.popUntil(context, (route) => route.isFirst),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        bottomNavigationBar: c == null
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: busy ? null : () => judge(false),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Review again'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: busy ? null : () => judge(true),
                          icon: const Icon(Icons.check),
                          label: Text(c.isSign ? 'I know' : 'I know this'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              children: [
                if (!empty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: LinearProgressIndicator(
                      value: index / cards.length,
                      minHeight: 4,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                if (undoAvailable)
                  Material(
                    color: const Color(0xffeaf3fb),
                    child: ListTile(
                      dense: true,
                      title: const Text(
                        'Judgment saved · undo within 5 seconds',
                      ),
                      trailing: TextButton(
                        onPressed: busy ? null : undo,
                        child: const Text('Undo'),
                      ),
                    ),
                  ),
                if (widget.store.warning != null)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(widget.store.warning!),
                  ),
                Expanded(
                  child: empty
                      ? const Center(child: Text('No cards in this lesson.'))
                      : done
                      ? ListView(
                          padding: const EdgeInsets.all(24),
                          children: [
                            const Icon(
                              Icons.task_alt,
                              size: 72,
                              color: Color(0xff2c7a55),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'A little win today.',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${cards.length} cards practiced.\n${session!.results.where((r) => r['result'] == 'known').length} marked as known · ${session!.results.where((r) => r['result'] == 'review').length} to review',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            FilledButton(
                              onPressed: () => Navigator.popUntil(
                                context,
                                (route) => route.isFirst,
                              ),
                              child: const Text('Back to home'),
                            ),
                          ],
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                          children: [
                            Text(
                              c!.isSign ? c.context : c.category,
                              style: const TextStyle(
                                color: Colors.blueGrey,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 12),
                            GestureDetector(
                              key: const ValueKey('learning-card'),
                              onTap: busy
                                  ? null
                                  : () => setState(() => revealed = true),
                              onHorizontalDragUpdate: busy
                                  ? null
                                  : (d) => setState(() => drag += d.delta.dx),
                              onHorizontalDragCancel: () =>
                                  setState(() => drag = 0),
                              onHorizontalDragEnd: busy
                                  ? null
                                  : (d) {
                                      if (drag.abs() > 85 ||
                                          d.velocity.pixelsPerSecond.dx.abs() >
                                              650) {
                                        judge(
                                          drag == 0
                                              ? d.velocity.pixelsPerSecond.dx >
                                                    0
                                              : drag > 0,
                                        );
                                      } else {
                                        setState(() => drag = 0);
                                      }
                                    },
                              child: AnimatedContainer(
                                duration: Duration(
                                  milliseconds:
                                      widget.store.settings['reduceMotion'] ==
                                          true
                                      ? 0
                                      : 180,
                                ),
                                transform: Matrix4.translationValues(drag, 0, 0)
                                  ..rotateZ(drag / 2400),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(22),
                                  child: ColoredBox(
                                    color: Colors.white,
                                    child: Column(
                                      children: [
                                        if (c.isSign)
                                          Stack(
                                            children: [
                                              SignPhoto(
                                                card: c,
                                                height: revealed ? 180 : 250,
                                              ),
                                              Positioned(
                                                left: 14,
                                                top: 14,
                                                child: Chip(label: Text(c.ko)),
                                              ),
                                            ],
                                          ),
                                        if (drag.abs() > 20)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 12,
                                            ),
                                            child: Text(
                                              drag > 0
                                                  ? 'I KNOW →'
                                                  : '← REVIEW AGAIN',
                                              style: TextStyle(
                                                fontWeight: FontWeight.w800,
                                                color: drag > 0
                                                    ? const Color(0xff2c7a55)
                                                    : const Color(0xffa45e08),
                                              ),
                                            ),
                                          ),
                                        Padding(
                                          padding: const EdgeInsets.all(20),
                                          child: Column(
                                            children: [
                                              Text(
                                                c.ko,
                                                style: const TextStyle(
                                                  fontSize: 32,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              if (revealed) ...[
                                                if (widget
                                                        .store
                                                        .settings['roman'] ==
                                                    true)
                                                  Text(
                                                    c.roman,
                                                    style: const TextStyle(
                                                      color: Colors.blueGrey,
                                                    ),
                                                  ),
                                                const SizedBox(height: 12),
                                                Text(
                                                  c.en,
                                                  style: const TextStyle(
                                                    fontSize: 23,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                if (c.note.isNotEmpty) ...[
                                                  const SizedBox(height: 12),
                                                  Text(c.note),
                                                ],
                                                const SizedBox(height: 16),
                                                Text(
                                                  c.example,
                                                  style: const TextStyle(
                                                    fontSize: 20,
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                Text(c.translation),
                                                TextButton.icon(
                                                  onPressed: () => widget.voice
                                                      .say(c.example),
                                                  icon: const Icon(
                                                    Icons.volume_up_outlined,
                                                  ),
                                                  label: const Text(
                                                    'Listen to sentence',
                                                  ),
                                                ),
                                              ] else
                                                TextButton(
                                                  onPressed: busy
                                                      ? null
                                                      : () => setState(
                                                          () => revealed = true,
                                                        ),
                                                  child: const Text(
                                                    'Reveal meaning',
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
                            const SizedBox(height: 10),
                            TextButton.icon(
                              onPressed: () => widget.voice.say(c.ko),
                              icon: const Icon(Icons.volume_up_outlined),
                              label: const Text('Listen'),
                            ),
                            ListenableBuilder(
                              listenable: widget.voice,
                              builder: (_, _) => Text(
                                widget.voice.status,
                                style: const TextStyle(
                                  color: Colors.blueGrey,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Swipe right: I know · Swipe left: Review again',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blueGrey,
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
    );
  }
}
