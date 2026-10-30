import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/localization.dart';
import '../l10n/ui_messages.dart';
import '../theme/cozy_tokens.dart';
import '../translation/conversation_controller.dart';
import '../translation/translation_service.dart';
import '../translation/translation_messages.dart';
import '../travel/travel_store.dart';
import '../voice_navigation.dart';
import '../voice_service.dart';
import '../widgets/translation_credit.dart';
import '../widgets/translation_mode_bar.dart';

class InterpreterPage extends StatefulWidget {
  final VoiceService voice;
  final TranslationEngine? engine;
  final bool embedded, active;
  const InterpreterPage({
    super.key,
    required this.voice,
    this.engine,
    this.embedded = false,
    this.active = true,
  });
  @override
  State<InterpreterPage> createState() => _InterpreterState();
}

class _InterpreterState extends State<InterpreterPage> {
  static const autoTtsKey = 'ganpan.interpreter.autoTts.v1';
  late final conversation = ConversationController(
    voice: widget.voice,
    engine: widget.engine,
    canSpeak: () =>
        mounted && widget.active && (ModalRoute.of(context)?.isCurrent ?? true),
  );
  final input = TextEditingController();
  final scroll = ScrollController();
  final focus = FocusNode();
  bool keyboard = false, saving = false;
  int settingsRevision = 0, messageRevision = 0;
  bool rebuildQueued = false;
  Future<void> settingsQueue = Future.value();

