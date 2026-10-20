import 'package:flutter/material.dart';

import '../content.dart';

class SignPhoto extends StatelessWidget {
  final Word card;
  final double height;
  final bool label;
  const SignPhoto({
    super.key,
    required this.card,
    this.height = 220,
    this.label = true,
  });
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Color(0xffe4ebf2)),
        Image.asset(
          card.image!,
          fit: BoxFit.contain,
          cacheWidth: 768,
          semanticLabel: 'AI sign example. Korean text: ${card.ko}',
          errorBuilder: (_, error, stack) => ColoredBox(
            color: const Color(0xffeaf3fb),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.broken_image_outlined),
                  const Text('Photo unavailable'),
                  Text(card.ko, style: const TextStyle(fontSize: 30)),
                ],
              ),
            ),
          ),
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
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 7, vertical: 4),
                child: Text(
                  'AI SIGN EXAMPLE',
                  style: TextStyle(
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
