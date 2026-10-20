import 'dart:async';

import 'package:flutter/material.dart';

import '../content.dart';
import '../learning_store.dart';
import '../voice_service.dart';
import '../widgets/sign_photo.dart';

class PhotoLesson extends StatefulWidget {
  final LearningStore store;
  final VoiceService voice;
  final List<Word> items;
  final String title;
  const PhotoLesson({
    super.key,
    required this.store,
    required this.voice,
    required this.items,
    this.title = 'Sign lesson',
  });
  @override
  State<PhotoLesson> createState() => _PhotoLessonState();
}

class _PhotoLessonState extends State<PhotoLesson> {
  int index = 0;
  bool revealed = false, busy = false;
  double drag = 0;
  int? undoIndex;
  Map<String, String>? undoMarks;
  DateTime? until;
  Timer? timer;
  @override
  void dispose() {
    timer?.cancel();
    widget.voice.stop();
    super.dispose();
  }

  Future<void> judge(bool known) async {
    if (busy || index >= widget.items.length) return;
    setState(() {
      busy = true;
      drag = known ? 420 : -420;
    });
    final old = Map<String, String>.from(widget.store.marks);
    final previous = index;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    await widget.voice.stop();
    await Future<void>.delayed(
      reduceMotion ? Duration.zero : const Duration(milliseconds: 180),
    );
    if (!mounted) return;
    await widget.store.mark(widget.items[index].id, known ? 'known' : 'review');
    if (!mounted) return;
    timer?.cancel();
    setState(() {
      index++;
      revealed = false;
      drag = 0;
      busy = false;
      undoIndex = previous;
      undoMarks = old;
      until = DateTime.now().add(const Duration(seconds: 5));
    });
    timer = Timer(const Duration(seconds: 5), () {
      if (mounted) {
        setState(() {
          undoIndex = null;
          undoMarks = null;
        });
      }
    });
  }

  Future<void> undo() async {
    if (busy ||
        undoIndex == null ||
        until == null ||
        !DateTime.now().isBefore(until!)) {
      return;
    }
    setState(() => busy = true);
    timer?.cancel();
    widget.store.marks
      ..clear()
      ..addAll(undoMarks!);
    await widget.store.save();
    if (!mounted) return;
    setState(() {
      index = undoIndex!;
      undoIndex = null;
      undoMarks = null;
      revealed = false;
      busy = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final done = index >= widget.items.length;
    final empty = widget.items.isEmpty;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          empty
              ? widget.title
              : done
              ? 'Lesson complete'
              : '${index + 1} of ${widget.items.length}',
        ),
        actions: [
          IconButton(
            tooltip: 'Save and exit',
            onPressed: busy ? null : () => Navigator.pop(context),
            icon: const Icon(Icons.close),
          ),
        ],
      ),
      bottomNavigationBar: empty || done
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
                        label: const Text('I know'),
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
                    value: index / widget.items.length,
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              if (undoIndex != null)
                Material(
                  color: const Color(0xffeaf3fb),
                  child: ListTile(
                    dense: true,
                    title: const Text('Judgment saved · undo within 5 seconds'),
                    trailing: TextButton(
                      onPressed: busy ? null : undo,
                      child: const Text('Undo'),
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
                            '${widget.items.length} signs practiced.',
                            textAlign: TextAlign.center,
                          ),
                          if (widget.store.warning != null)
                            Text(widget.store.warning!),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Back to home'),
                          ),
                        ],
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                        children: [
                          Text(
                            widget.items[index].context,
                            style: const TextStyle(
                              color: Colors.blueGrey,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 12),
                          GestureDetector(
                            key: const ValueKey('learning-card'),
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
                                            ? d.velocity.pixelsPerSecond.dx > 0
                                            : drag > 0,
                                      );
                                    } else {
                                      setState(() => drag = 0);
                                    }
                                  },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              transform: Matrix4.translationValues(drag, 0, 0)
                                ..rotateZ(drag / 2400),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(22),
                                child: ColoredBox(
                                  color: Colors.white,
                                  child: Column(
                                    children: [
                                      Stack(
                                        children: [
                                          SignPhoto(
                                            card: widget.items[index],
                                            height: revealed ? 180 : 250,
                                          ),
                                          Positioned(
                                            left: 14,
                                            top: 14,
                                            child: Chip(
                                              label: Text(
                                                widget.items[index].ko,
                                              ),
                                            ),
                                          ),
                                          if (drag.abs() > 20)
                                            Positioned(
                                              left: 24,
                                              top: 80,
                                              child: Chip(
                                                label: Text(
                                                  drag > 0
                                                      ? 'I KNOW →'
                                                      : '← REVIEW AGAIN',
                                                ),
                                                backgroundColor: drag > 0
                                                    ? const Color(0xffd9f2e4)
                                                    : const Color(0xffffead0),
                                              ),
                                            ),
                                        ],
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(20),
                                        child: Column(
                                          children: [
                                            Text(
                                              widget.items[index].ko,
                                              style: const TextStyle(
                                                fontSize: 32,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            if (revealed) ...[
                                              Text(
                                                widget.items[index].roman,
                                                style: const TextStyle(
                                                  color: Colors.blueGrey,
                                                ),
                                              ),
                                              const SizedBox(height: 12),
                                              Text(
                                                widget.items[index].en,
                                                style: const TextStyle(
                                                  fontSize: 23,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const SizedBox(height: 12),
                                              Text(widget.items[index].note),
                                              const SizedBox(height: 16),
                                              Text(
                                                widget.items[index].example,
                                                style: const TextStyle(
                                                  fontSize: 20,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                widget.items[index].translation,
                                              ),
                                              TextButton.icon(
                                                onPressed: () =>
                                                    widget.voice.say(
                                                      widget
                                                          .items[index]
                                                          .example,
                                                    ),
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
                            onPressed: () =>
                                widget.voice.say(widget.items[index].ko),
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
    );
  }
}
