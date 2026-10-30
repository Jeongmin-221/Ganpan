import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Official, unmodified attribution badge supplied by Google.
class TranslationCredit extends StatelessWidget {
  const TranslationCredit({super.key});
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton(
      onPressed: () async {
        final opened = await launchUrl(
          Uri.parse('https://translate.google.com'),
        );
        if (!opened && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: LText('Google Translate: https://translate.google.com'),
            ),
          );
        }
      },
      child: Image.asset(
        'assets/translation/google-translate.png',
        height: 24,
        fit: BoxFit.contain,
        semanticLabel: ui(context, UiMessages.m565),
      ),
    ),
  );
}

void showTranslationInfo(BuildContext context, {bool server = false}) {
  if (server) {
    showDialog<void>(
      context: context,
      builder: (context) => const AlertDialog(
        title: LText(UiMessages.serverOnline),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LText(UiMessages.serverPrivacy),
            SizedBox(height: 12),
            LText(UiMessages.serverUnverified),
          ],
        ),
      ),
    );
    return;
  }
  showAboutDialog(
    context: context,
    applicationName: ui(context, UiMessages.m566),
    applicationVersion: ui(context, UiMessages.m567),
    children: const [
      LText(UiMessages.tTranslationLanguages),
      SizedBox(height: 12),
      LText(UiMessages.m568),
      SizedBox(height: 12),
      LText(UiMessages.m569),
      TranslationCredit(),
    ],
  );
}
