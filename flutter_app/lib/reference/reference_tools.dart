import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../learning_store.dart';
import '../l10n/localization.dart';
import '../l10n/ui_messages.dart';
import '../translation/hy_c_translation_engine.dart';
import '../translation/hy_model_manager.dart';
import '../widgets/hy_model_download_panel.dart';
import '../translation/conversation_controller.dart';
import '../translation/translation_service.dart';
import '../translation/translation_messages.dart';
import '../travel/travel_store.dart';
import '../voice_service.dart';
import '../widgets/translation_credit.dart';
import '../widgets/translation_mode_bar.dart';
import 'reference_widgets.dart';

class ReferenceTranslator extends StatefulWidget {
  final LearningStore store;
  final VoiceService voice;
  final TranslationEngine? engine;
  final VoidCallback? onShowSaved;
  const ReferenceTranslator({
    super.key,
    required this.store,
    required this.voice,
    this.engine,
    this.onShowSaved,
  });
  @override
  State<ReferenceTranslator> createState() => _ReferenceTranslatorState();
}

class _ReferenceTranslatorState extends State<ReferenceTranslator>
    with WidgetsBindingObserver {
  late final conversation = ConversationController(
    voice: widget.voice,
    engine: widget.engine,
    canSpeak: () => mounted && (ModalRoute.of(context)?.isCurrent ?? false),
  );
  final input = TextEditingController();
  final scroll = ScrollController();
  Future<void> autoWrites = Future.value();
  bool queued = false;
  int submission = 0;

  /// The send button turns into Cancel at the same spot while translating.
  /// A second tap of a double-tap must not cancel the request it just sent,
  /// so Cancel only becomes active a moment after translation starts.
  static const cancelDelay = Duration(milliseconds: 700);
  bool cancelArmed = false;
  bool wasBusy = false;
  Timer? armCancel;
  final savedMessages = <int>{};

  /// The model manager when this translator uses the HY-C engine.
  HyModelManager? get modelManager => switch (conversation.engine) {
    HyCTranslationEngine(:final HyModelManager models) => models,
    _ => null,
  };
  @override
  void initState() {
    super.initState();
    conversation.fromKorean = false;
    conversation.autoTts =
        widget.store.prefs.getBool('ganpan.interpreter.autoTts.v1') ?? true;
    conversation.addListener(changed);
    input.addListener(conversation.clearInputWarning);
    WidgetsBinding.instance.addObserver(this);
  }

  void trackBusy() {
    if (conversation.busy == wasBusy) return;
    wasBusy = conversation.busy;
    armCancel?.cancel();
    cancelArmed = false;
    if (wasBusy) {
      armCancel = Timer(cancelDelay, () {
        if (!mounted) return;
        setState(() => cancelArmed = true);
      });
    }
  }

  void changed() {
    if (!mounted) return;
    trackBusy();
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      if (!queued) {
        queued = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          queued = false;
          changed();
        });
      }
      return;
    }
    setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    conversation.setEnabled(state == AppLifecycleState.resumed);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    armCancel?.cancel();
    input.removeListener(conversation.clearInputWarning);
    conversation.removeListener(changed);
    conversation.dispose();
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  void notice(String value) => ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Rt(value, color: Colors.white)));

  /// Retrying a failed card succeeds with the same text that was restored to
  /// the input after the failure; clear it so it is not sent twice.
  Future<void> retry(ConversationMessage m) async {
    await conversation.retry(m);
    if (mounted && m.result != null && input.text.trim() == m.source.trim()) {
      input.clear();
    }
  }

  void auto() {
    final next = !conversation.autoTts;
    conversation.setAutoTts(next);
    autoWrites = autoWrites.then((_) async {
      try {
        if (!await widget.store.prefs.setBool(
          'ganpan.interpreter.autoTts.v1',
          next,
        )) {
          throw StateError('write');
        }
      } catch (_) {
        if (mounted) notice('Could not save automatic playback setting.');
      }
    });
  }

  Future<void> send() async {
    final ticket = ++submission;
    final draft = input.text;
    final result = conversation.send(input.text);
    final submitted = conversation.messages.lastOrNull;
    if (conversation.busy) {
      input.clear();
      FocusManager.instance.primaryFocus?.unfocus();
    }
    await result;
    if (!mounted || ticket != submission) return;
    if (mounted &&
        submitted != null &&
        conversation.messages.contains(submitted) &&
        submitted.failed &&
        input.text.isEmpty) {
      input.text = draft;
    }
    if (mounted && scroll.hasClients) {
      scroll.jumpTo(scroll.position.maxScrollExtent);
    }
  }

  Future<void> save(ConversationMessage m) async {
    final result = m.result;
    if (result == null) return;
    final store = TravelStore(widget.store.prefs, legacy: widget.store);
    final status = await store.add(
      result.ko,
      result.en,
      engine: result.engine,
      origin: result.origin.name,
    );
    store.dispose();
    if (mounted) {
      final message = status == PhraseSave.saved
          ? 'Phrase saved.'
          : status == PhraseSave.duplicate
          ? 'Already saved.'
          : 'Could not save this phrase.';
      if (status != PhraseSave.failed) setState(() => savedMessages.add(m.id));
      // Flutter keeps a snackbar with an action until it is dismissed, and
      // repeated saves would queue more of them over the bottom tabs.
      ScaffoldMessenger.of(context)
        ..removeCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            persist: false,
            duration: const Duration(seconds: 4),
            content: Rt(message, color: Colors.white),
            action: status == PhraseSave.failed || widget.onShowSaved == null
                ? null
                : SnackBarAction(
                    label: rLabel(context, 'View saved translations'),
                    onPressed: widget.onShowSaved!,
                  ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = conversation.canTranslate;
    final canCancel =
        conversation.busy && conversation.engine is ManagedTranslationEngine;
    final fromKo = conversation.fromKorean;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final last = conversation.messages.lastOrNull;
    final statusInMessage =
        last != null &&
        last.failed &&
        last.failure != null &&
        translationFailureMessage(last.failure!) == conversation.status;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) conversation.stopAudio();
      },
      child: RPage(
        title: 'Translator',
        footerInBody: true,
        footer: rFooter(
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: input,
                      key: const ValueKey('translator-input'),
                      onSubmitted: (_) => send(),
                      maxLength: 1000,
                      decoration: InputDecoration(
                        counterText: '',
                        hintText: rLabel(
                          context,
                          fromKo ? 'Type in Korean' : 'Type in English',
                        ),
                        fillColor: R.ground,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: R.outline),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  rIconButton(
                    canCancel ? 'close' : 'send',
                    canCancel
                        ? cancelArmed
                              ? conversation.cancelTranslation
                              : null
                        : enabled
                        ? send
                        : null,
                    key: const ValueKey('translator-send'),
                    label: canCancel ? 'Cancel translation' : 'Translate text',
                    size: 48,
                    color: R.blue,
                    foreground: Colors.white,
                    radius: 14,
                  ),
                ],
              ),
              if (!keyboardOpen) ...[
                const SizedBox(height: 10),
                _microphone(enabled),
              ],
            ],
          ),
        ),
        child: ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                children: [
                  RSurface(
                    color: Colors.white,
                    radius: 16,
                    padding: const EdgeInsets.all(6),
                    child: Row(
                      children: [
                        Expanded(
                          child: RSurface(
                            color: R.soft,
                            border: R.soft,
                            radius: 12,
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            child: Rt(
                              fromKo ? '한국어' : 'English',
                              raw: true,
                              size: 15,
                              weight: FontWeight.w800,
                              color: const Color(0xff1f49b8),
                              align: TextAlign.center,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        rIconButton(
                          'swap',
                          () {
                            conversation.stopAudio();
                            conversation.swap();
                          },
                          key: const ValueKey('translator-swap'),
                          label: 'Swap languages',
                          size: 44,
                          color: R.ink,
                          foreground: Colors.white,
                          radius: 12,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: RSurface(
                            color: R.tealSoft,
                            border: R.tealSoft,
                            radius: 12,
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            child: Rt(
                              fromKo ? 'English' : '한국어',
                              raw: true,
                              size: 15,
                              weight: FontWeight.w800,
                              color: const Color(0xff0b5e66),
                              align: TextAlign.center,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: TranslationModeBar(
                          conversation: conversation,
                          compact: keyboardOpen && conversation.modelReady,
                        ),
                      ),
                      const SizedBox(width: 8),
                      _autoReadToggle(),
                    ],
                  ),
                  // Play-delivered model: explicit, user-started download.
                  if (modelManager case final manager?)
                    HyModelDownloadPanel(
                      manager: manager,
                      onReady: conversation.refreshModelAvailability,
                    ),
                  if (conversation.requiresModel &&
                      conversation.engine.supported &&
                      !conversation.modelReady &&
                      !conversation.modelChecking &&
                      !(modelManager?.downloadable ?? false)) ...[
                    const SizedBox(height: 6),
                    const LText(UiMessages.sModelNeeded),
                    const SizedBox(height: 4),
                    const LText(UiMessages.sModelFileSeparate),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 4),
            if (keyboardOpen) ...[
              _microphone(enabled),
              const SizedBox(height: 10),
            ],
            for (final m in conversation.messages) ...[
              _message(m),
              const SizedBox(height: 14),
            ],
            if (conversation.status.isNotEmpty && !statusInMessage)
              ColoredBox(
                color: R.ground,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Semantics(
                    liveRegion: true,
                    child: Rt(
                      conversation.status,
                      size: 12,
                      weight: FontWeight.w400,
                      color: last?.failed == true ? R.red : R.muted,
                    ),
                  ),
                ),
              ),
            if (conversation.messages.isNotEmpty &&
                conversation.messages.any(
                  (m) => m.result?.origin == TranslationOrigin.device,
                ))
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: TranslationCredit(
                  engine: last?.result?.engine,
                  origin: last?.result?.origin.name,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _microphone(bool enabled) {
    final fromKo = conversation.fromKorean;
    final recording = conversation.recording;
    final label = recording
        ? 'Stop recording'
        : fromKo
        ? UiMessages.cSpeakKo
        : UiMessages.cSpeakEn;
    return RButton(
      key: const ValueKey('translator-mic'),
      label: label,
      height: 56,
      radius: 16,
      onTap: enabled && !conversation.busy
          ? recording
                ? conversation.finishMic
                : () => conversation.startMic(fromKo)
          : null,
      color: R.teal,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (recording)
            const Icon(Icons.stop_rounded, color: Colors.white, size: 24)
          else
            const Ri('mic', color: Colors.white, size: 24),
          const SizedBox(width: 8),
          Flexible(
            child: Rt(
              label,
              size: 15,
              color: Colors.white,
              align: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _autoReadToggle() => Semantics(
    toggled: conversation.autoTts,
    child: IconButton(
      key: const ValueKey('translator-auto-read'),
      tooltip: rLabel(
        context,
        conversation.autoTts ? 'Auto-read on' : 'Auto-read off',
      ),
      onPressed: auto,
      icon: Icon(
        conversation.autoTts
            ? Icons.volume_up_outlined
            : Icons.volume_off_outlined,
      ),
      style: IconButton.styleFrom(
        minimumSize: const Size(48, 48),
        backgroundColor: conversation.autoTts ? R.ink : Colors.white,
        foregroundColor: conversation.autoTts ? Colors.white : R.ink,
        side: BorderSide(color: conversation.autoTts ? R.ink : R.outline),
      ),
    ),
  );

  Widget _message(ConversationMessage m) {
    final outgoing = !m.fromKorean;
    return Column(
      crossAxisAlignment: outgoing
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        FractionallySizedBox(
          widthFactor: .88,
          child: RSurface(
            color: Colors.white,
            radius: 20,
            border: outgoing
                ? const Color(0xffbbcdf3)
                : const Color(0xffb5dee1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  color: outgoing ? R.soft : R.tealSoft,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Rt(
                        m.fromKorean ? '한국어 → English' : 'English → 한국어',
                        raw: true,
                        size: 11,
                        color: R.muted,
                      ),
                      const SizedBox(height: 6),
                      Rt(
                        m.source,
                        raw: true,
                        size: 14,
                        weight: FontWeight.w400,
                        color: R.ink,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: m.pending
                      ? const LinearProgressIndicator()
                      : Rt(
                          m.result?.translated ??
                              (m.failure != null
                                  ? translationFailureMessage(m.failure!)
                                  : 'Translation failed.'),
                          raw: m.result != null,
                          size: 20,
                          weight: FontWeight.w800,
                          color: m.failed ? R.red : R.ink,
                          height: 1.35,
                        ),
                ),
                if (m.failed)
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: RButton(
                      onTap: () => retry(m),
                      child: const Rt('Retry', color: Colors.white),
                    ),
                  ),
                if (m.result != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: TranslationReviewLabel(result: m.result!),
                  ),
                if (m.result != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                    child: Row(
                      children: [
                        rIconButton(
                          'audio',
                          () => conversation.speak(m),
                          label: 'Play translation',
                          size: 44,
                          radius: 12,
                          color: R.soft,
                          foreground: R.blue,
                        ),
                        const SizedBox(width: 4),
                        rIconButton(
                          'copy',
                          () async {
                            await Clipboard.setData(
                              ClipboardData(text: m.result!.translated),
                            );
                            if (mounted) notice('Copied.');
                          },
                          label: 'Copy',
                          size: 44,
                          radius: 12,
                        ),
                        const SizedBox(width: 4),
                        rIconButton(
                          savedMessages.contains(m.id) ? 'check' : 'bookmark',
                          () => save(m),
                          label: savedMessages.contains(m.id)
                              ? 'Already saved.'
                              : 'Save phrase',
                          size: 44,
                          radius: 12,
                          color: savedMessages.contains(m.id)
                              ? R.tealSoft
                              : Colors.white,
                          foreground: savedMessages.contains(m.id)
                              ? R.teal
                              : R.ink,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class ReferenceCamera extends StatelessWidget {
  final VoidCallback onSigns, onTranslate;
  const ReferenceCamera({
    super.key,
    required this.onSigns,
    required this.onTranslate,
  });
  @override
  Widget build(BuildContext context) => RPage(
    title: 'Scan',
    child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: SizedBox(
            height: 420,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Positioned.fill(
                  child: SvgPicture.string('''<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 358 420" preserveAspectRatio="none">
      <rect width="358" height="420" fill="#16243A"/><rect y="310" width="358" height="110" fill="#111D30"/>
      <rect x="28" y="250" width="90" height="180" rx="10" fill="#1F3150"/><rect x="224" y="210" width="110" height="220" rx="10" fill="#1C2C48"/>
      <rect x="70" y="110" width="218" height="110" rx="14" fill="none" stroke="#5873A6" stroke-width="2" stroke-dasharray="6 5"/>
      <g fill="#2A3F62"><rect x="118" y="148" width="34" height="34" rx="8"/><rect x="162" y="148" width="34" height="34" rx="8"/><rect x="206" y="148" width="34" height="34" rx="8"/></g>
      <path d="M90 88H64Q50 88 50 102V128 M268 88H294Q308 88 308 102V128 M50 202V228Q50 242 64 242H90 M308 202V228Q308 242 294 242H268" fill="none" stroke="#8FB2F5" stroke-width="4"/>
      <path d="M50 162H308" stroke="#8FB2F5" stroke-width="3" stroke-linecap="round"/>
      </svg>''', fit: BoxFit.fill),
                ),
                Positioned(
                  bottom: 26,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xff8fb2f5).withValues(alpha: .18),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Ri('clock', size: 16, color: Color(0xffdce6f7)),
                        SizedBox(width: 8),
                        Rt(
                          'SOON',
                          size: 13,
                          weight: FontWeight.w800,
                          color: Color(0xffdce6f7),
                          spacing: 1,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(child: _tool('Signs', 'sign', R.soft, R.blue, onSigns)),
            const SizedBox(width: 12),
            Expanded(
              child: _tool(
                'Translate',
                'translate',
                R.tealSoft,
                R.teal,
                onTranslate,
              ),
            ),
          ],
        ),
      ],
    ),
  );
  Widget _tool(
    String label,
    String icon,
    Color bg,
    Color fg,
    VoidCallback tap,
  ) => RSurface(
    radius: 20,
    child: RButton(
      height: 120,
      radius: 20,
      color: Colors.white,
      onTap: tap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Ri(icon, size: 28, color: fg),
          ),
          const SizedBox(height: 10),
          Rt(label, size: 15, weight: FontWeight.w800),
        ],
      ),
    ),
  );
}

class ReferenceEmergency extends StatelessWidget {
  final VoiceService voice;
  const ReferenceEmergency({super.key, required this.voice});
  Future<void> confirm(
    BuildContext context,
    String number,
    String service,
  ) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Rt(
                uiKey(context, 'rEmergencyPhoneTitle', args: [number]),
                raw: true,
                size: 22,
                weight: FontWeight.w800,
              ),
              const SizedBox(height: 14),
              Rt(
                uiKey(
                  context,
                  'rEmergencyPhoneBody',
                  args: [number, rLabel(context, service)],
                ),
                raw: true,
                size: 15,
                weight: FontWeight.w400,
                color: R.muted,
                height: 1.5,
              ),
              const SizedBox(height: 14),
              RButton(
                onTap: () => Navigator.pop(sheet, true),
                height: 56,
                radius: 16,
                color: number == '112' ? const Color(0xff142b57) : R.red,
                child: const Rt(
                  'Open phone app',
                  size: 17,
                  weight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              RButton(
                onTap: () => Navigator.pop(sheet, false),
                color: Colors.white,
                border: R.outline,
                height: 52,
                radius: 16,
                child: const Rt('Cancel', size: 16),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      if (!await launchUrl(Uri(scheme: 'tel', path: number))) {
        throw StateError('No dialer');
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Rt(
              uiKey(context, 'rEmergencyDialerUnavailable', args: [number]),
              raw: true,
              color: Colors.white,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: (didPop, _) {
      if (didPop) voice.stop();
    },
    child: Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: RViewport(
          child: Column(
            children: [
              Container(
                color: R.red,
                constraints: const BoxConstraints(minHeight: 64),
                padding: const EdgeInsets.fromLTRB(8, 0, 18, 0),
                child: Row(
                  children: [
                    rIconButton(
                      'close',
                      () => Navigator.pop(context),
                      label: 'Close emergency help',
                      size: 44,
                      color: R.red,
                      foreground: Colors.white,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Rt(
                        'Emergency help',
                        size: 18,
                        weight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const Rt('긴급', raw: true, size: 14, color: Colors.white),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
                  children: [
                    for (final contact in [
                      ('112', 'Police', '경찰', const Color(0xff142b57)),
                      ('119', 'Fire · Ambulance', '소방 · 구급', R.red),
                    ]) ...[
                      RButton(
                        label: uiKey(
                          context,
                          'rEmergencyContact',
                          args: [contact.$1, rLabel(context, contact.$2)],
                        ),
                        rawLabel: true,
                        height: 92,
                        radius: 20,
                        color: contact.$4,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 16,
                        ),
                        onTap: () => confirm(context, contact.$1, contact.$2),
                        child: Row(
                          children: [
                            Rt(
                              contact.$1,
                              raw: true,
                              size: 40,
                              weight: FontWeight.w800,
                              color: Colors.white,
                              spacing: -.5,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Rt(
                                    contact.$2,
                                    size: 18,
                                    weight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                  Rt(
                                    contact.$3,
                                    raw: true,
                                    size: 14,
                                    color: Colors.white.withValues(alpha: .85),
                                    weight: FontWeight.w400,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Ri('phone', size: 26, color: Colors.white),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    const Rt(
                      "We'll ask before opening your phone app.",
                      size: 12,
                      weight: FontWeight.w600,
                      color: R.muted,
                    ),
                    const SizedBox(height: 20),
                    const Rt(
                      'Show or play these phrases',
                      size: 17,
                      weight: FontWeight.w800,
                    ),
                    const SizedBox(height: 10),
                    for (final phrase in [
                      ('도와주세요!', 'Dowajuseyo!', 'Help me!'),
                      ('길을 잃었어요.', 'Gireul ireosseoyo.', "I'm lost."),
                      (
                        '구급차를 불러 주세요.',
                        'Gugeupchareul bulleo juseyo.',
                        'Please call an ambulance.',
                      ),
                      ('여기가 어디예요?', 'Yeogiga eodiyeyo?', 'Where am I?'),
                      (
                        '영어 할 수 있는 분 있어요?',
                        'Yeongeo hal su inneun bun isseoyo?',
                        'Does anyone speak English?',
                      ),
                    ]) ...[
                      RSurface(
                        color: R.ground,
                        radius: 16,
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Rt(
                                    phrase.$1,
                                    raw: true,
                                    size: 20,
                                    weight: FontWeight.w800,
                                  ),
                                  const SizedBox(height: 3),
                                  Rt(
                                    phrase.$2,
                                    raw: true,
                                    size: 12,
                                    weight: FontWeight.w600,
                                    color: R.blue,
                                  ),
                                  const SizedBox(height: 3),
                                  Rt(
                                    phrase.$3,
                                    size: 14,
                                    weight: FontWeight.w400,
                                    color: const Color(0xff3a4a5e),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            rIconButton(
                              'audio',
                              () => voice.say(phrase.$1),
                              label: 'Play phrase',
                              size: 48,
                              color: R.ink,
                              foreground: Colors.white,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    ListenableBuilder(
                      listenable: voice,
                      builder: (context, _) => voice.hasError
                          ? Rt(voice.status, size: 12, color: R.red)
                          : const SizedBox.shrink(),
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
