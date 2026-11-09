import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';

import 'package:flutter/material.dart';

import '../learning_store.dart';
import '../voice_service.dart';
import '../widgets/korean_audio_button.dart';
import '../theme/app_theme.dart';
import '../widgets/cozy_widgets.dart';
import '../widgets/travel_content.dart';
import 'voice_page.dart';
import 'privacy_about_page.dart';

class SettingsPage extends StatelessWidget {
  final LearningStore store;
  final VoiceService voice;
  final VoidCallback? onResetStages;
  const SettingsPage({
    super.key,
    required this.store,
    required this.voice,
    this.onResetStages,
  });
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
              child: SettingsPanel(
                store: store,
                voice: voice,
                onResetStages: onResetStages,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

enum SettingsGroup { learning, speech, advanced }

class SettingsPanel extends StatelessWidget {
  final LearningStore store;
  final VoiceService voice;
  final VoidCallback? onResetStages;
  final bool showHeader;
  final SettingsGroup? group;
  const SettingsPanel({
    super.key,
    required this.store,
    required this.voice,
    this.onResetStages,
    this.showHeader = true,
    this.group,
  });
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
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showHeader)
          const CozyHeader(
            title: UiMessages.m428,
            subtitle: UiMessages.m429,
            art: 'book',
          ),
        if (group == null || group == SettingsGroup.learning)
          CozySurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                section(context, UiMessages.learningSettings),
                DropdownButtonFormField<int>(
                  key: const ValueKey('exam-pass-threshold'),
                  initialValue: store.settings['examPassPercent'] as int,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: ui(context, UiMessages.examPass),
                  ),
                  items: [
                    for (final value in [60, 70, 80, 90, 100])
                      DropdownMenuItem(
                        value: value,
                        child: LText('$value%', raw: true),
                      ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      store.setSetting('examPassPercent', value);
                    }
                  },
                ),
                const SizedBox(height: 8),
                const LText(UiMessages.examHint),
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
        if (group == null || group == SettingsGroup.learning)
          const SizedBox(height: 12),
        if (group == null || group == SettingsGroup.speech)
          CozySurface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                section(context, UiMessages.audioSettings),
                const LText(UiMessages.ttsVolume),
                LText(
                  '${((store.settings['volume'] as num) * 100).round()}%',
                  raw: true,
                ),
                Slider(
                  key: const ValueKey('tts-volume'),
                  value: (store.settings['volume'] as num).toDouble(),
                  min: 0,
                  max: 1,
                  divisions: 100,
                  semanticFormatterCallback: (value) =>
                      '${(value * 100).round()}%',
                  label:
                      '${((store.settings['volume'] as num) * 100).round()}%',
                  onChanged: (value) {
                    store.setSetting('volume', value);
                    voice.setOutputVolume(value);
                  },
                ),
                const LText(UiMessages.ttsVolumeHint),
                const SizedBox(height: 16),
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
                  key: const ValueKey('tts-speed'),
                  value: (store.settings['speed'] as num).toDouble(),
                  min: .2,
                  max: .65,
                  divisions: 9,
                  label: ((store.settings['speed'] as num) / .42)
                      .toStringAsFixed(1),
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
                            ((store.settings['speed'] as num) - option.$2)
                                .abs() <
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
                OutlinedButton.icon(
                  onPressed: () => voice.sayEnglish('Hello. Nice to meet you.'),
                  icon: const Icon(Icons.volume_up_outlined),
                  label: const LText(UiMessages.previewEnglish),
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
        if (group == null || group == SettingsGroup.speech)
          const SizedBox(height: 12),
        if (group == null || group == SettingsGroup.learning)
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
        if (group == null || group == SettingsGroup.learning)
          const SizedBox(height: 12),
        if (group == null || group == SettingsGroup.advanced)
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
        if (group == null || group == SettingsGroup.advanced)
          const SizedBox(height: 12),
        if (group == null) const LanguageSettingsSection(),
        if (group == null || group == SettingsGroup.advanced) ...[
          section(context, UiMessages.privacyAbout),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.privacy_tip_outlined),
            title: const LText(UiMessages.privacyTitle),
            subtitle: const LText(UiMessages.privacyDraft),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const PrivacyPolicyPage(),
              ),
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.storage_outlined),
            title: const LText(UiMessages.dataManagement),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => DataManagementPage(
                  onResetCards: () => confirmReset(context),
                  onResetStages: onResetStages,
                ),
              ),
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.info_outline),
            title: const LText(UiMessages.appInfo),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const AppInfoPage()),
            ),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.description_outlined),
            title: const LText(UiMessages.licenses),
            onTap: () =>
                showLicensePage(context: context, applicationName: 'Traversation'),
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
          if (onResetStages != null)
            TextButton(
              onPressed: onResetStages,
              child: const LText(UiMessages.m473),
            ),
        ],
        if (store.warning != null)
          LText(
            store.warning!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    ),
  );
}

