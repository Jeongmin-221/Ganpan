import 'package:flutter/material.dart';

import '../data/travel_catalog.dart';
import '../l10n/localization.dart';
import '../l10n/content_localization.dart';
import '../reading/reading_position.dart';
import '../theme/cozy_tokens.dart';
import '../widgets/travel_content.dart';
import '../widgets/category_scene.dart';

class TravelToolsHome extends StatelessWidget {
  final VoidCallback onInterpreter, onSigns, onLearn, onContinue;
  final ValueChanged<TravelCategory> onCategory;
  final ReadingPositionStore reading;
  const TravelToolsHome({
    super.key,
    required this.onInterpreter,
    required this.onSigns,
    required this.onLearn,
    required this.onContinue,
    required this.onCategory,
    required this.reading,
  });
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: reading,
    builder: (context, _) {
      final position = reading.value;
      final category = position == null
          ? null
          : travelCatalog.category(position.categoryId);
      return SingleChildScrollView(
        key: const PageStorageKey('home-scroll'),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: BoxDecoration(
                color: category == null
                    ? CozyColors.sky
                    : categoryAppearance(category.id).$2,
                borderRadius: BorderRadius.circular(26),
              ),
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          category == null
                              ? uiKey(context, 'uLearnKorean')
                              : categoryName(context, category),
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      if (MediaQuery.textScalerOf(context).scale(1) <= 1.4)
                        SizedBox(
                          width: 92,
                          height: 92,
                          child: CategoryScene(
                            categoryId: category?.id ?? 'everyday',
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    key: const ValueKey('home-continue'),
                    onPressed: onContinue,
                    icon: Icon(
                      category == null
                          ? Icons.play_arrow_rounded
                          : Icons.arrow_forward_rounded,
                    ),
                    label: Text(
                      uiKey(
                        context,
                        category == null
                            ? 'uStartLearning'
                            : 'uContinueLearning',
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
            if (reading.saveFailed)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  uiKey(context, 'uPositionSaveFailed'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 24, bottom: 10),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      uiKey(context, 'uCategories'),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('home-learn'),
                    tooltip: ui(context, 'Explore learning categories'),
                    onPressed: onLearn,
                    icon: const Icon(Icons.arrow_forward_rounded),
                  ),
                ],
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final item in travelCategories)
                  ActionChip(
                    avatar: Icon(categoryAppearance(item.id).$1, size: 18),
                    label: Text(categoryName(context, item)),
                    onPressed: () => onCategory(item),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 26, bottom: 12),
              child: Text(
                uiKey(context, 'uTravelTools'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: _CompactTool(
                      key: const ValueKey('home-interpreter'),
                      icon: Icons.translate_rounded,
                      title: ui(context, 'Interpreter'),
                      onTap: onInterpreter,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _CompactTool(
                      key: const ValueKey('home-camera'),
                      icon: Icons.camera_alt_outlined,
                      title: ui(context, 'Camera'),
                      status: uiKey(context, 'uComingSoon'),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => CameraAvailabilityPage(
                            onSigns: onSigns,
                            onInterpreter: onInterpreter,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _CompactTool extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? status;
  final VoidCallback onTap;
  const _CompactTool({
    super.key,
    required this.icon,
    required this.title,
    this.status,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: CozyColors.paper,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: CozyColors.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: CozyColors.blue),
            const SizedBox(height: 8),
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            if (status != null)
              Text(status!, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    ),
  );
}

class CameraAvailabilityPage extends StatelessWidget {
  final VoidCallback onSigns, onInterpreter;
  const CameraAvailabilityPage({
    super.key,
    required this.onSigns,
    required this.onInterpreter,
  });
  @override
  Widget build(BuildContext context) => TravelPageFrame(
    title: 'Camera',
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(
            Icons.no_photography_outlined,
            size: 64,
            color: CozyColors.muted,
          ),
          const SizedBox(height: 20),
          const LText(
            'Photo capture and sign recognition are not available yet.',
          ),
          const SizedBox(height: 12),
          const LText(
            'Browse the included sign examples, or type the Korean text into the interpreter.',
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            key: const ValueKey('camera-browse-signs'),
            onPressed: () {
              Navigator.pop(context);
              onSigns();
            },
            icon: const Icon(Icons.photo_library_outlined),
            label: const LText('Browse signs'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              onInterpreter();
            },
            icon: const Icon(Icons.translate),
            label: const LText('Interpreter'),
          ),
        ],
      ),
    ),
  );
}
