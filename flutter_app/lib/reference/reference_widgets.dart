import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../data/travel_catalog.dart';
import '../l10n/localization.dart';
import '../theme/cozy_tokens.dart';
import '../theme/category_theme.dart';
import '../widgets/category_scenery.dart';
import '../widgets/emergency_access.dart';
import 'reference_assets.dart';
import 'reference_strings.dart';

abstract final class R {
  static const ink = CozyColors.ink,
      muted = CozyColors.muted,
      ground = CozyColors.cream,
      line = CozyColors.line,
      blue = CozyColors.primary,
      soft = CozyColors.sky,
      teal = CozyColors.primary,
      tealSoft = CozyColors.mint,
      red = CozyColors.danger,
      redSoft = CozyColors.dangerSoft,
      outline = Color(0xffc6d3c8);
  static const steps = ['Words', 'Signs', 'Sentences', 'Dialogue'];
  static const stepIcons = ['word', 'sign', 'sentence', 'dialogue'];
  static const korean = ['음식점', '카페', '교통', '쇼핑', '숙박', '길찾기', '관광', '일상 표현'];
  static const tints = CategoryVisuals.tints;
  static const accents = CategoryVisuals.accents;
  static int index(TravelCategory c) =>
      travelCategories.indexWhere((v) => v.id == c.id);
  static String icon(TravelCategory c) => c.id == 'cafe' ? 'Café' : c.name;
}

String rLabel(BuildContext context, String text) {
  final key = referenceMessageKeys[text];
  if (key != null) return uiKey(context, key);
  if (Localizations.localeOf(context).languageCode == 'en') return text;
  final id = localeId(Localizations.localeOf(context));
  final column = ['ko-KR', 'zh-CN', 'ja-JP', 'zh-TW', 'zh-HK'].indexOf(id);
  final translated = referenceTranslations[text];
  if (column >= 0 && translated != null) return translated[column];
  return ui(context, switch (text) {
    'Words' => 'Vocabulary',
    'Translate' || 'Translator' => 'Interpreter',
    'Scan' => 'Camera',
    'Café' => 'Cafe',
    _ => text,
  });
}

// Learning stages and the vocabulary tab share English words but not UI roles.
String rStepLabel(BuildContext context, int step) => uiKey(
  context,
  const [
    'rLessonStepWords',
    'rLessonStepSigns',
    'rLessonStepSentences',
    'rLessonStepDialogue',
  ][step],
);

class Rt extends StatelessWidget {
  final String text;
  final double size;
  final FontWeight weight;
  final Color color;
  final bool raw;
  final int? maxLines;
  final bool? softWrap;
  final TextOverflow? overflow;
  final TextAlign? align;
  final double? height, spacing;
  const Rt(
    this.text, {
    super.key,
    this.size = 15,
    this.weight = FontWeight.w700,
    this.color = R.ink,
    this.raw = false,
    this.maxLines,
    this.softWrap,
    this.overflow,
    this.align,
    this.height,
    this.spacing,
  });
  @override
  Widget build(BuildContext context) => Text(
    raw ? text : rLabel(context, text),
    textAlign: align,
    maxLines: maxLines,
    softWrap: softWrap,
    overflow: overflow,
    style: TextStyle(
      fontFamily: 'Plus Jakarta Sans',
      fontFamilyFallback: const ['Noto Sans KR'],
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height ?? 1.4,
      letterSpacing: spacing,
    ),
  );
}

class Ri extends StatelessWidget {
  final String name;
  final double size, stroke;
  final Color color;
  const Ri(
    this.name, {
    super.key,
    this.size = 24,
    this.color = R.ink,
    this.stroke = 1.8,
  });
  @override
  Widget build(BuildContext context) {
    final path = referencePaths[name] ?? referencePaths['word']!;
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

class RSurface extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color, border;
  final double radius;
  const RSurface({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.color = Colors.white,
    this.border = R.line,
    this.radius = 18,
  });
  @override
  Widget build(BuildContext context) => Material(
    clipBehavior: Clip.antiAlias,
    color: color,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: border),
    ),
    child: Padding(padding: padding, child: child),
  );
}

class RButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final Color color, foreground;
  final Color? border;
  final double height, radius;
  final EdgeInsetsGeometry padding;
  final String? label;
  final bool rawLabel;
  final bool? selected;
  const RButton({
    super.key,
    required this.child,
    required this.onTap,
    this.color = R.blue,
    this.foreground = Colors.white,
    this.border,
    this.height = 52,
    this.radius = 14,
    this.padding = const EdgeInsets.symmetric(horizontal: 14),
    this.label,
    this.rawLabel = false,
    this.selected,
  });
  @override
  Widget build(BuildContext context) => Semantics(
    container: selected != null,
    button: true,
    enabled: label == null ? null : onTap != null,
    selected: selected,
    excludeSemantics: label != null,
    onTap: label == null ? null : onTap,
    label: label == null
        ? null
        : rawLabel
        ? label
        : rLabel(context, label!),
    child: Material(
      color: color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: border == null ? BorderSide.none : BorderSide(color: border!),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: 48,
            minHeight: height < 48 ? 48 : height,
          ),
          child: Padding(
            padding: padding,
            child: Center(
              heightFactor: 1,
              child: IconTheme(
                data: IconThemeData(color: foreground),
                child: DefaultTextStyle.merge(
                  style: TextStyle(color: foreground),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Widget rIconButton(
  String icon,
  VoidCallback? onTap, {
  Key? key,
  String? label,
  double size = 48,
  double iconSize = 24,
  Color color = Colors.white,
  Color foreground = R.ink,
  Color? border,
  double radius = 999,
}) => SizedBox(
  width: size < 48 ? 48 : size,
  child: RButton(
    key: key,
    label: label,
    onTap: onTap,
    color: color,
    foreground: foreground,
    border: border,
    height: size,
    radius: radius,
    padding: EdgeInsets.zero,
    child: Ri(icon, size: iconSize, color: foreground),
  ),
);

class RHeader extends StatelessWidget {
  final String title;
  final bool back, sos;
  final Widget? leading, trailing;
  final Color color, foreground;
  const RHeader(
    this.title, {
    super.key,
    this.back = false,
    this.sos = true,
    this.leading,
    this.trailing,
    this.color = R.ground,
    this.foreground = R.ink,
  });
  @override
  Widget build(BuildContext context) {
    final headerColor = color == R.ground
        ? CategoryThemeScope.visualOf(context).canvas
        : color;
    return ColoredBox(
      color: headerColor,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: LayoutBuilder(
          builder: (context, bounds) {
            final stacked =
                bounds.maxWidth < 328 ||
                MediaQuery.textScalerOf(context).scale(1) > 1.35;
            final heading = Semantics(
              header: true,
              namesRoute: back,
              child: Rt(
                title,
                size: back ? 18 : 24,
                weight: FontWeight.w800,
                color: foreground,
              ),
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(
                    children: [
                      if (back) ...[
                        rIconButton(
                          'left',
                          () => Navigator.maybePop(context),
                          label: 'Back',
                          color: headerColor,
                          foreground: foreground,
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (leading != null) ...[
                        leading!,
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: stacked ? const SizedBox.shrink() : heading,
                      ),
                      ?trailing,
                      if (sos) ...[
                        const SizedBox(width: 8),
                        EmergencyHelpButton(
                          key: const ValueKey('reference-sos'),
                          label: rLabel(context, 'SOS — emergency help'),
                        ),
                      ],
                    ],
                  ),
                ),
                if (stacked)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, bottom: 4),
                    child: heading,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class RViewport extends StatelessWidget {
  final Widget child;
  const RViewport({super.key, required this.child});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) => Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: bounds.maxWidth >= 600 ? 560 : double.infinity,
        ),
        child: child,
      ),
    ),
  );
}

class RPage extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? footer, leading;

  /// Opt in for composers that must stay inside Scaffold's keyboard resize.
  final bool footerInBody;
  const RPage({
    super.key,
    required this.title,
    required this.child,
    this.footer,
    this.leading,
    this.footerInBody = false,
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: CategoryThemeScope.visualOf(context).canvas,
    body: SafeArea(
      bottom: footer == null || footerInBody,
      child: RViewport(
        child: Column(
          children: [
            RHeader(title, back: true, leading: leading),
            Expanded(
              child: CategorySceneryPage(use: SceneryUse.detail, child: child),
            ),
            if (footerInBody && footer != null) footer!,
          ],
        ),
      ),
    ),
    bottomNavigationBar: footer == null || footerInBody
        ? null
        : SafeArea(top: false, child: RViewport(child: footer!)),
  );
}

Widget rFooter(Widget child) => Container(
  decoration: const BoxDecoration(
    color: Colors.white,
    border: Border(top: BorderSide(color: R.line)),
  ),
  padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
  child: child,
);

Widget rCategoryIcon(
  TravelCategory category, {
  double size = 40,
  double iconSize = 24,
  double radius = 12,
}) {
  final i = R.index(category);
  return Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: R.tints[i],
      borderRadius: BorderRadius.circular(radius),
    ),
    alignment: Alignment.center,
    child: Ri(R.icon(category), size: iconSize, color: R.accents[i]),
  );
}
