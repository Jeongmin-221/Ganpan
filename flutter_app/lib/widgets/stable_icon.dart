import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/cozy_tokens.dart';
import '../reference/reference_assets.dart';

const stableIconPaths = <String, String>{
  'delete': 'M3 6h18M9 6V3h6v3M5 6l1 15h12l1-15M10 10v7M14 10v7',
  'imageOff': 'M3 3l18 18M4 8v12h16v-3M8 4h12v9M4 16l5-5 4 4',
  'collection': 'M6 3h13v15H6zM3 7v14h13M10 9l2 2 4-4',
  'warning': 'M12 3 2 21h20L12 3zM12 9v5M12 17v1',
  'download': 'M12 3v12M7 10l5 5 5-5M5 21h14',
  'storage': 'M4 5h16v6H4zM4 13h16v6H4zM8 8h.01M8 16h.01',
};

class Ri extends StatelessWidget {
  final String name;
  final double size, stroke;
  final Color color;
  const Ri(
    this.name, {
    super.key,
    this.size = 24,
    this.color = CozyColors.ink,
    this.stroke = 1.8,
  });
  @override
  Widget build(BuildContext context) {
    final path =
        stableIconPaths[name] ??
        referencePaths[name] ??
        referencePaths['word']!;
    final hex = '#${color.toARGB32().toRadixString(16).substring(2)}';
    return ExcludeSemantics(
      child: SvgPicture.string(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" '
        'fill="${name == 'play' ? hex : 'none'}" stroke="$hex" '
        'stroke-width="${name == 'play' ? 0 : stroke}" stroke-linecap="round" '
        'stroke-linejoin="round"><path d="$path"/></svg>',
        width: size,
        height: size,
      ),
    );
  }
}
