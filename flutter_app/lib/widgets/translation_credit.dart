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
              content: Text('Google Translate: https://translate.google.com'),
            ),
          );
        }
      },
      child: Image.asset(
        'assets/translation/google-translate.png',
        height: 24,
        fit: BoxFit.contain,
        semanticLabel: 'Powered by Google Translate',
      ),
    ),
  );
}

void showTranslationInfo(BuildContext context) => showAboutDialog(
  context: context,
  applicationName: 'Ganpan Interpreter',
  applicationVersion: 'On-device translation',
  children: const [
    Text(
      'Translation is powered by Google ML Kit. The Flutter bridge is maintained by flutter-ml.dev. Language models are downloaded over Wi-Fi. Translation text is processed on your device. Microphone input uses a separate device speech provider.',
    ),
    SizedBox(height: 12),
    Text(
      'Automatic translations may contain errors. Google provides no translation warranties, including accuracy, reliability, merchantability, fitness for a particular purpose or noninfringement. Verify important expressions.',
    ),
    TranslationCredit(),
  ],
);
