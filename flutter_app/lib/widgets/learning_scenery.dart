import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Full travel environments, reserved for the learning carousel.
/// The adjacent localized category title supplies the accessible name.
class LearningScenery extends StatelessWidget {
  final String categoryId;
  const LearningScenery({super.key, required this.categoryId});

  static String assetFor(String categoryId) =>
      'assets/learning_scenes/$categoryId.svg';

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: SvgPicture.asset(
        assetFor(categoryId),
        fit: BoxFit.cover,
        alignment: Alignment.center,
        excludeFromSemantics: true,
      ),
    ),
  );
}
