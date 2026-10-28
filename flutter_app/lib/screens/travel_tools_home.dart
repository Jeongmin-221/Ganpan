import 'package:flutter/material.dart';

import '../data/travel_catalog.dart';
import '../l10n/localization.dart';
import '../l10n/content_localization.dart';
import '../theme/cozy_tokens.dart';
import '../widgets/cozy_widgets.dart';
import '../widgets/travel_content.dart';
import 'emergency_page.dart';

class TravelToolsHome extends StatelessWidget {
  final VoidCallback onInterpreter, onEmergency, onSigns, onLearn;
  final ValueChanged<TravelCategory> onCategory;
  const TravelToolsHome({
    super.key,
    required this.onInterpreter,
    required this.onEmergency,
    required this.onSigns,
    required this.onLearn,
    required this.onCategory,
  });
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    key: const PageStorageKey('home-scroll'),
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CozyHeader(
          eyebrow: 'KOREAN, AROUND YOU',
          title: 'Ready to explore Korea?',
          subtitle: 'Travel tools and useful Korean, close at hand.',
          art: 'book',
        ),
        _ToolTile(
          key: const ValueKey('home-interpreter'),
          icon: Icons.translate_rounded,
          color: CozyColors.sky,
          title: 'Interpreter',
          subtitle: 'Korean ↔ English · voice and text',
          onTap: onInterpreter,
          prominent: true,
        ),
        const SizedBox(height: 12),
        _ToolTile(
          key: const ValueKey('home-camera'),
          icon: Icons.camera_alt_outlined,
          color: CozyColors.mint,
          title: 'Camera · coming soon',
          subtitle: 'Photo capture and sign recognition are not available yet.',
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
        const SizedBox(height: 12),
        Material(
          color: const Color(0xffffe9e5),
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            key: const ValueKey('home-emergency'),
            borderRadius: BorderRadius.circular(18),
            onTap: onEmergency,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.sos_rounded,
                    color: Color(0xffa23830),
                    size: 30,
                  ),
                  const SizedBox(height: 8),
                  LText(
                    'Emergency help',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  for (final contact in emergencyContacts)
                    LText('${contact.number} · ${ui(context, contact.label)}'),
                  const SizedBox(height: 8),
                  const LText(
                    'View contacts and phrases. Confirm before opening the dialer.',
                  ),
                ],
              ),
            ),
          ),
        ),
        const CozySection('A little Korean for your trip'),
        OutlinedButton.icon(
          key: const ValueKey('home-learn'),
          onPressed: onLearn,
          icon: const Icon(Icons.menu_book_outlined),
          label: const LText('Explore learning categories'),
        ),
        const SizedBox(height: 12),
        // A few lightweight shortcuts; the full taxonomy lives in the three tabs.
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final category in travelCategories.take(3))
              ActionChip(
                avatar: Icon(categoryAppearance(category.id).$1, size: 18),
                label: Text(categoryName(context, category)),
                onPressed: () => onCategory(category),
              ),
          ],
        ),
      ],
    ),
  );
}

class _ToolTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title, subtitle;
  final VoidCallback onTap;
  final bool prominent;
  const _ToolTile({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.prominent = false,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: color,
    borderRadius: BorderRadius.circular(18),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Icon(icon, size: prominent ? 36 : 28, color: CozyColors.blue),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  LText(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 5),
                  LText(subtitle),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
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
