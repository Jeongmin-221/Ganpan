import 'package:flutter/material.dart';

import '../l10n/localization.dart';
import '../l10n/ui_messages.dart';
import '../travel/travel_store.dart';

class TranslationCredit extends StatelessWidget {
  final String? engine, origin;
  const TranslationCredit({super.key, this.engine, this.origin});
  TranslationCredit.forPhrase(SavedPhrase phrase, {super.key})
    : engine = phrase.engine,
      origin = phrase.origin;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(
      engine == 'hy-c' && origin == 'device'
          ? ui(context, 'Hy-MT2 1.8B · HY-C · On-device')
          : engine != null
          ? uiKey(context, 'sEngineSource', args: [engine!])
          : origin == 'sign'
          ? uiKey(context, 'sSignSource')
          : origin == 'server'
          ? ui(context, UiMessages.sRemoteSource)
          : ui(context, UiMessages.sUnknownSource),
      style: const TextStyle(fontSize: 12),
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
      TranslationCredit(engine: 'hy-c', origin: 'device'),
    ],
  );
}
