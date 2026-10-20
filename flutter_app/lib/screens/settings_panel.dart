import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';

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
    appBar: GanpanAppBar(context: context, title: const LText(UiMessages.m424)),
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
        title: const LText(UiMessages.m425),
        content: const LText(UiMessages.m426),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const LText(UiMessages.m269),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const LText(UiMessages.m427),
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
    child: LText(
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
        title: UiMessages.m428,
        subtitle: UiMessages.m429,
        art: 'book',
      ),
      CozySurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            section(context, UiMessages.x1016fcb2b4),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const LText(UiMessages.m431),
              subtitle: const LText(UiMessages.m432),
              value: store.settings['roman'] as bool,
              onChanged: (value) => store.setSetting('roman', value),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              initialValue: store.settings['goal'] as int,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: ui(context, UiMessages.m433),
              ),
              items: List.generate(
                30,
                (i) => DropdownMenuItem(
                  value: i + 1,
                  child: LText('${i + 1} cards'),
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
            section(context, UiMessages.m434),
            LText(
              UiMessages.m435,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 4),
            LText(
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
                  (UiMessages.m437, .3),
                  (UiMessages.m438, .42),
                  (UiMessages.m439, .58),
                ])
                  ChoiceChip(
                    label: LText(option.$1),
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
              label: UiMessages.m440,
            ),
            ListenableBuilder(
              listenable: voice,
              builder: (_, _) => LText(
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
            section(context, UiMessages.m441),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children:
                  [
                        UiMessages.m112,
                        UiMessages.m116,
                        UiMessages.m003,
                        UiMessages.m123,
                        UiMessages.m001,
                      ]
                      .map(
                        (category) => FilterChip(
                          label: LText(category),
                          selected: (store.settings['interests'] as List)
                              .contains(category),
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
            section(context, UiMessages.m442),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const LText(UiMessages.m443),
              subtitle: const LText(UiMessages.m444),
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
        title: const LText(UiMessages.m445),
        subtitle: const LText(UiMessages.m446),
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(Icons.translate_outlined),
        title: const LText(UiMessages.m317),
        subtitle: const LText(UiMessages.m447),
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
        title: const LText(UiMessages.m427),
        subtitle: LText(
          store.recoveryRequired ? UiMessages.m448 : UiMessages.m449,
        ),
        onTap: () => confirmReset(context),
      ),
      if (store.warning != null)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: LText(
            store.warning!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
    ],
  );
}
