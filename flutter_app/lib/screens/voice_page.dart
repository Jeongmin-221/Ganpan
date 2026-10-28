import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';
import '../l10n/content_localization.dart';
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
    widget.voice.status = UiMessages.m508;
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
        appBar: GanpanAppBar(
          context: context,
          title: LText(widget.interpreter ? UiMessages.m509 : UiMessages.m454),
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
                        LText(
                          UiMessages.m510,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 8),
                        LText(UiMessages.m511),
                      ],
                    ),
                  ),
                  gap(),
                  DropdownButtonFormField<String>(
                    initialValue: language,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: ui(context, UiMessages.m512),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'ko',
                        child: LText(UiMessages.m513),
                      ),
                      DropdownMenuItem(
                        value: 'en',
                        child: LText(UiMessages.m514),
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
                  const LText(
                    UiMessages.m515,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                  gap(),
                  const LText(UiMessages.m516),
                  gap(),
                  DropdownButtonFormField<String>(
                    initialValue: selected,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: ui(context, UiMessages.m517),
                    ),
                    items: allCards
                        .map(
                          (w) => DropdownMenuItem(
                            value: w.id,
                            child: LText(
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
                        LText(
                          w.example,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        gap(),
                        Text(
                          exampleMeaning(context, w),
                          textAlign: TextAlign.center,
                        ),
                        gap(),
                        KoreanAudioButton(
                          voice: voice,
                          text: w.example,
                          label: UiMessages.m518,
                        ),
                      ],
                    ),
                  ),
                ],
                gap(20),
                const LText(
                  UiMessages.m519,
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
                  label: LText(
                    voice.busy
                        ? UiMessages.m520
                        : voice.listening
                        ? UiMessages.m329
                        : UiMessages.m521,
                  ),
                ),
                gap(),
                Semantics(liveRegion: true, child: LText(voice.status)),
                heading(UiMessages.m522),
                panel(
                  LText(
                    voice.transcript.isEmpty
                        ? UiMessages.m523
                        : voice.transcript,
                    style: const TextStyle(fontSize: 22),
                  ),
                ),
                if (!widget.interpreter && voice.transcript.isNotEmpty) ...[
                  heading(UiMessages.m454),
                  LText(
                    normalizeSpeech(voice.transcript) ==
                            normalizeSpeech(w.example)
                        ? UiMessages.m524
                        : UiMessages.m525,
                  ),
                  gap(),
                  LText('Target: ${w.example}'),
                  LText('Recognized: ${voice.transcript}'),
                ],
                if (widget.interpreter) ...[
                  heading(UiMessages.m336),
                  panel(const LText(UiMessages.m527)),
                  gap(),
                  const LText(UiMessages.m528),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );
}
