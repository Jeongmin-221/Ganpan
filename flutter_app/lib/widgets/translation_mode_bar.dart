import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../translation/conversation_controller.dart';
import '../translation/hy_c_translation_engine.dart';
import '../translation/hy_model_access.dart';
import '../translation/hy_terminology.dart';
import '../translation/translation_service.dart';
import '../l10n/localization.dart';
import '../l10n/ui_messages.dart';

/// Uses the existing mode-bar space for local model/terminology management.
class TranslationModeBar extends StatelessWidget {
  final ConversationController conversation;
  final bool compact;
  const TranslationModeBar({
    super.key,
    required this.conversation,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final status = !conversation.engine.supported
        ? ui(context, UiMessages.cUnavailable)
        : ui(
            context,
            conversation.modelChecking
                ? UiMessages.sModelChecking
                : conversation.modelReady
                ? UiMessages.sOfflineReady
                : UiMessages.sPrepareModel,
          );
    return Align(
      alignment: Alignment.centerLeft,
      child: Tooltip(
        message: status,
        child: TextButton.icon(
          key: const ValueKey('hy-c-settings'),
          onPressed: () async {
            await showHyModelSettings(context, conversation);
            await conversation.refreshModelAvailability();
          },
          icon: const Icon(Icons.offline_bolt_outlined, size: 18),
          label: compact && conversation.modelReady
              ? const SizedBox.shrink()
              : Text(status),
        ),
      ),
    );
  }
}

Future<void> showHyModelSettings(
  BuildContext context,
  ConversationController conversation, {
  HyModelAccess? models,
}) async {
  conversation.cancelTranslation();
  if (!await conversation.stopAudio() || !context.mounted) return;
  final engine = conversation.engine;
  if (engine is HyCTranslationEngine) {
    try {
      await engine.releaseModel();
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: LText('Could not check the local model.')),
        );
      }
      return;
    }
  }
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _HyModelDialog(
      conversation: conversation,
      models:
          models ??
          (engine is HyCTranslationEngine
              ? engine.models
              : AndroidHyModelAccess()),
    ),
  );
}

class _HyModelDialog extends StatefulWidget {
  final ConversationController conversation;
  final HyModelAccess models;
  const _HyModelDialog({required this.conversation, required this.models});
  @override
  State<_HyModelDialog> createState() => _HyModelDialogState();
}

class _HyModelDialogState extends State<_HyModelDialog> {
  bool busy = true, exists = false;
  String error = '';
  @override
  void initState() {
    super.initState();
    check();
  }

  Future<void> check() async {
    try {
      final present = await widget.models.exists();
      if (mounted) {
        setState(() {
          exists = present;
          busy = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error = 'Could not check the local model.';
        });
      }
    }
  }

  Future<void> importModel() async {
    setState(() {
      busy = true;
      error = '';
    });
    try {
      await widget.models.importExisting();
      await check();
    } on PlatformException catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          error = switch (e.code) {
            'modelInvalid' => 'The file size or SHA-256 does not match the verified HY-C model.',
            'storage' => 'Not enough storage to copy the existing model. About 1.2 GB is required.',
            'busy' =>
              'A local model operation is still finishing. Please wait.',
            _ =>
              'Could not import the local model. Your previous model is kept.',
          };
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error = 'Could not import the local model.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: AlertDialog(
      title: const LText('HY-C · On-device translation'),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const LText('Korean ↔ English · Hy-MT2 1.8B Q4_K_M'),
              const SizedBox(height: 12),
              LText(
                !widget.models.supported
                    ? 'HY-C requires an ARM64 Android device.'
                    : exists
                    ? 'Existing model found. Its SHA-256 is checked before loading.'
                    : 'Model missing. Select the existing local GGUF file to use HY-C.',
              ),
              const SizedBox(height: 8),
              const LText(
                'No model download starts here. Model Lab has separate private storage; use an existing file from local device storage.',
              ),
              const SizedBox(height: 12),
              if (busy) ...[
                const LinearProgressIndicator(),
                const SizedBox(height: 8),
                const LText('Checking or copying the existing model…'),
              ],
              if (error.isNotEmpty)
                Semantics(
                  liveRegion: true,
                  child: LText(
                    error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              TextButton.icon(
                key: const ValueKey('hy-c-import'),
                onPressed: busy || !widget.models.supported
                    ? null
                    : importModel,
                icon: const Icon(Icons.file_open_outlined),
                label: const LText('Select existing GGUF file'),
              ),
              const Divider(),
              const LText('Confirm terminology meanings (optional)'),
              const SizedBox(height: 6),
              const LText(
                'Leave unchecked when unsure. Only matching expressions with a meaning you confirm are included. No place or situation is guessed. Review these choices when the topic changes.',
              ),
              for (final sense in HyTerminology.senseLabels.entries)
                CheckboxListTile(
                  key: ValueKey('hy-sense-${sense.key}'),
                  contentPadding: EdgeInsets.zero,
                  title: LText(sense.value),
                  value: widget.conversation.confirmedTermSenses.contains(
                    sense.key,
                  ),
                  onChanged: busy
                      ? null
                      : (v) => setState(() {
                          widget.conversation.confirmTermSense(
                            sense.key,
                            v == true,
                          );
                        }),
                ),
              const LText(
                'Machine translation may contain mistakes. Check names, quantities, negation and medical information.',
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: busy ? null : () => Navigator.pop(context),
          child: const LText('Close'),
        ),
      ],
    ),
  );
}

class TranslationReviewLabel extends StatelessWidget {
  final TranslationResult result;
  const TranslationReviewLabel({super.key, required this.result});
  @override
  Widget build(BuildContext context) =>
      const LText(UiMessages.cMachineNote, style: TextStyle(fontSize: 12));
}