class LanguageSettingsSection extends StatelessWidget {
  final bool showTitle;
  const LanguageSettingsSection({super.key, this.showTitle = true});
  @override
  Widget build(BuildContext context) {
    final controller = LocaleScope.of(context);
    final selected = supportedLocale(Localizations.localeOf(context));
    return CozySurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showTitle)
            LText('Language', style: Theme.of(context).textTheme.titleSmall),
          for (final locale in uiLocales)
            ListTile(
              contentPadding: EdgeInsets.zero,
              selected: selected == locale,
              title: Text(languageNames[localeId(locale)]!),
              leading: Icon(
                selected == locale
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
              ),
              onTap: controller == null
                  ? null
                  : () async {
                      final ok = await controller.select(locale);
                      if (!ok && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: LText(
                              'Language could not be saved. Please retry.',
                            ),
                          ),
                        );
                      }
                    },
            ),
        ],
      ),
    );
  }
}

class MainSettingsView extends StatelessWidget {
  final LearningStore store;
  final VoiceService voice;
  final VoidCallback onResetStages;
  final List<Widget> learningActions;
  const MainSettingsView({
    super.key,
    required this.store,
    required this.voice,
    required this.onResetStages,
    this.learningActions = const [],
  });
  @override
  Widget build(BuildContext context) {
    void open(String title, Widget child) => Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => TravelPageFrame(
          title: title,
          child: ListenableBuilder(
            listenable: store,
            builder: (context, _) => SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: child,
            ),
          ),
        ),
      ),
    );
    Widget section(String key) => Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Text(
        uiKey(context, key),
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(color: blue, fontWeight: FontWeight.w700),
      ),
    );
    Widget row(
      String key,
      IconData icon,
      String title,
      VoidCallback onTap, {
      String? value,
    }) => ListTile(
      key: ValueKey(key),
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(icon),
      title: Text(title),
      subtitle: value == null ? null : Text(value),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
      onTap: onTap,
    );
    final locale = supportedLocale(Localizations.localeOf(context));
    return SingleChildScrollView(
      key: const PageStorageKey('my-scroll'),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          section('uGeneral'),
          row(
            'settings-language',
            Icons.language_rounded,
            ui(context, 'Language'),
            () => open(
              'Language',
              const LanguageSettingsSection(showTitle: false),
            ),
            value: languageNames[localeId(locale)],
          ),
          const Divider(height: 1),
          row(
            'settings-speech',
            Icons.volume_up_outlined,
            uiKey(context, 'uSpeech'),
            () => open(
              uiKey(context, 'uSpeech'),
              SettingsPanel(
                store: store,
                voice: voice,
                showHeader: false,
                group: SettingsGroup.speech,
              ),
            ),
            value:
                '${((store.settings['speed'] as num) / .42).toStringAsFixed(1)}× · ${((store.settings['volume'] as num) * 100).round()}%',
          ),
          section('uLearning'),
          row(
            'settings-learning',
            Icons.tune_rounded,
            uiKey(context, 'uLearningPreferences'),
            () => open(
              uiKey(context, 'uLearningPreferences'),
              SettingsPanel(
                store: store,
                voice: voice,
                showHeader: false,
                group: SettingsGroup.learning,
              ),
            ),
          ),
          const Divider(height: 1),
          row(
            'settings-advanced',
            Icons.settings_outlined,
            uiKey(context, 'uAdvancedSettings'),
            () => open(
              uiKey(context, 'uAdvancedSettings'),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SettingsPanel(
                    store: store,
                    voice: voice,
                    onResetStages: onResetStages,
                    showHeader: false,
                    group: SettingsGroup.advanced,
                  ),
                  ...learningActions,
                ],
              ),
            ),
          ),
          section('uAbout'),
          row(
            'settings-privacy',
            Icons.privacy_tip_outlined,
            ui(context, 'Privacy policy'),
            () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const PrivacyPolicyPage(),
              ),
            ),
          ),
          const Divider(height: 1),
          row(
            'settings-info',
            Icons.info_outline_rounded,
            ui(context, 'App information'),
            () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const AppInfoPage()),
            ),
          ),
        ],
      ),
    );
  }
}
