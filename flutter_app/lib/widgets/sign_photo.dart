import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../content.dart';
import '../data/signs.dart';

class SignPhoto extends StatelessWidget {
  final Word card;
  final double height;
  final bool label;
  final bool compact;
  final bool focusRegion;
  final BoxFit fit;
  final Alignment alignment;
  const SignPhoto({
    super.key,
    required this.card,
    this.height = 220,
    this.label = true,
    this.compact = false,
    this.focusRegion = true,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
  });
  Widget fallback() => ColoredBox(
    color: const Color(0xffeaf3fb),
    child: Center(
      child: compact
          ? const Icon(Icons.image_not_supported_outlined)
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.broken_image_outlined),
                const LText(UiMessages.m563),
                LText(card.ko, style: const TextStyle(fontSize: 30)),
              ],
            ),
    ),
  );
  @override
  Widget build(BuildContext context) {
    final candidate = signPhotoRegions[card.id];
    final region = focusRegion && candidate?.asset == card.image
        ? candidate
        : null;
    final description = ui(context, 'AI sign example. Korean text: ${card.ko}');
    final vector = card.image?.endsWith('.svg') == true;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Color(0xffe4ebf2)),
          if (card.image == null || card.image!.isEmpty)
            fallback()
          else if (vector)
            SvgPicture.asset(
              card.image!,
              fit: fit,
              semanticsLabel: ui(
                context,
                'Practice sign. Korean text: ${card.ko}',
              ),
              errorBuilder: (_, error, stack) => fallback(),
            )
          else
            Image.asset(
              card.image!,
              fit: fit,
              alignment: alignment,
              cacheWidth: 768,
              semanticLabel: region == null ? description : null,
              excludeFromSemantics: region != null,
              // Image's errorBuilder still replaces the entire frame, so an
              // unavailable image keeps the existing readable fallback, uncropped.
              frameBuilder: region == null
                  ? null
                  : (_, image, frame, sync) => Semantics(
                      image: true,
                      label: description,
                      child: ClipRect(
                        child: FittedBox(
                          fit: fit,
                          alignment: alignment,
                          child: SizedBox(
                            width: region.width,
                            height: region.height,
                            child: Stack(
                              clipBehavior: Clip.hardEdge,
                              children: [
                                Positioned(
                                  left: -region.left,
                                  top: -region.top,
                                  width: region.sourceWidth,
                                  height: region.sourceHeight,
                                  child: image,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
              errorBuilder: (_, error, stack) => fallback(),
            ),
          if (label)
            Positioned(
              right: 10,
              bottom: 10,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xbb17324d),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                  child: LText(
                    vector ? UiMessages.sOriginalArt : UiMessages.m564,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      letterSpacing: .8,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
