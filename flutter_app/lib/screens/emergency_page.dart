import '../widgets/common.dart';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../voice_service.dart';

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
        title: Text('$label · $number'),
        content: Text(
          'You are about to open the phone dialer for $number in Korea. Confirm the number before calling.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text('Open dialer · $number'),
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
            content: Text(
              'No phone dialer available. Dial $number manually in Korea.',
            ),
          ),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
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
      appBar: AppBar(title: const Text('Emergency help')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Emergency numbers in Korea',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
              gap(),
              const Text(
                'Emergency numbers in South Korea. When connected, say “English please” or “Interpreter please”.',
              ),
              gap(24),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xffbd4238),
                ),
                onPressed: () => confirm(context, '112', 'Police'),
                icon: const Icon(Icons.local_police_outlined),
                label: const Text('112 · Police'),
              ),
              gap(),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xffbd4238),
                ),
                onPressed: () => confirm(context, '119', 'Fire & ambulance'),
                icon: const Icon(Icons.emergency_outlined),
                label: const Text('119 · Fire & ambulance'),
              ),
              heading('Show or speak these phrases'),
              ...const [
                ('도와주세요.', 'Please help me.'),
                ('경찰을 불러 주세요.', 'Please call the police.'),
                ('구급차를 불러 주세요.', 'Please call an ambulance.'),
                ('아파요.', 'I am hurt / sick.'),
                ('한국어를 못해요.', 'I cannot speak Korean.'),
                ('영어 통역이 필요해요.', 'I need an English interpreter.'),
              ].map(
                (p) => Card(
                  elevation: 0,
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          p.$1,
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        gap(8),
                        Text(p.$2),
                        TextButton.icon(
                          onPressed: () => voice.say(p.$1),
                          icon: const Icon(Icons.volume_up_outlined),
                          label: const Text('Play Korean'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              ListenableBuilder(
                listenable: voice,
                builder: (_, _) => Text(
                  voice.status,
                  style: const TextStyle(color: Colors.blueGrey),
                ),
              ),
              gap(),
              const Text(
                'Source: Korea Tourism Organization · VISITKOREA. Phone calls require a supported device and service.',
                style: TextStyle(fontSize: 12, color: Colors.blueGrey),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
