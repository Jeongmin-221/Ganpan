import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/category_theme.dart';

/// The single SVG source used in full and cropped views throughout the app.
/// The adjacent localized category title supplies the accessible name.
class LearningScenery extends StatelessWidget {
  final String categoryId;
  final Alignment alignment;
  const LearningScenery({
    super.key,
    required this.categoryId,
    this.alignment = Alignment.center,
  });

  static String assetFor(String categoryId) =>
      CategoryVisuals.forId(categoryId).asset;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: SvgPicture.asset(
        assetFor(categoryId),
        fit: BoxFit.cover,
        alignment: alignment,
        excludeFromSemantics: true,
      ),
    ),
  );
}
