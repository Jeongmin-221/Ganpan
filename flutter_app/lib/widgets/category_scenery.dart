import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/category_theme.dart';
import '../theme/scenery_palette.dart';

/// A fixed world behind Navigator, Scaffold, SafeArea and bottom navigation.
/// Only this decorative subtree changes when the active category changes.
class CategoryCanvas extends StatelessWidget {
  final Widget child;
  const CategoryCanvas({super.key, required this.child});

  // Keep the category key on the world, but let AnimatedSwitcher assign its
  // unique entry number to each fade. Its default keyed FadeTransition makes
  // two still-outgoing visits to the same world collide in the layout Stack.
  static Widget _fade(Widget child, Animation<double> animation) =>
      FadeTransition(opacity: animation, child: child);

  @override
  Widget build(BuildContext context) {
    final visual = CategoryThemeScope.visualOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: AnimatedSwitcher(
                  transitionBuilder: _fade,
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 320),
                  child: RepaintBoundary(
                    key: ValueKey('world-${visual.id}'),
                    child: WorldScenery(visual: visual),
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Aspect-preserving sky, distance, architecture and foreground are positioned
/// separately. A tall device adds street depth, never a cropped/enlarged shop.
class WorldScenery extends StatelessWidget {
  final CategoryVisual visual;
  const WorldScenery({super.key, required this.visual});
  static const layers = ['sky', 'distance', 'landmarks', 'foreground'];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final width = math.min(bounds.maxWidth, bounds.maxHeight);
      final left = (bounds.maxWidth - width) / 2;
      Widget layer(
        String name,
        double intrinsicHeight, {
        double? top,
        double? bottom,
      }) => Positioned(
        key: ValueKey('world-layer-$name'),
        left: left,
        width: width,
        top: top,
        bottom: bottom,
        height: width * intrinsicHeight / 720,
        child: SvgPicture.asset(
          visual.layerAsset(name),
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        ),
      );
      return Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _StreetPainter(
              visual.scenery,
              roadMarkings: visual.id == 'transport',
            ),
          ),
          layer('sky', 260, top: 0),
          layer('distance', 340, top: bounds.maxHeight * .16),
          layer('landmarks', 480, top: bounds.maxHeight * .23),
          layer('foreground', 440, bottom: 0),
        ],
      );
    },
  );
}

class _StreetPainter extends CustomPainter {
  final SceneryPalette palette;
  final bool roadMarkings;
  const _StreetPainter(this.palette, {required this.roadMarkings});
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = palette.sky);
    final ground = Path()
      ..moveTo(0, h * .36)
      ..quadraticBezierTo(w * .5, h * .32, w, h * .37)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(ground, Paint()..color = palette.ground);
    final garden = Color.lerp(palette.ground, const Color(0xffa8be93), .52)!;
    canvas.drawPath(
      Path()
        ..moveTo(0, h * .62)
        ..quadraticBezierTo(w * .16, h * .69, w * .13, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = garden,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w, h * .57)
        ..quadraticBezierTo(w * .82, h * .76, w * .9, h)
        ..lineTo(w, h)
        ..close(),
      Paint()..color = garden,
    );
    final street = Path()
      ..moveTo(w * .46, h * .43)
      ..lineTo(w * .57, h * .43)
      ..quadraticBezierTo(w * .59, h * .68, w * .88, h)
      ..lineTo(w * .14, h)
      ..quadraticBezierTo(w * .43, h * .65, w * .46, h * .43)
      ..close();
    canvas.drawPath(street, Paint()..color = palette.road);
    final edge = Paint()
      ..color = Color.lerp(palette.road, const Color(0xffa39679), .24)!
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawPath(street, edge);
    for (var i = 0; i < 5; i++) {
      final depth = (i + 1) / 5;
      final y = h * (.48 + .48 * depth);
      if (roadMarkings) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * .505, y, 2 + depth * 3, 6 + depth * 17),
            const Radius.circular(2),
          ),
          Paint()..color = const Color(0xfff4e8bf),
        );
      } else {
        final x = w * (i.isEven ? .43 : .56);
        final rw = w * (.025 + .055 * depth);
        canvas.drawPath(
          Path()
            ..moveTo(x, y)
            ..lineTo(x + rw, y)
            ..lineTo(x + rw + 6, y + 3 + depth * 5)
            ..lineTo(x - 3, y + 3 + depth * 5)
            ..close(),
          Paint()
            ..color = Color.lerp(palette.road, const Color(0xfffff1d6), .3)!,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_StreetPainter old) =>
      old.palette != palette || old.roadMarkings != roadMarkings;
}
