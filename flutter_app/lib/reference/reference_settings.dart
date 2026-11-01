import 'package:flutter/material.dart';

import '../data/signs.dart';
import '../data/travel_catalog.dart';
import '../learning_store.dart';
import '../l10n/localization.dart';
import '../path/learning_path.dart';
import '../path/path_store.dart';
import '../screens/collection_page.dart';
import '../screens/home_dashboard.dart';
import '../screens/privacy_about_page.dart';
import '../screens/quiz_page.dart';
import '../screens/review_page.dart';
import '../screens/settings_panel.dart';
import '../screens/travel_vocabulary_page.dart';
import '../screens/voice_page.dart';
import '../voice_service.dart';
import '../translation/translation_configuration.dart';
import '../widgets/tester_token_settings.dart';
import 'reference_widgets.dart';

class ReferenceSettings extends StatelessWidget {
  final LearningStore store;
  final VoiceService voice;
  const ReferenceSettings({
    super.key,
    required this.store,
    required this.voice,
  });
  void open(BuildContext context, Widget page) {
    voice.stop();
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
  }

  Future<void> pick(
    BuildContext context,
    String title,
    List<(Object, String)> values,
    String key,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Rt(title, size: 22, weight: FontWeight.w800),
              const SizedBox(height: 16),
              for (final value in values)
                ListTile(
                  title: Rt(value.$2),
                  trailing: store.settings[key] == value.$1
                      ? const Ri('check', color: R.blue)
                      : null,
                  onTap: () {
                    store.setSetting(key, value.$1);
                    Navigator.pop(sheet);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> interests(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.white,
    isScrollControlled: true,
    builder: (sheet) => SafeArea(
      child: ListenableBuilder(
        listenable: store,
        builder: (sheet, _) => SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Rt('Interests', size: 22, weight: FontWeight.w800),
              const SizedBox(height: 12),
              for (final c in travelCategories)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Rt(c.name),
                  value: (store.settings['interests'] as List).contains(c.name),
                  onChanged: (selected) {
                    final values = List<String>.from(
                      store.settings['interests'] as List,
                    );
                    if (selected == true) {
                      values.add(c.name);
                    } else {
                      values.remove(c.name);
                    }
                    store.setSetting('interests', values);
                  },
                ),
              RButton(
                onTap: () => Navigator.pop(sheet),
                child: const Rt('Done', color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  Widget section(String title, List<Widget> children) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: RSurface(
              radius: 10,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Rt(
                title,
                size: 13,
                weight: FontWeight.w800,
                color: R.muted,
                spacing: .4,
              ),
            ),
          ),
        ),
        RSurface(
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: Color(0xffeef2f7),
                  ),
                children[i],
              ],
            ],
          ),
        ),
      ],
    ),
  );
  Widget row(
    String title, {
    Key? key,
    String? subtitle,
    String? value,
    Widget? trailing,
    VoidCallback? tap,
    Color color = R.ink,
  }) => InkWell(
    key: key,
    onTap: tap,
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Rt(title, color: color),
                  if (subtitle != null)
                    Rt(
                      subtitle,
                      size: 12,
                      weight: FontWeight.w400,
                      color: R.muted,
                    ),
                ],
              ),
            ),
            if (value != null) ...[
              const SizedBox(width: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: Rt(
                  value,
                  size: 14,
                  color: R.blue,
                  align: TextAlign.right,
                ),
              ),
              const SizedBox(width: 8),
            ],
            if (trailing != null)
              trailing
            else if (tap != null)
              const Ri('right', size: 18, color: R.muted),
          ],
        ),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      final locale = LocaleScope.of(context);
      final speed = (store.settings['speed'] as num).toDouble();
      final volume = (store.settings['volume'] as num).toDouble();
      final testerTokens = TranslationConfiguration.testerTokens;
      final selectedInterests = List<String>.from(
        store.settings['interests'] as List,
      );
      return ListView(
        primary: false,
        key: const PageStorageKey('reference-settings'),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          section('GENERAL', [
            row(
              'Display language',
              key: const ValueKey('settings-language'),
              value:
                  languageNames[localeId(
                    locale?.selected ?? const Locale('en'),
                  )],
              tap: () => showModalBottomSheet<void>(
                context: context,
                backgroundColor: Colors.white,
                isScrollControlled: true,
                builder: (sheet) => SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Rt(
                          'Display language',
                          size: 22,
                          weight: FontWeight.w800,
                        ),
                        const SizedBox(height: 12),
                        for (final language in uiLocales)
                          ListTile(
                            title: Rt(
                              languageNames[localeId(language)]!,
                              raw: true,
                            ),
                            trailing: locale?.selected == language
                                ? const Ri('check', color: R.blue)
                                : null,
                            onTap: () async {
                              final ok = await locale?.select(language);
                              if (!sheet.mounted) return;
                              if (ok == false) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Rt(
                                      'Could not save the display language.',
                                      color: Colors.white,
                                    ),
                                  ),
                                );
                              }
                              Navigator.pop(sheet);
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            row(
              'Show romanization',
              subtitle: 'e.g. 안녕하세요 · annyeonghaseyo',
              trailing: Switch(
                value: store.settings['roman'] == true,
                onChanged: (v) => store.setSetting('roman', v),
                activeTrackColor: R.blue,
                activeThumbColor: Colors.white,
                inactiveTrackColor: R.outline,
                inactiveThumbColor: Colors.white,
                trackOutlineColor: const WidgetStatePropertyAll(
                  Colors.transparent,
                ),
              ),
            ),
          ]),
          section('VOICE', [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Rt('Speech speed'),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xffeef2f7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        for (final option in [
                          (0.315, '0.75×'),
                          (.42, '1.0×'),
                          (.525, '1.25×'),
                        ])
                          Expanded(
                            child: RButton(
                              label: option.$2,
                              height: 40,
                              radius: 9,
                              padding: EdgeInsets.zero,
                              onTap: () {
                                voice.stop();
                                store.setSetting('speed', option.$1);
                              },
                              color: (speed - option.$1).abs() < .01
                                  ? Colors.white
                                  : Colors.transparent,
                              child: Rt(
                                option.$2,
                                raw: true,
                                size: 14,
                                weight: FontWeight.w800,
                                color: (speed - option.$1).abs() < .01
                                    ? R.blue
                                    : R.muted,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Rt('Volume'),
                      Rt(
                        '${(volume * 100).round()}%',
                        raw: true,
                        color: R.muted,
                        weight: FontWeight.w600,
                      ),
                    ],
                  ),
                  Slider(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 10,
                    ),
                    key: const ValueKey('tts-volume'),
                    value: volume,
                    onChanged: (v) => store.setSetting('volume', v),
                    onChangeEnd: voice.setOutputVolume,
                    activeColor: R.blue,
                    inactiveColor: R.soft,
                  ),
                ],
              ),
            ),
            row(
              'Preview voice',
              subtitle: '“안녕하세요”',
              trailing: RButton(
                onTap: () => voice.say('안녕하세요'),
                height: 44,
                radius: 999,
                color: R.soft,
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Ri('audio', size: 18, color: R.blue),
                    SizedBox(width: 6),
                    Rt(
                      'Play',
                      size: 14,
                      weight: FontWeight.w800,
                      color: R.blue,
                    ),
                  ],
                ),
              ),
            ),
            ListenableBuilder(
              listenable: voice,
              builder: (context, _) => voice.hasError
                  ? Padding(
                      padding: const EdgeInsets.all(12),
                      child: Rt(
                        voice.status,
                        size: 12,
                        weight: FontWeight.w400,
                        color: R.red,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ]),
          section('LEARNING', [
            row(
              'Daily goal',
              key: const ValueKey('settings-goal'),
              value: wordCountLabel(context, store.settings['goal'] as int),
              tap: () => pick(context, 'Daily goal', [
                for (final n in [1, 5, 10, 15, 20, 30])
                  (n, wordCountLabel(context, n)),
              ], 'goal'),
            ),
            row(
              'Interests',
              value: selectedInterests.isEmpty
                  ? 'Choose topics'
                  : selectedInterests.map((s) => rLabel(context, s)).join(', '),
              tap: () => interests(context),
            ),
            row(
              'Quiz pass score',
              value: '${store.settings['examPassPercent']}%',
              tap: () => pick(context, 'Quiz pass score', [
                for (final n in [60, 70, 80, 90, 100]) (n, '$n%'),
              ], 'examPassPercent'),
            ),
            row(
              'Reduce motion',
              subtitle: 'Fewer card animations',
              trailing: Switch(
                value: store.settings['reduceMotion'] == true,
                onChanged: (v) => store.setSetting('reduceMotion', v),
                activeTrackColor: R.blue,
                activeThumbColor: Colors.white,
                inactiveTrackColor: R.outline,
                inactiveThumbColor: Colors.white,
                trackOutlineColor: const WidgetStatePropertyAll(
                  Colors.transparent,
                ),
              ),
            ),
            row(
              'More practice',
              key: const ValueKey('settings-practice'),
              tap: () =>
                  open(context, ReferencePractice(store: store, voice: voice)),
            ),
          ]),
          section('INFO', [
            row('Privacy', tap: () => open(context, const PrivacyPolicyPage())),
            row(
              'About this app',
              tap: () => open(context, const AppInfoPage()),
            ),
            row(
              'Reset learning records',
              color: R.red,
              subtitle:
                  'Progress and saved phrases are stored on this device only.',
              tap: () => SettingsPanel(
                store: store,
                voice: voice,
              ).confirmReset(context),
            ),
          ]),
          if (testerTokens != null && testerTokens.available)
            section(uiKey(context, 'rDevelopment'), [
              TesterTokenSettingsButton(
                provider: testerTokens,
                beforeOpen: voice.stop,
                credentialsChanging: () {
                  voice.stop();
                },
              ),
            ]),
          if (store.warning != null) Rt(store.warning!, size: 12, color: R.red),
        ],
      );
    },
  );
}

