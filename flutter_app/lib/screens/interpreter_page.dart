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
  const InterpreterPage({super.key, required this.voice, this.engine});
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
            ? 'Saved in Travel Vocabulary.'
            : outcome == PhraseSave.duplicate
            ? 'Already in Travel Vocabulary.'
            : book.warning ?? 'Could not save. Please retry.',
      );
      book.dispose();
    } catch (_) {
      notice('Could not save. Please retry.');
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
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([translation, widget.voice]),
    builder: (context, _) {
      final t = translation, voice = widget.voice, result = t.result;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Interpreter'),
          actions: [
            IconButton(
              tooltip: 'About translation',
              onPressed: () => showTranslationInfo(context),
              icon: const Icon(Icons.info_outline),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 680),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const CozyHeader(
                    eyebrow: 'WORDS FOR YOUR JOURNEY',
                    title: 'A little understanding',
                    subtitle: 'Korean ↔ English',
                    art: 'book',
                  ),
                  Text(
                    t.engine.supported
                        ? 'First use downloads language models over Wi-Fi. Afterwards translation works offline. Text is translated on this device.'
                        : 'Translation unavailable — Android app required. Text input and device speech tools remain available; no translation is generated on Web.',
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          t.fromKorean
                              ? 'Korean → English'
                              : 'English → Korean',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Switch languages',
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
                      labelText: t.fromKorean ? 'Korean text' : 'English text',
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
                        label: Text(
                          voice.listening ? 'Stop microphone' : 'Voice input',
                        ),
                      ),
                      if (voice.transcript.isNotEmpty)
                        OutlinedButton(
                          onPressed: () {
                            input.text = voice.transcript.take(1000);
                            t.invalidate();
                          },
                          child: const Text('Use recognized text'),
                        ),
                    ],
                  ),
                  if (voice.transcript.isNotEmpty)
                    SelectableText('Recognized: ${voice.transcript}'),
                  Text(
                    voice.status,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Text(
                    'Microphone input uses your device speech provider and may require permission and internet.',
                    style: TextStyle(fontSize: 12),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: t.busy || !t.engine.supported
                        ? null
                        : () {
                            voice.stop();
                            t.translate(input.text);
                          },
                    child: Text(
                      t.busy
                          ? 'Preparing / translating…'
                          : 'Translate with Google',
                    ),
                  ),
                  if (t.busy) const LinearProgressIndicator(),
                  Semantics(liveRegion: true, child: Text(t.status)),
                  if (result != null) ...[
                    const CozySection('Translation'),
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
                          label: Text(saving ? 'Saving…' : 'Save expression'),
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
                          label: const Text('Read translation'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            try {
                              await Clipboard.setData(
                                ClipboardData(text: result.translated),
                              );
                              notice('Translation copied.');
                            } catch (_) {
                              notice(
                                'Copy failed. Select the translation to copy manually.',
                              );
                            }
                          },
                          icon: const Icon(Icons.copy),
                          label: const Text('Copy'),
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
