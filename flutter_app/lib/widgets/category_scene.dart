import 'package:flutter/material.dart';

import '../path/village_art.dart';

/// Reuses the app's local village illustrations; no remote images or mascot.
class CategoryScene extends StatelessWidget {
  final String categoryId;
  const CategoryScene({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: LayoutBuilder(
        builder: (context, bounds) {
          final size = bounds.biggest.shortestSide;
          final field = switch (categoryId) {
            'cafe' => 'food',
            'stay' => 'travel',
            'everyday' => 'daily',
            _ => categoryId,
          };
          return Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: size * .88,
                height: size * .88,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .55),
                  shape: BoxShape.circle,
                ),
              ),
              VillageScene(fieldId: field, size: size),
            ],
          );
        },
      ),
    ),
  );
}