  @override
  void initState() {
    super.initState();
    conversation.enabled = widget.active;
    conversation.addListener(changed);
    unawaited(loadSettings());
  }

  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mounted && settingsRevision == 0) {
        conversation.setAutoTts(prefs.getBool(autoTtsKey) ?? true);
      }
    } catch (_) {
      if (mounted) notice(UiMessages.cAutoSaveFailed);
    }
  }

  void setAuto(bool value) {
    settingsRevision++;
    conversation.setAutoTts(value);
    settingsQueue = settingsQueue.then((_) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        if (!await prefs.setBool(autoTtsKey, value)) {
          throw StateError('Write rejected');
        }
      } catch (_) {
        if (mounted) notice(UiMessages.cAutoSaveFailed);
      }
    });
  }

  @override
  void didUpdateWidget(InterpreterPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active != oldWidget.active) {
      conversation.setEnabled(widget.active);
      if (!widget.active) focus.unfocus();
    }
  }

  void changed() {
    if (!mounted) return;
    // A shared voice can stop while a sibling route is being disposed.
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      if (!rebuildQueued) {
        rebuildQueued = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          rebuildQueued = false;
          if (mounted) changed();
        });
      }
      return;
    }
    final revision = conversation.messages.fold<int>(
      0,
      (v, m) => v + m.id * 4 + (m.pending ? 0 : 1) + (m.failed ? 2 : 0),
    );
    setState(() {});
    if (revision != messageRevision) {
      messageRevision = revision;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !scroll.hasClients) return;
        if (MediaQuery.disableAnimationsOf(context)) {
          scroll.jumpTo(scroll.position.maxScrollExtent);
        } else {
          unawaited(
            scroll.animateTo(
              scroll.position.maxScrollExtent,
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOut,
            ),
          );
        }
      });
    }
  }

  @override
  void dispose() {
    conversation.removeListener(changed);
    conversation.dispose();
    stopVoiceOnExit(widget.voice);
    input.dispose();
    scroll.dispose();
    focus.dispose();
    super.dispose();
  }

  void notice(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: LText(text)));
    }
  }

  Future<void> save(TranslationResult result) async {
    if (saving) return;
    setState(() => saving = true);
    TravelStore? book;
    try {
      book = TravelStore(await SharedPreferences.getInstance());
      final outcome = await book.add(result.ko, result.en);
      notice(
        outcome == PhraseSave.saved
            ? UiMessages.m314
            : outcome == PhraseSave.duplicate
            ? UiMessages.m315
            : book.warning ?? UiMessages.m316,
      );
    } catch (_) {
      notice(UiMessages.m316);
    } finally {
      book?.dispose();
      if (mounted) setState(() => saving = false);
    }
  }

  Future<void> clear() async {
    await conversation.stopAudio();
    if (!mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const LText(UiMessages.cClearTitle),
        content: const LText(UiMessages.cClearBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: LText('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const LText(UiMessages.cClear),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      conversation.clear();
      input.clear();
    }
  }

  void toggleKeyboard() {
    unawaited(conversation.stopAudio());
    setState(() => keyboard = !keyboard);
    if (!keyboard) focus.unfocus();
  }

  void send() {
    final text = input.text;
    if (text.trim().isEmpty) {
      unawaited(conversation.send(text));
      return;
    }
    // Snapshot the draft and direction before awaiting the engine.
    final operation = conversation.send(text);
    final submitted = conversation.messages.lastOrNull;
    final online = conversation.serverMode;
    if (conversation.busy) {
      input.clear();
      focus.unfocus();
      setState(() => keyboard = false);
    }
    unawaited(
      operation.then((_) {
        if (mounted &&
            online &&
            submitted != null &&
            conversation.messages.contains(submitted) &&
            submitted.failed &&
            input.text.isEmpty) {
          input.text = text;
        }
      }),
    );
  }

  Widget header() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: LText(
                conversation.fromKorean ? UiMessages.m324 : UiMessages.m325,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: ui(context, UiMessages.m326),
              onPressed: conversation.swap,
              icon: const Icon(Icons.swap_horiz),
            ),
            IconButton(
              tooltip: ui(context, UiMessages.m318),
              onPressed: () {
                unawaited(conversation.stopAudio());
                showTranslationInfo(context, server: conversation.serverMode);
              },
              icon: const Icon(Icons.info_outline),
            ),
            IconButton(
              tooltip: ui(context, UiMessages.cClear),
              onPressed: conversation.messages.isEmpty ? null : clear,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: LText(
                UiMessages.cAutoSpeak,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            Semantics(
              label: ui(context, UiMessages.cAutoSpeak),
              child: Switch(value: conversation.autoTts, onChanged: setAuto),
            ),
          ],
        ),
        TranslationModeBar(conversation: conversation),
        if (!conversation.engine.supported)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: CozyColors.yellow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: LText(
              conversation.serverMode
                  ? UiMessages.serverNotConfigured
                  : UiMessages.cUnavailable,
              style: TextStyle(fontSize: 12),
            ),
          ),
      ],
    ),
  );

  Widget empty() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
    child: Column(
      children: [
        const Icon(Icons.forum_outlined, size: 36, color: CozyColors.blue),
        const SizedBox(height: 12),
        LText(
          UiMessages.cEmptyTitle,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        const LText(UiMessages.cEmptyBody, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        LText(
          UiMessages.cTransient,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );

  Widget bubble(ConversationMessage m) {
    final result = m.result;
    final playing = conversation.playingId == m.id && conversation.speaking;
    return Align(
      alignment: m.fromKorean ? Alignment.centerLeft : Alignment.centerRight,
      child: FractionallySizedBox(
        widthFactor: .94,
        child: Container(
          key: ValueKey('message-${m.id}'),
          margin: const EdgeInsets.fromLTRB(12, 6, 12, 6),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: m.fromKorean
                ? const Color(0xFFE7EEFF)
                : const Color(0xFFE4F2E8),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LText(
                m.fromKorean ? UiMessages.m324 : UiMessages.m325,
                style: Theme.of(context).textTheme.labelMedium,
              ),
              const SizedBox(height: 8),
              SelectableText(
                m.source,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Divider(height: 1),
              ),
              if (m.pending) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 8),
                LText(
                  conversation.serverMode
                      ? conversation.status
                      : UiMessages.cTranslating,
                ),
              ] else if (m.failed) ...[
                LText(
                  m.failure != null
                      ? translationFailureMessage(m.failure!)
                      : UiMessages.cFailed,
                ),
                TextButton.icon(
                  onPressed: conversation.busy
                      ? null
                      : () => conversation.retry(m),
                  icon: const Icon(Icons.refresh),
                  label: const LText(UiMessages.cRetry),
                ),
              ] else if (result != null) ...[
                SelectableText(
                  result.translated,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                ServerTranslationReviewLabel(result: result),
                Wrap(
                  spacing: 2,
                  children: [
                    TextButton.icon(
                      onPressed: () => conversation.speak(m),
                      icon: Icon(
                        playing
                            ? Icons.stop_circle_outlined
                            : Icons.volume_up_outlined,
                        size: 20,
                      ),
                      label: LText(
                        playing ? UiMessages.cStop : UiMessages.m338,
                      ),
                    ),
                    TextButton.icon(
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
                      icon: const Icon(Icons.copy_outlined, size: 18),
                      label: const LText(UiMessages.m341),
                    ),
                    TextButton.icon(
                      onPressed: saving ? null : () => save(result),
                      icon: const Icon(Icons.bookmark_add_outlined, size: 20),
                      label: const LText(UiMessages.m337),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget editor() => Padding(
    padding: const EdgeInsets.all(12),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: LText(
                UiMessages.cInputLanguage,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
            IconButton(
              tooltip: ui(context, UiMessages.cCloseKeyboard),
              onPressed: toggleKeyboard,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('한국어'),
              selected: conversation.fromKorean,
              onSelected: (_) => conversation.setDirection(true),
            ),
            ChoiceChip(
              label: const Text('English'),
              selected: !conversation.fromKorean,
              onSelected: (_) => conversation.setDirection(false),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          key: const ValueKey('interpreter-draft'),
          controller: input,
          focusNode: focus,
          maxLength: 1000,
          minLines: 1,
          maxLines: 3,
          textInputAction: TextInputAction.newline,
          decoration: InputDecoration(
            labelText: ui(
              context,
              conversation.fromKorean ? UiMessages.m327 : UiMessages.m328,
            ),
            hintText: ui(context, UiMessages.cTextHint),
            border: const OutlineInputBorder(),
          ),
        ),
        FilledButton.icon(
          onPressed: conversation.busy || !conversation.engine.supported
              ? null
              : send,
          icon: const Icon(Icons.send_outlined),
          label: LText(
            conversation.serverMode ? UiMessages.serverOnline : UiMessages.m335,
          ),
        ),
      ],
    ),
  );

  Widget stateIndicator() {
    final c = conversation, v = widget.voice;
    String label = '';
    if (c.recording) {
      label = v.recognitionPhase == RecognitionPhase.preparing
          ? v.status
          : v.recognitionPhase == RecognitionPhase.recognizing
          ? UiMessages.cRecognizing
          : UiMessages.cListening;
    } else if (c.busy) {
      label = c.serverMode ? c.status : UiMessages.cTranslating;
    } else if (c.speaking) {
      label = UiMessages.cSpeaking;
    } else if (c.status.isNotEmpty) {
      label = c.serverMode ? c.status : UiMessages.cError;
    }
    if (label.isEmpty) return const SizedBox.shrink();
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 100),
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Semantics(
          liveRegion: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: LText(
                      label,
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                  ),
                  if (c.recording || c.speaking || c.busy)
                    IconButton(
                      tooltip: ui(context, UiMessages.cStop),
                      onPressed: c.serverMode && c.busy
                          ? c.cancelTranslation
                          : c.stopAudio,
                      icon: const Icon(Icons.stop_circle_outlined),
                    ),
                ],
              ),
              if (c.recording && v.transcript.isNotEmpty)
                SelectableText(v.transcript),
              if (c.status.isNotEmpty && c.status != label)
                LText(c.status, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }

  Widget microphone(bool korean, bool compact, bool iconOnly) {
    final c = conversation;
    final recording = c.recording && c.captureFromKorean == korean;
    final label = recording
        ? UiMessages.cFinish
        : korean
        ? UiMessages.cSpeakKo
        : UiMessages.cSpeakEn;
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: FilledButton(
          key: ValueKey(korean ? 'mic-ko' : 'mic-en'),
          style: FilledButton.styleFrom(
            backgroundColor: korean ? CozyColors.blue : CozyColors.ink,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
            minimumSize: Size(0, compact ? 52 : 88),
          ),
          onPressed: !c.engine.supported || c.busy
              ? null
              : () {
                  focus.unfocus();
                  if (recording) {
                    unawaited(c.finishMic());
                  } else {
                    unawaited(c.startMic(korean));
                  }
                },
          child: Semantics(
            label: ui(context, label),
            excludeSemantics: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  recording ? Icons.stop_circle_outlined : Icons.mic,
                  size: compact ? 24 : 28,
                ),
                if (!iconOnly) const SizedBox(height: 4),
                if (iconOnly)
                  const SizedBox.shrink()
                else if (compact)
                  Text(korean ? '한국어' : 'English', textAlign: TextAlign.center)
                else
                  LText(label, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: !widget.embedded,
    appBar: widget.embedded
        ? null
        : GanpanAppBar(context: context, title: const LText(UiMessages.m317)),
    body: SafeArea(
      top: !widget.embedded,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact =
                  constraints.maxHeight < 420 ||
                  MediaQuery.textScalerOf(context).scale(1) > 1.4;
              final iconOnly = constraints.maxHeight < 240;
              return Column(
                children: [
                  // Keep sibling positions stable when the IME changes height.
                  // Otherwise the editor's EditableText is replaced mid-input.
                  compact ? const SizedBox.shrink() : header(),
                  Expanded(
                    child: keyboard
                        ? SingleChildScrollView(
                            child: Column(
                              children: [
                                compact ? header() : const SizedBox.shrink(),
                                compact
                                    ? stateIndicator()
                                    : const SizedBox.shrink(),
                                editor(),
                              ],
                            ),
                          )
                        : ListView(
                            controller: scroll,
                            key: const PageStorageKey('interpreter-scroll'),
                            padding: const EdgeInsets.only(bottom: 12),
                            children: [
                              if (compact) header(),
                              if (compact) stateIndicator(),
                              if (conversation.messages.isEmpty)
                                empty()
                              else ...[
                                ...conversation.messages.map(bubble),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 20),
                                  child: LText(
                                    UiMessages.cMachineNote,
                                    style: TextStyle(fontSize: 11),
                                  ),
                                ),
                                if (conversation.messages.any(
                                  (m) =>
                                      m.result?.origin ==
                                      TranslationOrigin.device,
                                ))
                                  const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    child: TranslationCredit(),
                                  ),
                              ],
                            ],
                          ),
                  ),
                  compact ? const SizedBox.shrink() : stateIndicator(),
                  Material(
                    color: CozyColors.paper,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 8, 8, 10),
                      child: Row(
                        children: [
                          microphone(true, compact, iconOnly),
                          microphone(false, compact, iconOnly),
                          IconButton(
                            tooltip: ui(
                              context,
                              keyboard
                                  ? UiMessages.cCloseKeyboard
                                  : UiMessages.cKeyboard,
                            ),
                            onPressed: toggleKeyboard,
                            icon: Icon(
                              keyboard
                                  ? Icons.keyboard_hide
                                  : Icons.keyboard_alt_outlined,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    ),
  );
}
