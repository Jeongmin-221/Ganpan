import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../content.dart';
import '../data/signs.dart';
import 'stable_icon.dart';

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
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          const Ri('imageOff'),
          if (!compact) ...[
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LText(
                    card.ko,
                    raw: true,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const LText(UiMessages.m563, style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ],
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
      height: card.image == null || card.image!.isEmpty
          ? 80 * MediaQuery.textScalerOf(context).scale(1)
          : height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Color(0xffe4ebf2)),
          if (card.image == null || card.image!.isEmpty)
            fallback()
          else if (vector)
            SvgPicture.asset(
              key: ValueKey(card.image),
              card.image!,
              fit: fit,
              semanticsLabel: ui(
                context,
                'Practice sign. Korean text: ${card.ko}',
              ),
              errorBuilder: (_, error, stack) => fallback(),
              placeholderBuilder: (_) =>
                  const Center(child: Ri('sign', color: Color(0xff596963))),
            )
          else
            Image.asset(
              key: ValueKey('${card.id}:${card.image}'),
              card.image!,
              fit: fit,
              alignment: alignment,
              semanticLabel: region == null ? description : null,
              excludeFromSemantics: region != null,
              // Image's errorBuilder still replaces the entire frame, so an
              // unavailable image keeps the existing readable fallback, uncropped.
              frameBuilder: (_, image, frame, sync) => frame == null && !sync
                  ? const Center(child: Ri('sign', color: Color(0xff596963)))
                  : region == null
                  ? image
                  : Semantics(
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
          if (label && card.image != null)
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