class ReferencePractice extends StatefulWidget {
  final LearningStore store;
  final VoiceService voice;
  const ReferencePractice({
    super.key,
    required this.store,
    required this.voice,
  });
  @override
  State<ReferencePractice> createState() => _ReferencePracticeState();
}

class _ReferencePracticeState extends State<ReferencePractice> {
  late final path = PathStore(widget.store);
  final filter = CollectionFilter();
  void open(Widget page) {
    widget.voice.stop();
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));
  }

  void review() =>
      open(ReviewPage(store: widget.store, path: path, voice: widget.voice));
  void stages() => open(
    RPage(
      title: 'Stage practice',
      child: LearningPath(store: path, voice: widget.voice),
    ),
  );
  void collection() => open(
    RPage(
      title: 'Photo cards',
      child: CollectionPage(
        store: widget.store,
        voice: widget.voice,
        filter: filter,
        onLearnField: (id) async {
          await path.selectField(id);
          if (mounted) stages();
        },
        onReview: review,
      ),
    ),
  );
  @override
  void dispose() {
    path.dispose();
    filter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RPage(
    title: 'More practice',
    child: ListView(
      primary: false,
      padding: const EdgeInsets.all(16),
      children: [
        for (final item in <(String, String, VoidCallback)>[
          ('Stage practice', 'navLearn', stages),
          ('Photo cards', 'sign', collection),
          ('Review', 'review', review),
          (
            'Quiz',
            'word',
            () => open(
              QuizPage(
                store: widget.store,
                items: signCards,
                title: 'Sign quiz',
              ),
            ),
          ),
          (
            'Speaking practice',
            'mic',
            () => open(VoicePage(voice: widget.voice)),
          ),
          (
            'Saved phrases',
            'bookmark',
            () => open(
              TravelVocabularyPage(store: widget.store, voice: widget.voice),
            ),
          ),
          (
            'Learning history',
            'flag',
            () => open(
              RPage(
                title: 'Learning history',
                child: HomeDashboard(
                  path: path,
                  voice: widget.voice,
                  onContinue: stages,
                  onVocabulary: collection,
                  onReview: review,
                ),
              ),
            ),
          ),
        ]) ...[
          RSurface(
            child: ListTile(
              leading: Ri(item.$2, color: R.blue),
              title: Rt(item.$1),
              trailing: const Ri('right', size: 18, color: R.muted),
              onTap: item.$3,
            ),
          ),
          const SizedBox(height: 10),
        ],
      ],
    ),
  );
}
