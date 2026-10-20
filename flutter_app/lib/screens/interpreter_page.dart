import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../travel/travel_store.dart';
import '../widgets/translation_credit.dart';

import '../voice_service.dart';
import '../voice_navigation.dart';
import '../widgets/cozy_widgets.dart';
import '../translation/translation_service.dart';

class InterpreterPage extends StatefulWidget {
  final VoiceService voice;
  final TranslationEngine? engine;
  final bool embedded;
  const InterpreterPage({
    super.key,
    required this.voice,
    this.engine,
    this.embedded = false,
  });
  @override
  State<InterpreterPage> createState() => _InterpreterState();
}

class _InterpreterState extends State<InterpreterPage> {
  late final translation = TranslationController(engine: widget.engine);
  final input = TextEditingController();
  bool saving = false;
  Future<void> save(TranslationResult result) async {
    if (saving) return;
    setState(() => saving = true);
    try {
      final book = TravelStore(await SharedPreferences.getInstance());
      final outcome = await book.add(result.ko, result.en);
      notice(
        outcome == PhraseSave.saved
            ? UiMessages.m314
            : outcome == PhraseSave.duplicate
            ? UiMessages.m315
            : book.warning ?? UiMessages.m316,
      );
      book.dispose();
    } catch (_) {
      notice(UiMessages.m316);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  void dispose() {
    stopVoiceOnExit(widget.voice);
    translation.dispose();
    input.dispose();
    super.dispose();
  }

  void notice(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: LText(text)));
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([translation, widget.voice]),
    builder: (context, _) {
      final t = translation, voice = widget.voice, result = t.result;
      return Scaffold(
        appBar: widget.embedded
            ? null
            : GanpanAppBar(
                context: context,
                title: const LText(UiMessages.m317),
                actions: [
                  IconButton(
                    tooltip: ui(context, UiMessages.m318),
                    onPressed: () => showTranslationInfo(context),
                    icon: const Icon(Icons.info_outline),
                  ),
                ],
              ),
        body: SafeArea(
          top: !widget.embedded,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                key: const PageStorageKey('interpreter-scroll'),
                padding: const EdgeInsets.all(20),
                children: [
                  if (widget.embedded)
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton(
                        tooltip: ui(context, UiMessages.m318),
                        onPressed: () => showTranslationInfo(context),
                        icon: const Icon(Icons.info_outline),
                      ),
                    ),
                  const CozyHeader(
                    eyebrow: UiMessages.m319,
                    title: UiMessages.m320,
                    subtitle: UiMessages.m321,
                    art: 'book',
                  ),
                  LText(t.engine.supported ? UiMessages.m322 : UiMessages.m323),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: LText(
                          t.fromKorean ? UiMessages.m324 : UiMessages.m325,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: ui(context, UiMessages.m326),
                        onPressed: () {
                          voice.stop();
                          t.swap();
                          input.clear();
                          voice.transcript = '';
                        },
                        icon: const Icon(Icons.swap_horiz),
                      ),
                    ],
                  ),
                  TextField(
                    controller: input,
                    maxLength: 1000,
                    minLines: 3,
                    maxLines: 6,
                    decoration: InputDecoration(
                      labelText: ui(
                        context,
                        t.fromKorean ? UiMessages.m327 : UiMessages.m328,
                      ),
                      border: const OutlineInputBorder(),
                    ),
                    onChanged: (_) => t.invalidate(),
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton.icon(
                        onPressed: voice.listening
                            ? () => voice.stop()
                            : () {
                                voice.transcript = '';
                                voice.listen(t.fromKorean ? 'ko' : 'en');
                              },
                        icon: Icon(
                          voice.listening ? Icons.stop : Icons.mic_none,
                        ),
                        label: LText(
                          voice.listening ? UiMessages.m329 : UiMessages.m330,
                        ),
                      ),
                      if (voice.transcript.isNotEmpty)
                        OutlinedButton(
                          onPressed: () {
                            input.text = voice.transcript.take(1000);
                            t.invalidate();
                          },
                          child: const LText(UiMessages.m331),
                        ),
                    ],
                  ),
                  if (voice.transcript.isNotEmpty)
                    SelectableText(
                      uiMessage(context, 'Recognized: {p0}', [
                        voice.transcript,
                      ]),
                    ),
                  LText(
                    voice.status,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const LText(UiMessages.m333, style: TextStyle(fontSize: 12)),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: t.busy || !t.engine.supported
                        ? null
                        : () {
                            voice.stop();
                            t.translate(input.text);
                          },
                    child: LText(t.busy ? UiMessages.m334 : UiMessages.m335),
                  ),
                  if (t.busy) const LinearProgressIndicator(),
                  Semantics(liveRegion: true, child: LText(t.status)),
                  if (result != null) ...[
                    const CozySection(UiMessages.m336),
                    CozySurface(
                      child: SelectableText(
                        result.translated,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    const TranslationCredit(),
                    Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: saving ? null : () => save(result),
                          icon: const Icon(Icons.bookmark_add_outlined),
                          label: LText(
                            saving ? UiMessages.m221 : UiMessages.m337,
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => result.fromKorean
                              ? voice.sayEnglish(result.translated)
                              : voice.say(result.translated),
                          icon: Icon(
                            voice.active(result.translated)
                                ? Icons.stop_circle_outlined
                                : Icons.volume_up_outlined,
                          ),
                          label: const LText(UiMessages.m338),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            try {
                              await Clipboard.setData(
                                ClipboardData(text: result.translated),
                              );
                              notice(UiMessages.m339);
                            } catch (_) {
                              notice(UiMessages.m340);
                            }
                          },
                          icon: const Icon(Icons.copy),
                          label: const LText(UiMessages.m341),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

extension on String {
  String take(int count) => length > count ? substring(0, count) : this;
}
