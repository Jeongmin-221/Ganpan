import 'package:flutter/material.dart';

import '../theme/cozy_tokens.dart';
import 'travel_content.dart';

/// Optional future illustrations are keyed by the existing category IDs.
/// No asset is required; the simple vector scene always provides a fallback.
const categoryIllustrations = <String, String>{};

class CategoryScene extends StatelessWidget {
  final String categoryId;
  const CategoryScene({super.key, required this.categoryId});
  @override
  Widget build(BuildContext context) {
    final (icon, tint) = categoryAppearance(categoryId);
    final fallback = LayoutBuilder(
      builder: (context, bounds) {
        final size = bounds.biggest.shortestSide;
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size * .9,
              height: size * .9,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .55),
                shape: BoxShape.circle,
              ),
            ),
            Positioned(
              left: size * .08,
              top: size * .15,
              child: Icon(
                Icons.auto_awesome_rounded,
                color: CozyColors.ink.withValues(alpha: .25),
                size: 22,
              ),
            ),
            Positioned(
              right: size * .08,
              bottom: size * .2,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: CozyColors.ink.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
            Transform.rotate(
              angle: -.05,
              child: Container(
                width: size * .66,
                height: size * .62,
                decoration: BoxDecoration(
                  color: CozyColors.paper,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: CozyColors.ink.withValues(alpha: .12),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: CozyColors.ink.withValues(alpha: .12),
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: size * .3, color: CozyColors.ink),
                    const SizedBox(height: 10),
                    Container(
                      width: size * .25,
                      height: 8,
                      decoration: BoxDecoration(
                        color: tint,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
    final asset = categoryIllustrations[categoryId];
    return ExcludeSemantics(
      child: IgnorePointer(
        child: asset == null
            ? fallback
            : Image.asset(
                asset,
                fit: BoxFit.contain,
                errorBuilder: (_, error, stack) => fallback,
              ),
      ),
    );
  }
}
