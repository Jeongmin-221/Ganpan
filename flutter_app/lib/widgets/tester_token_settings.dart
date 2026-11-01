import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/localization.dart';
import '../l10n/ui_messages.dart';
import '../translation/pairing_client.dart';
import '../translation/tester_pairing_controller.dart';
import '../translation/tester_translation_token_provider.dart';

class TesterTokenSettingsButton extends StatefulWidget {
  final TesterTranslationTokenProvider provider;
  final Future<void> Function() beforeOpen;
  final VoidCallback credentialsChanging;
  final TranslationPairingClient Function()? pairingClientFactory;
  const TesterTokenSettingsButton({
    super.key,
    required this.provider,
    required this.beforeOpen,
    required this.credentialsChanging,
    this.pairingClientFactory,
  });
  @override
  State<TesterTokenSettingsButton> createState() =>
      _TesterTokenSettingsButtonState();
}

class _TesterTokenSettingsButtonState extends State<TesterTokenSettingsButton> {
  bool _opening = false;
  @override
  Widget build(BuildContext context) => !widget.provider.available
      ? const SizedBox.shrink()
      : TextButton.icon(
          key: const ValueKey('tester-token-settings'),
          icon: const Icon(Icons.link),
          label: const LText(UiMessages.pairTitle),
          onPressed: _opening
              ? null
              : () async {
                  setState(() => _opening = true);
                  try {
                    await widget.beforeOpen();
                    if (!context.mounted) return;
                    await showDialog<void>(
                      context: context,
                      builder: (_) => _PairingDialog(
                        provider: widget.provider,
                        credentialsChanging: widget.credentialsChanging,
                        clientFactory:
                            widget.pairingClientFactory ??
                            () => HttpTranslationPairingClient(
                              baseUrl: widget.provider.audience.toString(),
                            ),
                      ),
                    );
                  } finally {
                    if (mounted) setState(() => _opening = false);
                  }
                },
        );
}

class _PairingDialog extends StatefulWidget {
  final TesterTranslationTokenProvider provider;
  final VoidCallback credentialsChanging;
  final TranslationPairingClient Function() clientFactory;
  const _PairingDialog({
    required this.provider,
    required this.credentialsChanging,
    required this.clientFactory,
  });
  @override
  State<_PairingDialog> createState() => _PairingDialogState();
}

class _PairingDialogState extends State<_PairingDialog>
    with WidgetsBindingObserver {
  final _input = TextEditingController();
  final _form = GlobalKey<FormState>();
  late final controller = TesterPairingController(
    provider: widget.provider,
    client: widget.clientFactory(),
  );
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(controller.restore());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _input.clear();
    }
    if (state == AppLifecycleState.resumed && !controller.busy) {
      unawaited(controller.restore());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    controller.dispose();
    _input.clear();
    _input.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    if (!controller.canConnect || !(_form.currentState?.validate() ?? false)) {
      return;
    }
    final code = _input.text;
    _input.clear();
    widget.credentialsChanging();
    await controller.connect(code);
  }

  Future<void> _disconnect() async {
    widget.credentialsChanging();
    _input.clear();
    await controller.disconnect();
  }

  String _expiry(BuildContext context, DateTime expiresAt) {
    final local = expiresAt.toLocal(),
        labels = MaterialLocalizations.of(context);
    return '${labels.formatFullDate(local)} ${labels.formatTimeOfDay(TimeOfDay.fromDateTime(local), alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))}';
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final state = controller.state;
      final showCode =
          controller.canConnect || state == TesterPairingState.connecting;
      final caption = switch (state) {
        TesterPairingState.loading => UiMessages.pairChecking,
        TesterPairingState.connecting => UiMessages.pairConnecting,
        TesterPairingState.connected => UiMessages.pairConnected,
        TesterPairingState.expired => UiMessages.pairExpired,
        TesterPairingState.legacy => UiMessages.pairLegacy,
        TesterPairingState.disconnectPending => UiMessages.pairLocallyStopped,
        TesterPairingState.disconnecting => UiMessages.pairDisconnecting,
        TesterPairingState.storageError => UiMessages.pairStorageError,
        TesterPairingState.disconnected => UiMessages.pairHelp,
      };
      return AlertDialog(
        title: const LText(UiMessages.pairTitle),
        scrollable: true,
        content: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(liveRegion: true, child: LText(caption)),
              const SizedBox(height: 8),
              Text(
                uiKey(
                  context,
                  'testerTokenAudience',
                  args: [widget.provider.audience.origin],
                ),
              ),
              if (controller.expiresAt case final expiry?) ...[
                const SizedBox(height: 8),
                Text(
                  uiKey(
                    context,
                    'pairExpiresAt',
                    args: [_expiry(context, expiry)],
                  ),
                  key: const ValueKey('pairing-expiry'),
                ),
              ],
              if (controller.busy) ...[
                const SizedBox(height: 12),
                const LinearProgressIndicator(
                  key: ValueKey('pairing-progress'),
                ),
              ],
              if (showCode) ...[
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('pairing-code-input'),
                  controller: _input,
                  keyboardType: TextInputType.number,
                  maxLength: 8,
                  enabled: !controller.busy,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(8),
                  ],
                  autocorrect: false,
                  enableSuggestions: false,
                  enableIMEPersonalizedLearning: false,
                  autofillHints: const [],
                  decoration: InputDecoration(
                    labelText: ui(context, UiMessages.pairCodeLabel),
                  ),
                  onChanged: (_) => setState(() {}),
                  onFieldSubmitted: (_) {
                    if (validPairingCode(_input.text)) unawaited(_connect());
                  },
                  validator: (value) => validPairingCode(value ?? '')
                      ? null
                      : ui(context, UiMessages.pairInvalidCode),
                ),
              ],
              if (controller.error case final error?)
                Semantics(liveRegion: true, child: LText(error)),
              if (controller.notice case final notice?)
                Semantics(liveRegion: true, child: LText(notice)),
              if (controller.canForget) ...[
                const SizedBox(height: 8),
                const LText(UiMessages.pairLocalWarning),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const LText('Cancel'),
          ),
          if (controller.canForget)
            TextButton(
              key: const ValueKey('pairing-forget-local'),
              onPressed: () async {
                widget.credentialsChanging();
                await controller.forgetLocal();
              },
              child: const LText(UiMessages.pairForgetLocal),
            ),
          if (controller.canDisconnect)
            FilledButton(
              key: const ValueKey('pairing-disconnect'),
              onPressed: _disconnect,
              child: LText(
                state == TesterPairingState.disconnectPending
                    ? UiMessages.pairRetryDisconnect
                    : UiMessages.pairDisconnect,
              ),
            ),
          if (showCode)
            FilledButton(
              key: const ValueKey('pairing-connect'),
              onPressed: controller.canConnect && validPairingCode(_input.text)
                  ? _connect
                  : null,
              child: const LText(UiMessages.pairConnect),
            ),
        ],
      );
    },
  );
}
