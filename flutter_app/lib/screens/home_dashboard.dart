import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';
import '../l10n/content_localization.dart';

import 'package:flutter/material.dart';

import '../voice_service.dart';
import '../widgets/korean_audio_button.dart';
import '../path/dashboard_facts.dart';
import '../path/path_store.dart';
import '../path/village_art.dart';
import '../theme/cozy_tokens.dart';
import '../widgets/cozy_widgets.dart';
import 'card_preview.dart';

class HomeDashboard extends StatelessWidget {
  final PathStore path;
  final VoiceService voice;
  final VoidCallback onContinue, onVocabulary, onReview;
  const HomeDashboard({
    super.key,
    required this.path,
    required this.voice,
    required this.onContinue,
    required this.onVocabulary,
    required this.onReview,
  });
  @override
  Widget build(BuildContext context) {
    final facts = DashboardFacts(path);
    final store = path.learning;
    return SingleChildScrollView(
      key: const PageStorageKey('home-scroll'),
      padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CozyHeader(
            eyebrow: UiMessages.m287,
            title: facts.greeting,
            subtitle: UiMessages.m288,
            art: 'welcome',
          ),
          if (path.warning != null || store.warning != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: LText(
                path.warning ?? store.warning!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          CozySurface(
            tint: CozyColors.sky,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    VillageScene(fieldId: facts.field.id, size: 55),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          LText(
                            UiMessages.m289,
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          const SizedBox(height: 4),
                          LText(
                            facts.field.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          LText(
                            facts.fieldComplete
                                ? UiMessages.m290
                                : 'Stage ${facts.current.order} / ${facts.stages.length} · ${facts.current.name}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                LinearProgressIndicator(value: facts.progress),
                const SizedBox(height: 7),
                LText(
                  '${facts.completed} / ${facts.stages.length} stages complete · ${(facts.progress * 100).round()}%',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  key: const ValueKey('home-continue'),
                  onPressed: path.recoveryRequired ? null : onContinue,
                  icon: Icon(
                    facts.fieldComplete
                        ? Icons.replay_rounded
                        : Icons.play_arrow_rounded,
                  ),
                  label: LText(
                    facts.fieldComplete ? UiMessages.m210 : UiMessages.m293,
                  ),
                ),
              ],
            ),
          ),
          CozySection(
            UiMessages.m294,
            action: TextButton(
              key: const ValueKey('home-vocabulary-all'),
              onPressed: onVocabulary,
              child: const LText(UiMessages.m295),
            ),
          ),
          if (facts.vocabulary.isEmpty)
            CozyEmpty(
              title: UiMessages.m296,
              message:
                  'Finish a lesson in ${facts.field.name} to start your own little wordbook.',
              action: TextButton(
                onPressed: onContinue,
                child: const LText(UiMessages.m298),
              ),
            )
          else
            CozySurface(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Column(
                children: [
                  for (final w in facts.vocabulary.take(4))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: LText(
                        w.ko,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      subtitle: Text(wordMeaning(context, w)),
                      trailing: KoreanAudioButton(
                        voice: voice,
                        text: w.ko,
                        label: 'Listen to ${w.ko}',
                        iconOnly: true,
                      ),
                      onTap: () =>
                          showCardPreview(context, w, voice, store: store),
                    ),
                ],
              ),
            ),
          ListenableBuilder(
            listenable: voice,
            builder: (c, _) =>
                voice.status.contains('unavailable') ||
                    voice.status.contains('failed') ||
                    voice.status.contains('could not')
                ? Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: LText(
                      voice.status,
                      style: Theme.of(c).textTheme.bodySmall,
                    ),
                  )
                : const SizedBox(),
          ),
          const CozySection(UiMessages.m300),
          CozySurface(
            child: LayoutBuilder(
              builder: (c, box) => Wrap(
                spacing: 12,
                runSpacing: 14,
                children: [
                  for (final metric in [
                    (
                      '${facts.todayQuestions}',
                      UiMessages.m301,
                      Icons.edit_note_rounded,
                    ),
                    (
                      '${facts.todayStages}',
                      UiMessages.m302,
                      Icons.flag_outlined,
                    ),
                    (
                      '${facts.review.length}',
                      UiMessages.m303,
                      Icons.refresh_rounded,
                    ),
                  ])
                    SizedBox(
                      width: MediaQuery.textScalerOf(c).scale(1) > 1.4
                          ? box.maxWidth
                          : ((box.maxWidth - 24) / 3).clamp(
                              0.0,
                              double.infinity,
                            ),
                      child: CozyMetric(
                        value: metric.$1,
                        label: metric.$2,
                        icon: metric.$3,
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: LText(
              facts.hasUndatedHistory ? UiMessages.m304 : UiMessages.m305,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          if (facts.todayQuestions == 0)
            const Padding(
              padding: EdgeInsets.only(top: 4),
              child: LText(
                UiMessages.m306,
                style: TextStyle(color: CozyColors.muted),
              ),
            ),
          const CozySection(UiMessages.m307),
          CozySurface(
            tint: facts.review.isEmpty ? CozyColors.mint : CozyColors.peach,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const CozyArt(kind: 'book', size: 48),
                    const SizedBox(width: 12),
                    Expanded(
                      child: LText(
                        facts.review.isEmpty
                            ? UiMessages.m308
                            : '${facts.review.length} ${facts.review.length == 1 ? 'word' : 'words'} to remember',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LText(facts.review.isEmpty ? UiMessages.m310 : UiMessages.m311),
                TextButton.icon(
                  key: const ValueKey('home-review'),
                  onPressed: onReview,
                  icon: const Icon(Icons.refresh_rounded),
                  label: LText(
                    facts.review.isEmpty ? UiMessages.m312 : UiMessages.m313,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
