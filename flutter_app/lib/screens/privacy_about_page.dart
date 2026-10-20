import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../l10n/localization.dart';
import '../l10n/ui_messages.dart';

class PolicyLayout extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const PolicyLayout({super.key, required this.title, required this.children});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: GanpanAppBar(context: context, title: LText(title)),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: children,
          ),
        ),
      ),
    ),
  );
}

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});
  @override
  Widget build(BuildContext context) => PolicyLayout(
    title: UiMessages.privacyTitle,
    children: [
      LText(
        UiMessages.privacyDraft,
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 12),
      const LText(UiMessages.privacyIntro),
      for (final section in const [
        (UiMessages.privacyLocalTitle, UiMessages.privacyLocal),
        (UiMessages.privacyMicTitle, UiMessages.privacyMic),
        (UiMessages.privacyVoiceTitle, UiMessages.privacyVoice),
        (UiMessages.privacyTranslationTitle, UiMessages.privacyTranslation),
        (UiMessages.privacySavedTitle, UiMessages.privacySaved),
        (UiMessages.privacyDeleteTitle, UiMessages.privacyDelete),
        (UiMessages.privacyExternalTitle, UiMessages.privacyExternal),
        (UiMessages.privacyReleaseTitle, UiMessages.privacyRelease),
      ]) ...[
        const SizedBox(height: 24),
        LText(section.$1, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        LText(section.$2),
      ],
    ],
  );
}

class DataManagementPage extends StatelessWidget {
  final VoidCallback onResetCards;
  final VoidCallback? onResetStages;
  const DataManagementPage({
    super.key,
    required this.onResetCards,
    this.onResetStages,
  });
  @override
  Widget build(BuildContext context) => PolicyLayout(
    title: UiMessages.dataManagement,
    children: [
      const LText(UiMessages.privacyDelete),
      const SizedBox(height: 20),
      OutlinedButton(
        onPressed: onResetCards,
        child: const LText(UiMessages.m427),
      ),
      if (onResetStages != null)
        OutlinedButton(
          onPressed: onResetStages,
          child: const LText(UiMessages.m473),
        ),
    ],
  );
}

class AppInfoPage extends StatefulWidget {
  const AppInfoPage({super.key});
  @override
  State<AppInfoPage> createState() => _AppInfoState();
}

class _AppInfoState extends State<AppInfoPage> {
  late Future<PackageInfo> info = PackageInfo.fromPlatform();
  @override
  Widget build(BuildContext context) => PolicyLayout(
    title: UiMessages.appInfo,
    children: [
      Text('Ganpan', style: Theme.of(context).textTheme.headlineMedium),
      const SizedBox(height: 12),
      FutureBuilder<PackageInfo>(
        future: info,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Column(
              children: [
                const LText(UiMessages.versionUnavailable),
                TextButton(
                  onPressed: () =>
                      setState(() => info = PackageInfo.fromPlatform()),
                  child: const LText(UiMessages.m211),
                ),
              ],
            );
          }
          if (!snapshot.hasData) return const LinearProgressIndicator();
          final value = snapshot.data!;
          return Text('${value.version} (${value.buildNumber})');
        },
      ),
      const SizedBox(height: 16),
      const LText(UiMessages.appDescription),
      const SizedBox(height: 20),
      OutlinedButton(
        onPressed: () =>
            showLicensePage(context: context, applicationName: 'Ganpan'),
        child: const LText(UiMessages.licenses),
      ),
    ],
  );
}
