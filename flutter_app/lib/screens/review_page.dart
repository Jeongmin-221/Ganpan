import 'package:flutter/material.dart';

import '../l10n/localization.dart';
import '../l10n/ui_messages.dart';
import '../learning_store.dart';
import '../voice_service.dart';
import '../path/path_store.dart';
import '../path/curriculum.dart';
import '../path/stage_lesson.dart';
import 'learning_panels.dart';
import 'native_components.dart';

class ReviewPage extends StatelessWidget {
  final LearningStore store;
  final PathStore path;
  final VoiceService voice;
  const ReviewPage({
    super.key,
    required this.store,
    required this.path,
    required this.voice,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: GanpanAppBar(context: context, title: const LText(UiMessages.m351)),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListenableBuilder(
            listenable: Listenable.merge([store, path]),
            builder: (context, _) {
              final latest = <String, StageAttempt>{};
              for (final a in path.attempts.values) {
                if (a.finished) latest[a.stageId] = a;
              }
              return SingleChildScrollView(
                key: const PageStorageKey('review-scroll'),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ReviewPanel(store: store, voice: voice),
                    if (latest.values.any((a) => a.missed.isNotEmpty)) ...[
                      const SectionTitle(UiMessages.m456),
                      for (final a in latest.values.where(
                        (a) => a.missed.isNotEmpty,
                      ))
                        NativeAction(
                          icon: Icons.replay_rounded,
                          title: a.stage.name,
                          subtitle:
                              '${a.missed.length} items to revisit · ${learningFields.firstWhere((f) => f.id == a.stage.fieldId).name}',
                          onTap: () async {
                            final retry = await path.start(
                              a.stage,
                              retry: true,
                            );
                            if (context.mounted && retry != null) {
                              voice.stop();
                              Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => StageLesson(
                                    store: path,
                                    attempt: retry,
                                    voice: voice,
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}
