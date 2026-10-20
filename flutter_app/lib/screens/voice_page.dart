import '../widgets/common.dart';
import 'interpreter_page.dart';

import 'package:flutter/material.dart';

import '../content.dart';
import '../models/learning.dart';
import '../voice_service.dart';
import '../voice_navigation.dart';
import '../widgets/korean_audio_button.dart';

class VoicePage extends StatefulWidget {
  final VoiceService voice;
  final bool interpreter;
  final String? initialCard;
  const VoicePage({
    super.key,
    required this.voice,
    this.interpreter = false,
    this.initialCard,
  });
  @override
  State<VoicePage> createState() => _VoiceState();
}

class _VoiceState extends State<VoicePage> {
  String selected = allCards.first.id, language = 'ko';
  @override
  void initState() {
    super.initState();
    selected = widget.initialCard ?? allCards.first.id;
    widget.voice.transcript = '';
    widget.voice.status = 'Tap the microphone when you are ready.';
  }

  @override
  void dispose() {
    stopVoiceOnExit(widget.voice);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.voice,
    builder: (context, _) {
      if (widget.interpreter) return InterpreterPage(voice: widget.voice);
      final voice = widget.voice;
      final w = cardFor(selected)!;
      return Scaffold(
        appBar: AppBar(
          title: Text(
            widget.interpreter ? 'Voice interpreter' : 'Recognition comparison',
          ),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                if (widget.interpreter) ...[
                  panel(
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline, color: blue),
                        SizedBox(height: 12),
                        Text(
                          'Translation unavailable',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'A translation API and secure backend are not configured. You can transcribe Korean or English below. No translated result will be generated.',
                        ),
                      ],
                    ),
                  ),
                  gap(),
                  DropdownButtonFormField<String>(
                    initialValue: language,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Speech input language',
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'ko',
                        child: Text('Korean → English (unavailable)'),
                      ),
                      DropdownMenuItem(
                        value: 'en',
                        child: Text('English → Korean (unavailable)'),
                      ),
                    ],
                    onChanged: voice.listening || voice.busy
                        ? null
                        : (v) {
                            voice.stop();
                            setState(() {
                              language = v!;
                              voice.transcript = '';
                            });
                          },
                  ),
                ] else ...[
                  const Text(
                    'Listen and repeat',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                  gap(),
                  const Text(
                    'This compares recognized text with the sentence. It does not measure pronunciation accuracy. Spacing and punctuation are ignored.',
                  ),
                  gap(),
                  DropdownButtonFormField<String>(
                    initialValue: selected,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Practice word',
                    ),
                    items: allCards
                        .map(
                          (w) => DropdownMenuItem(
                            value: w.id,
                            child: Text(
                              '${w.ko} · ${w.en}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(),
                    onChanged: voice.listening || voice.busy
                        ? null
                        : (v) {
                            voice.stop();
                            setState(() {
                              selected = v!;
                              voice.transcript = '';
                            });
                          },
                  ),
                  gap(),
                  panel(
                    Column(
                      children: [
                        Text(
                          w.example,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        gap(),
                        Text(w.translation, textAlign: TextAlign.center),
                        gap(),
                        KoreanAudioButton(
                          voice: voice,
                          text: w.example,
                          label: 'Listen first',
                        ),
                      ],
                    ),
                  ),
                ],
                gap(20),
                const Text(
                  'Microphone audio may be processed by your device’s speech provider. Internet and permission may be required.',
                  style: TextStyle(color: Colors.blueGrey, fontSize: 12),
                ),
                gap(),
                FilledButton.icon(
                  onPressed: voice.busy
                      ? null
                      : voice.listening
                      ? () => voice.stop()
                      : () =>
                            voice.listen(widget.interpreter ? language : 'ko'),
                  icon: Icon(voice.listening ? Icons.stop : Icons.mic_none),
                  label: Text(
                    voice.busy
                        ? 'Preparing…'
                        : voice.listening
                        ? 'Stop microphone'
                        : 'Start microphone',
                  ),
                ),
                gap(),
                Semantics(liveRegion: true, child: Text(voice.status)),
                heading('Recognized text'),
                panel(
                  Text(
                    voice.transcript.isEmpty
                        ? 'Your speech will appear here.'
                        : voice.transcript,
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
                if (!widget.interpreter && voice.transcript.isNotEmpty) ...[
                  heading('Recognition comparison'),
                  Text(
                    normalizeSpeech(voice.transcript) ==
                            normalizeSpeech(w.example)
                        ? 'The recognized text matches the target sentence.'
                        : 'The recognized text differs. Listen again and try once more.',
                  ),
                  gap(),
                  Text('Target: ${w.example}'),
                  Text('Recognized: ${voice.transcript}'),
                ],
                if (widget.interpreter) ...[
                  heading('Translation'),
                  panel(
                    const Text(
                      'Unavailable — no translation service connected.',
                    ),
                  ),
                  gap(),
                  const Text(
                    'For essential phrases, use a lesson or the emergency phrasebook.',
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}
