import 'package:flutter/material.dart';

import '../l10n/localization.dart';
import '../l10n/ui_messages.dart';
import '../translation/conversation_controller.dart';
import '../translation/translation_configuration.dart';
import '../translation/translation_service.dart';
import 'tester_token_settings.dart';

/// Presentation only. No HTTP, token management or persisted backend preference.
class TranslationModeBar extends StatelessWidget {
  final ConversationController conversation;
  const TranslationModeBar({super.key, required this.conversation});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (TranslationConfiguration.serverEnabled)
        Wrap(
          spacing: 8,
          children: [
            if (TranslationConfiguration.testerTokens case final provider?)
              TesterTokenSettingsButton(
                provider: provider,
                beforeOpen: () async {
                  conversation.cancelTranslation();
                  await conversation.stopAudio();
                },
                credentialsChanging: conversation.cancelTranslation,
              ),
            for (final online in [false, true])
              ChoiceChip(
                key: ValueKey(
                  online
                      ? 'translation-server-mode'
                      : 'translation-device-mode',
                ),
                label: LText(
                  online ? UiMessages.serverOnline : UiMessages.serverDevice,
                ),
                selected: online == conversation.serverMode,
                onSelected: conversation.busy && !conversation.serverMode
                    ? null
                    : (_) => conversation.selectBackend(online),
              ),
          ],
        ),
      if (conversation.serverMode) ...[
        const LText(UiMessages.serverPrivacy, style: TextStyle(fontSize: 12)),
        if (conversation.busy)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              key: const ValueKey('cancel-server-translation'),
              onPressed: conversation.cancelTranslation,
              child: const LText(UiMessages.serverCancel),
            ),
          ),
      ] else
        const LText(
          UiMessages.serverOfflineCaution,
          style: TextStyle(fontSize: 12),
        ),
    ],
  );
}

class ServerTranslationReviewLabel extends StatelessWidget {
  final TranslationResult result;
  const ServerTranslationReviewLabel({super.key, required this.result});
  @override
  Widget build(BuildContext context) =>
      result.origin != TranslationOrigin.server
      ? const SizedBox.shrink()
      : LText(
          result.verified
              ? UiMessages.serverVerified
              : UiMessages.serverUnverified,
          key: const ValueKey('server-translation-review'),
          style: const TextStyle(fontSize: 12),
        );
}
