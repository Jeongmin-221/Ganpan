import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';
import '../widgets/common.dart';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../voice_service.dart';

// Shared with the travel hub; the confirmation and dialer flow stay here.
const emergencyContacts = [
  (
    number: '112',
    label: UiMessages.m276,
    caption: UiMessages.x08c0455146,
    icon: Icons.local_police_outlined,
  ),
  (
    number: '119',
    label: UiMessages.m277,
    caption: UiMessages.x9457b51248,
    icon: Icons.emergency_outlined,
  ),
];

class EmergencyPage extends StatelessWidget {
  final VoiceService voice;
  const EmergencyPage({super.key, required this.voice});
  Future<void> confirm(
    BuildContext context,
    String number,
    String label,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: LText('$label · $number'),
        content: LText(
          'You are about to open the phone dialer for $number in Korea. Confirm the number before calling.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const LText(UiMessages.m269),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: LText('Open dialer · $number'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final opened = await launchUrl(Uri(scheme: 'tel', path: number));
      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LText(
              'No phone dialer available. Dial $number manually in Korea.',
            ),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: LText(
              'Cannot open a phone dialer. Dial $number manually in Korea.',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    onPopInvokedWithResult: (didPop, result) {
      if (didPop) voice.stop();
    },
    child: Scaffold(
      appBar: GanpanAppBar(
        showSos: false,
        context: context,
        title: const LText(UiMessages.m273),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const LText(
                UiMessages.m274,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              gap(),
              const LText(UiMessages.m275),
              gap(24),
              for (final contact in emergencyContacts) ...[
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xffbd4238),
                  ),
                  onPressed: () =>
                      confirm(context, contact.number, contact.label),
                  icon: Icon(contact.icon),
                  label: LText(contact.caption),
                ),
                gap(),
              ],
              heading(UiMessages.m278),
              ...const [
                ('도와주세요.', UiMessages.m279),
                ('경찰을 불러 주세요.', UiMessages.m280),
                ('구급차를 불러 주세요.', UiMessages.m281),
                ('아파요.', UiMessages.m282),
                ('한국어를 못해요.', UiMessages.m283),
                ('영어 통역이 필요해요.', UiMessages.m284),
              ].map(
                (p) => Card(
                  elevation: 0,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LText(
                          p.$1,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        gap(8),
                        LText(p.$2),
                        TextButton.icon(
                          onPressed: () => voice.say(p.$1),
                          icon: const Icon(Icons.volume_up_outlined),
                          label: const LText(UiMessages.m285),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              ListenableBuilder(
                listenable: voice,
                builder: (_, _) => LText(
                  voice.status,
                  style: const TextStyle(color: Colors.blueGrey),
                ),
              ),
              gap(),
              const LText(
                UiMessages.m286,
                style: TextStyle(fontSize: 12, color: Colors.blueGrey),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
