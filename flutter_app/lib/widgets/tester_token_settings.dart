import 'package:flutter/material.dart';

import '../l10n/localization.dart';
import '../l10n/ui_messages.dart';
import '../translation/tester_translation_token_provider.dart';
import '../translation/translation_messages.dart';
import '../translation/translation_service.dart';
import '../translation/translation_http_contract.dart';

class TesterTokenSettingsButton extends StatefulWidget {
  final TesterTranslationTokenProvider provider;
  final Future<void> Function() beforeOpen;
  final VoidCallback credentialsChanging;
  const TesterTokenSettingsButton({
    super.key,
    required this.provider,
    required this.beforeOpen,
    required this.credentialsChanging,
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
          icon: const Icon(Icons.key_outlined),
          label: const LText(UiMessages.testerAuthTitle),
          onPressed: _opening
              ? null
              : () async {
                  setState(() => _opening = true);
                  try {
                    await widget.beforeOpen();
                    if (!context.mounted) return;
                    await showDialog<void>(
                      context: context,
                      builder: (_) => _TesterTokenDialog(
                        provider: widget.provider,
                        credentialsChanging: widget.credentialsChanging,
                      ),
                    );
                  } finally {
                    if (mounted) setState(() => _opening = false);
                  }
                },
        );
}

class _TesterTokenDialog extends StatefulWidget {
  final TesterTranslationTokenProvider provider;
  final VoidCallback credentialsChanging;
  const _TesterTokenDialog({
    required this.provider,
    required this.credentialsChanging,
  });
  @override
  State<_TesterTokenDialog> createState() => _TesterTokenDialogState();
}

class _TesterTokenDialogState extends State<_TesterTokenDialog>
    with WidgetsBindingObserver {
  final _input = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _busy = false;
  String? _feedback;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
  }

  Future<void> _refresh() async {
    try {
      await widget.provider.refresh();
    } on TranslationFailure catch (error) {
      if (mounted) {
        if (error.code == TranslationFailureCode.credentialStorage) {
          _input.clear();
        }
        setState(() => _feedback = translationFailureMessage(error.code));
      }
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.detached) {
      _input.clear();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _input.clear();
    _input.dispose();
    super.dispose();
  }

  Future<void> _change({required bool remove}) async {
    if (_busy || (!remove && !(_form.currentState?.validate() ?? false))) {
      return;
    }
    widget.credentialsChanging();
    setState(() {
      _busy = true;
      _feedback = null;
    });
    try {
      if (remove) {
        await widget.provider.delete();
      } else {
        await widget.provider.register(_input.text);
      }
      if (mounted) {
        _input.clear();
        setState(
          () => _feedback = remove
              ? UiMessages.testerTokenDeleted
              : UiMessages.testerTokenSaved,
        );
      }
    } on TranslationFailure catch (error) {
      if (mounted) {
        if (error.code == TranslationFailureCode.credentialStorage) {
          _input.clear();
        }
        setState(() => _feedback = translationFailureMessage(error.code));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const LText(UiMessages.testerAuthTitle),
    scrollable: true,
    content: Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const LText(UiMessages.testerAuthHelp),
          const SizedBox(height: 8),
          Text(
            uiKey(
              context,
              'testerTokenAudience',
              args: [widget.provider.audience.origin],
            ),
          ),
          ListenableBuilder(
            listenable: widget.provider,
            builder: (context, _) => LText(switch (widget.provider.state) {
              TesterTokenState.unknown => UiMessages.testerTokenChecking,
              TesterTokenState.absent => UiMessages.testerTokenAbsent,
              TesterTokenState.registered => UiMessages.testerTokenSaved,
              TesterTokenState.rejected => UiMessages.testerTokenRejected,
              TesterTokenState.storageError =>
                UiMessages.testerTokenStorageError,
            }),
          ),
          const SizedBox(height: 12),
          TextFormField(
            key: const ValueKey('tester-token-input'),
            controller: _input,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            enableIMEPersonalizedLearning: false,
            autofillHints: const [],
            keyboardType: TextInputType.visiblePassword,
            maxLength: 8192,
            enabled: !_busy,
            decoration: InputDecoration(
              labelText: ui(context, UiMessages.testerTokenLabel),
              counterText: '',
            ),
            validator: (value) => validTesterToken((value ?? '').trim())
                ? null
                : ui(context, UiMessages.testerTokenInvalid),
          ),
          if (_feedback != null)
            Semantics(liveRegion: true, child: LText(_feedback!)),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: const LText('Cancel'),
      ),
      TextButton(
        key: const ValueKey('tester-token-delete'),
        onPressed: _busy ? null : () => _change(remove: true),
        child: const LText(UiMessages.testerTokenDelete),
      ),
      FilledButton(
        key: const ValueKey('tester-token-register'),
        onPressed: _busy ? null : () => _change(remove: false),
        child: const LText(UiMessages.testerTokenRegister),
      ),
    ],
  );
}
