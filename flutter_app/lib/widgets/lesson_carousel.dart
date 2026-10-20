import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/decks.dart';
import 'sign_photo.dart';

/// A manual, finite carousel. Decks and representative photos come from the
/// existing catalog; shared representative images are shown only once.
class LessonCarousel extends StatefulWidget {
  final List<SignDeck> decks;
  final ValueChanged<SignDeck> onStart;
  const LessonCarousel({
    super.key,
    this.decks = signDecks,
    required this.onStart,
  });
  @override
  State<LessonCarousel> createState() => _LessonCarouselState();
}

class _LessonCarouselState extends State<LessonCarousel> {
  final controller = PageController(keepPage: false);
  int page = 0;
  static const titleStyle = TextStyle(
    color: Colors.white,
    fontSize: 23,
    height: 1.2,
    fontWeight: FontWeight.w700,
  );
  static const descriptionStyle = TextStyle(
    color: Color(0xffc4d6e5),
    fontSize: 14,
    height: 1.5,
  );
  static const metaStyle = TextStyle(
    color: Color(0xffc4d6e5),
    fontSize: 12,
    height: 1.4,
  );
  static const eyebrowStyle = TextStyle(
    color: Color(0xffc4d6e5),
    fontSize: 10,
    height: 1.4,
    letterSpacing: 1.5,
  );
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  double textHeight(
    BuildContext context,
    String text,
    TextStyle style,
    double width,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: width);
    final height = painter.height;
    painter.dispose();
    return height;
  }

  @override
  Widget build(BuildContext context) {
    final images = <String>{};
    final decks = widget.decks
        .where(
          (d) =>
              d.cards.isNotEmpty &&
              d.cards.first.image != null &&
              images.add(d.cards.first.image!),
        )
        .toList();
    if (decks.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        // Unlike the rest of Home (20px inset), the feature card uses an 8px inset.
        final cardWidth = constraints.maxWidth - 16;
        final contentWidth = cardWidth - 36;
        final photoHeight = (cardWidth * .62).clamp(190.0, 270.0);
        final buttonHeight = math.max(
          52.0,
          textHeight(
                context,
                'Start learning',
                const TextStyle(
                  fontSize: 15,
                  height: 1.3,
                  fontWeight: FontWeight.w600,
                ),
                contentWidth - 36,
              ) +
              28,
        );
        double infoHeight(SignDeck deck) =>
            36 +
            textHeight(context, 'TODAY’S LESSON', eyebrowStyle, contentWidth) +
            8 +
            textHeight(context, deck.name, titleStyle, contentWidth) +
            8 +
            textHeight(
              context,
              deck.description,
              descriptionStyle,
              contentWidth,
            ) +
            10 +
            textHeight(
              context,
              '${deck.cards.length} signs · about ${(deck.cards.length / 3).ceil()} min',
              metaStyle,
              contentWidth,
            ) +
            16 +
            buttonHeight;
        final height = photoHeight + decks.map(infoHeight).reduce(math.max) + 2;
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: height,
              child: PageView.builder(
                key: const ValueKey('today-lesson-pages'),
                controller: controller,
                itemCount: decks.length,
                onPageChanged: (value) => setState(() => page = value),
                itemBuilder: (context, index) {
                  final deck = decks[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: ClipRRect(
                      key: ValueKey('featured-deck-${deck.id}'),
                      borderRadius: BorderRadius.circular(22),
                      child: ColoredBox(
                        color: const Color(0xff17324d),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SignPhoto(
                              card: deck.cards.first,
                              height: photoHeight,
                              fit: BoxFit.cover,
                              alignment: Alignment.topCenter,
                            ),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'TODAY’S LESSON',
                                      style: eyebrowStyle,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(deck.name, style: titleStyle),
                                    const SizedBox(height: 8),
                                    Text(
                                      deck.description,
                                      style: descriptionStyle,
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      '${deck.cards.length} signs · about ${(deck.cards.length / 3).ceil()} min',
                                      style: metaStyle,
                                    ),
                                    const Spacer(),
                                    const SizedBox(height: 16),
                                    SizedBox(
                                      width: double.infinity,
                                      height: buttonHeight,
                                      child: FilledButton(
                                        key: ValueKey(
                                          'start-featured-${deck.id}',
                                        ),
                                        style: FilledButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          foregroundColor: const Color(
                                            0xff17324d,
                                          ),
                                          minimumSize: Size(
                                            double.infinity,
                                            buttonHeight,
                                          ),
                                        ),
                                        onPressed: () => widget.onStart(deck),
                                        child: const Text('Start learning'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if (decks.length > 1)
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 4),
                child: Semantics(
                  container: true,
                  liveRegion: true,
                  label: 'Lesson ${page + 1} of ${decks.length}',
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      decks.length,
                      (index) => Semantics(
                        label: decks[index].name,
                        selected: page == index,
                        child: Container(
                          key: ValueKey('lesson-indicator-$index'),
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: page == index
                                ? const Color(0xff17324d)
                                : const Color(0xffc7d2df),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
