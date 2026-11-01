import 'package:flutter/material.dart';

import '../theme/category_theme.dart';
import '../theme/cozy_tokens.dart';
import 'learning_scenery.dart';

/// All variants crop the same source SVG; no per-tab art copies or redraws.
enum SceneryUse {
  words(76, Alignment(0, .55), .95),
  signs(60, Alignment(0, -.2), .9),
  settings(84, Alignment(.4, .35), .8),
  home(132, Alignment(0, .45), 1),
  detail(48, Alignment(.3, -.1), .8);

  final double height, opacity;
  final Alignment crop;
  const SceneryUse(this.height, this.crop, this.opacity);
}

class SceneryBand extends StatelessWidget {
  final SceneryUse use;
  final String? caption;
  bool get showLabel => caption != null;
  const SceneryBand({super.key, required this.use, this.caption});

  @override
  Widget build(BuildContext context) {
    final visual = CategoryThemeScope.visualOf(context);
    return SizedBox(
      height:
          use.height +
          (showLabel
              ? (MediaQuery.textScalerOf(context).scale(14) - 14) * 2
              : 0),
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 200),
        child: Stack(
          key: ValueKey('scenery-${use.name}-${visual.id}'),
          fit: StackFit.expand,
          children: [
            Opacity(
              opacity: use.opacity,
              child: LearningScenery(
                categoryId: visual.id,
                alignment: use.crop,
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    visual.canvas.withValues(alpha: showLabel ? .8 : .2),
                    visual.canvas.withValues(alpha: 0),
                  ],
                  stops: const [0, .65],
                ),
              ),
            ),
            if (showLabel)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height:
                    44 + (MediaQuery.textScalerOf(context).scale(14) - 14) * 2,
                child: ColoredBox(color: visual.canvas.withValues(alpha: .96)),
              ),
            if (showLabel)
              Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: Text(
                      caption!,
                      style: TextStyle(
                        color: visual.accent,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The child retains its element, scroll controller and local search/filter state.
/// Only the backdrop and band listen to visual theme changes.
class CategorySceneryPage extends StatelessWidget {
  final SceneryUse use;
  final Widget child;
  const CategorySceneryPage({
    super.key,
    required this.use,
    required this.child,
  });
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: CategoryThemeScope.visualOf(context).canvas,
    child: Column(
      children: [
        SceneryBand(use: use),
        Expanded(child: child),
      ],
    ),
  );
}

/// Keeps the main teal identity while reflecting the scenery in open margins.
class CategoryCanvas extends StatelessWidget {
  final Widget child;
  const CategoryCanvas({super.key, required this.child});
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: CategoryThemeScope.watch(context)?.visual.canvas ?? CozyColors.cream,
    child: child,
  );
}
