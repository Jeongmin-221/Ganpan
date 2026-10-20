import 'package:flutter/material.dart';

import '../learning_store.dart';
import '../voice_service.dart';
import 'voice_page.dart';

class SettingsPanel extends StatelessWidget {
  final LearningStore store;
  final VoiceService voice;
  const SettingsPanel({super.key, required this.store, required this.voice});
  Future<void> confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Reset learning data?'),
        content: const Text(
          'This starts a fresh learning record on this device. Your preferences stay unchanged. Existing stored data is kept as a recovery backup.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Reset learning data'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await voice.stop();
      await store.resetConfirmed();
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Make it yours',
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: Color(0xff17324d),
        ),
      ),
      const SizedBox(height: 20),
      const Text(
        'LEARNING',
        style: TextStyle(
          letterSpacing: 1.4,
          fontSize: 11,
          color: Colors.blueGrey,
        ),
      ),
      const SizedBox(height: 8),
      Card(
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('Romanization'),
              subtitle: const Text(
                'Show reading hints after revealing the meaning',
              ),
              value: store.settings['roman'] as bool,
              onChanged: (v) => store.setSetting('roman', v),
            ),
            ListTile(
              title: const Text('Daily goal'),
              trailing: DropdownButton<int>(
                value: store.settings['goal'] as int,
                items: List.generate(
                  30,
                  (i) => DropdownMenuItem(
                    value: i + 1,
                    child: Text('${i + 1} cards'),
                  ),
                ),
                onChanged: (v) {
                  if (v != null) store.setSetting('goal', v);
                },
              ),
            ),
            ListTile(
              title: const Text('Korean voice speed'),
              subtitle: Text(
                '${((store.settings['speed'] as num) / .42).toStringAsFixed(1)}× learning speed',
              ),
            ),
            Slider(
              value: (store.settings['speed'] as num).toDouble(),
              min: .2,
              max: .65,
              divisions: 9,
              label: ((store.settings['speed'] as num) / .42).toStringAsFixed(
                1,
              ),
              onChanged: (v) => store.setSetting('speed', v),
            ),
            TextButton.icon(
              onPressed: () => voice.say('안녕하세요.'),
              icon: const Icon(Icons.volume_up_outlined),
              label: const Text('Preview Korean voice'),
            ),
            ListenableBuilder(
              listenable: voice,
              builder: (_, _) => Padding(
                padding: const EdgeInsets.all(12),
                child: Text(voice.status, style: const TextStyle(fontSize: 12)),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 20),
      const Text(
        'YOUR INTERESTS',
        style: TextStyle(
          letterSpacing: 1.4,
          fontSize: 11,
          color: Colors.blueGrey,
        ),
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: ['Cafe', 'Food', 'Shopping', 'Convenience', 'Transport']
            .map(
              (c) => FilterChip(
                label: Text(c),
                selected: (store.settings['interests'] as List).contains(c),
                onSelected: (v) {
                  final interests = List<String>.from(
                    store.settings['interests'] as List,
                  );
                  if (v) {
                    interests.add(c);
                  } else {
                    interests.remove(c);
                  }
                  store.setSetting('interests', interests);
                },
              ),
            )
            .toList(),
      ),
      const SizedBox(height: 20),
      Card(
        child: SwitchListTile(
          title: const Text('Reduce motion'),
          subtitle: const Text('Simpler card transitions'),
          value: store.settings['reduceMotion'] as bool,
          onChanged: (v) => store.setSetting('reduceMotion', v),
        ),
      ),
      const SizedBox(height: 20),
      Card(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('About Ganpan'),
              subtitle: const Text(
                'Korean, around you.\nPhoto-based Korean learning · v1.0\nAI-generated sign examples, not real business photos.\nRecords stay on this device. No account or cloud sync.',
              ),
            ),
            ListTile(
              leading: const Icon(Icons.translate_outlined),
              title: const Text('Future: voice translation'),
              subtitle: const Text(
                'Translation is not connected. Speech transcription only.',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => VoicePage(voice: voice, interpreter: true),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.restart_alt, color: Color(0xffbd4238)),
              title: const Text('Reset learning data'),
              subtitle: Text(
                store.recoveryRequired
                    ? 'Stored data needs recovery. Confirm a fresh start to enable saving.'
                    : 'Requires confirmation. Preferences are retained.',
              ),
              onTap: () => confirmReset(context),
            ),
          ],
        ),
      ),
      if (store.warning != null)
        Padding(padding: const EdgeInsets.all(12), child: Text(store.warning!)),
    ],
  );
}
