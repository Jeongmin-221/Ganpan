import 'package:flutter/material.dart';

import '../l10n/localization.dart';
import '../l10n/ui_messages.dart';

class TranslationCredit extends StatelessWidget {
  const TranslationCredit({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 8),
    child: LText(
      'Hy-MT2 1.8B · HY-C · On-device',
      style: TextStyle(fontSize: 12),
    ),
  );
}

void showTranslationInfo(BuildContext context) {
  showAboutDialog(
    context: context,
    applicationName: 'HY-C · Hy-MT2 1.8B',
    applicationVersion: 'Q4_K_M · On-device',
    children: const [
      LText(UiMessages.tTranslationLanguages),
      SizedBox(height: 12),
      LText(UiMessages.m568),
      SizedBox(height: 12),
      LText(UiMessages.cMachineNote),
      TranslationCredit(),
    ],
  );
}
