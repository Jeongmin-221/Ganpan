import 'package:flutter/material.dart';

import '../learning_store.dart';
import '../voice_service.dart';
import '../widgets/korean_audio_button.dart';
import '../theme/app_theme.dart';
import '../widgets/cozy_widgets.dart';
import 'voice_page.dart';

class SettingsPage extends StatelessWidget {
  final LearningStore store;
  final VoiceService voice;
  const SettingsPage({super.key, required this.store, required this.voice});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListenableBuilder(
            listenable: store,
            builder: (context, _) => SingleChildScrollView(
              key: const PageStorageKey('settings-scroll'),
              padding: const EdgeInsets.all(16),
              child: SettingsPanel(store: store, voice: voice),
            ),
          ),
        ),
      ),
    ),
  );
}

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

  Widget section(BuildContext context, String title) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 8),
    child: Text(
      title,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(color: blue, fontWeight: FontWeight.w700),
    ),
  );
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const CozyHeader(
        title: 'Make it yours',
        subtitle: 'A comfortable pace for your Korean journey.',
        art: 'book',
      ),
      CozySurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            section(context, 'Learning'),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Romanization'),
              subtitle: const Text('Reading hints after revealing a meaning'),
              value: store.settings['roman'] as bool,
              onChanged: (value) => store.setSetting('roman', value),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: store.settings['goal'] as int,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Daily goal'),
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
          ],
        ),
      ),
      const SizedBox(height: 12),
      CozySurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            section(context, 'Voice'),
            Text(
              'Korean voice speed',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 4),
            Text(
              '${((store.settings['speed'] as num) / .42).toStringAsFixed(1)}× learning speed',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Slider(
              value: (store.settings['speed'] as num).toDouble(),
              min: .2,
              max: .65,
              divisions: 9,
              label: ((store.settings['speed'] as num) / .42).toStringAsFixed(
                1,
              ),
              onChanged: (value) {
                store.setSetting('speed', value);
                voice.rate = value;
              },
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final option in [
                  ('Slow', .3),
                  ('Normal', .42),
                  ('Fast', .58),
                ])
                  ChoiceChip(
                    label: Text(option.$1),
                    selected:
                        ((store.settings['speed'] as num) - option.$2).abs() <
                        .01,
                    onSelected: (_) {
                      store.setSetting('speed', option.$2);
                      voice.rate = option.$2;
                    },
                  ),
              ],
            ),
            KoreanAudioButton(
              voice: voice,
              text: '안녕하세요. 반갑습니다.',
              label: 'Preview Korean voice',
            ),
            ListenableBuilder(
              listenable: voice,
              builder: (_, _) => Text(
                voice.status,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      CozySurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            section(context, 'Interests'),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: ['Cafe', 'Food', 'Shopping', 'Convenience', 'Transport']
                  .map(
                    (category) => FilterChip(
                      label: Text(category),
                      selected: (store.settings['interests'] as List).contains(
                        category,
                      ),
                      onSelected: (value) {
                        final interests = List<String>.from(
                          store.settings['interests'] as List,
                        );
                        if (value) {
                          interests.add(category);
                        } else {
                          interests.remove(category);
                        }
                        store.setSetting('interests', interests);
                      },
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      CozySurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            section(context, 'Comfort'),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('Reduce motion'),
              subtitle: const Text('Simpler card transitions'),
              value: store.settings['reduceMotion'] as bool,
              onChanged: (value) => store.setSetting('reduceMotion', value),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      const Divider(height: 32),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.info_outline),
        title: const Text('About Ganpan'),
        subtitle: const Text(
          'Photo-based Korean learning · v1.0\nAI-generated sign examples.\nRecords stay on this device. No account or cloud sync.',
        ),
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.translate_outlined),
        title: const Text('Future: voice translation'),
        subtitle: const Text(
          'Speech input only. Translation is not connected.',
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => VoicePage(voice: voice, interpreter: true),
          ),
        ),
      ),
      const Divider(height: 32),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.restart_alt, color: Color(0xffb74036)),
        title: const Text('Reset learning data'),
        subtitle: Text(
          store.recoveryRequired
              ? 'Stored data needs recovery. Confirm a fresh start to enable saving.'
              : 'Resets card records only. Stage progress and preferences are retained.',
        ),
        onTap: () => confirmReset(context),
      ),
      if (store.warning != null)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            store.warning!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
    ],
  );
}
