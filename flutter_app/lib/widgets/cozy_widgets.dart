import '../l10n/ui_messages.dart';
import '../l10n/localization.dart';

import 'package:flutter/material.dart';

import '../theme/cozy_tokens.dart';
import '../path/curriculum.dart';
import '../path/village_art.dart' show paintVillageStar;

class CozySurface extends StatelessWidget {
  final Widget child;
  final Color tint;
  final EdgeInsetsGeometry padding;
  const CozySurface({
    super.key,
    required this.child,
    this.tint = CozyColors.paper,
    this.padding = const EdgeInsets.all(16),
  });
  @override
  Widget build(BuildContext context) => Material(
    color: tint,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(CozyColors.radius),
      side: const BorderSide(color: CozyColors.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: Padding(padding: padding, child: child),
  );
}

class CozyHeader extends StatelessWidget {
  final String title, subtitle;
  final String? eyebrow;
  final String art;
  const CozyHeader({
    super.key,
    required this.title,
    required this.subtitle,
    required this.art,
    this.eyebrow,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4, bottom: 18),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (eyebrow != null) ...[
                LText(
                  eyebrow!,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: CozyColors.muted,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 5),
              ],
              LText(title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 5),
              LText(subtitle, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: 10),
        CozyArt(
          kind: art,
          size: MediaQuery.textScalerOf(context).scale(1) > 1.4 ? 48 : 70,
        ),
      ],
    ),
  );
}

class CozySection extends StatelessWidget {
  final String title;
  final Widget? action;
  const CozySection(this.title, {super.key, this.action});
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 22, bottom: 12),
    child: Row(
      children: [
        Expanded(
          child: LText(
            title,
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        ?action,
      ],
    ),
  );
}

class CozyStatus extends StatelessWidget {
  final String label;
  final bool learned;
  final IconData? icon;
  const CozyStatus(this.label, {super.key, this.learned = true, this.icon});
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: learned ? CozyColors.mint : const Color(0xffeee9dc),
      borderRadius: BorderRadius.circular(9),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      child: Text.rich(
        TextSpan(
          children: [
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsets.only(right: 4),
                child: Icon(
                  icon ??
                      (learned
                          ? Icons.check_circle_outline_rounded
                          : Icons.lock_outline_rounded),
                  size: 13,
                  color: learned ? const Color(0xff397765) : CozyColors.muted,
                ),
              ),
            ),
            TextSpan(text: ui(context, label)),
          ],
        ),
        style: TextStyle(
          fontSize: 11,
          height: 1.25,
          fontWeight: FontWeight.w600,
          color: learned ? const Color(0xff397765) : CozyColors.muted,
        ),
      ),
    ),
  );
}

class CozyEmpty extends StatelessWidget {
  final String title, message, art;
  final Widget? action;
  const CozyEmpty({
    super.key,
    required this.title,
    required this.message,
    this.art = 'book',
    this.action,
  });
  @override
  Widget build(BuildContext context) => CozySurface(
    tint: CozyColors.mint,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CozyArt(kind: art, size: 54),
            const SizedBox(width: 12),
            Expanded(
              child: LText(
                title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LText(message),
        if (action != null) ...[const SizedBox(height: 8), action!],
      ],
    ),
  );
}

class CozyFields extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;
  const CozyFields({
    super.key,
    required this.selected,
    required this.onChanged,
  });
  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    key: const PageStorageKey('field-chips'),
    child: Row(
      children: [
        for (final f in [
          ('all', UiMessages.m559),
          ...learningFields.map((f) => (f.id, f.name)),
        ])
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: LText(f.$2),
              selected: selected == f.$1,
              onSelected: (_) => onChanged(f.$1),
            ),
          ),
      ],
    ),
  );
}

class CozyMetric extends StatelessWidget {
  final String value, label;
  final IconData icon;
  const CozyMetric({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
  });
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(icon, size: 20, color: CozyColors.blue),
      const SizedBox(height: 7),
      LText(value, style: Theme.of(context).textTheme.titleLarge),
      LText(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

class CozyArt extends StatelessWidget {
  final String kind;
  final double size;
  const CozyArt({super.key, required this.kind, this.size = 72});
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: RepaintBoundary(
        child: SizedBox(
          width: size,
          height: size,
          child: CustomPaint(painter: _CozyArtPainter(kind)),
        ),
      ),
    ),
  );
}

class _CozyArtPainter extends CustomPainter {
  final String kind;
  _CozyArtPainter(this.kind);
  @override
  void paint(Canvas c, Size size) {
    c.save();
    c.scale(size.width / 100, size.height / 100);
    void box(
      double x,
      double y,
      double w,
      double h,
      Color col, [
      double r = 5,
    ]) => c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
      Paint()..color = col,
    );
    void line(Offset a, Offset b, Color col, [double w = 3]) => c.drawLine(
      a,
      b,
      Paint()
        ..color = col
        ..strokeWidth = w
        ..strokeCap = StrokeCap.round,
    );
    c.drawOval(
      const Rect.fromLTWH(9, 85, 80, 8),
      Paint()..color = CozyColors.line,
    );
    if (kind == 'award') {
      box(28, 62, 44, 20, CozyColors.peach);
      box(43, 48, 14, 23, const Color(0xffcea366));
      c.drawCircle(
        const Offset(50, 35),
        26,
        Paint()..color = CozyColors.yellow,
      );
      paintVillageStar(c, const Offset(50, 35), 17, const Color(0xffd8a34b));
      box(20, 80, 61, 7, const Color(0xff8abda5));
      paintVillageStar(c, const Offset(83, 12), 6, const Color(0xffe4b85a));
    } else if (kind == 'collection') {
      c.save();
      c.translate(13, 9);
      c.rotate(-.13);
      box(0, 4, 57, 66, CozyColors.peach);
      c.restore();
      box(30, 20, 55, 64, CozyColors.paper);
      box(35, 25, 45, 33, CozyColors.sky);
      box(41, 37, 33, 19, const Color(0xff79a99b));
      box(38, 33, 39, 8, const Color(0xffbc9065));
      box(48, 40, 12, 13, CozyColors.yellow);
      line(const Offset(40, 66), const Offset(70, 66), CozyColors.muted);
      line(const Offset(40, 73), const Offset(61, 73), CozyColors.line);
      paintVillageStar(c, const Offset(84, 14), 7, const Color(0xffe6ba62));
    } else if (kind == 'welcome') {
      box(14, 33, 69, 48, CozyColors.peach);
      box(10, 25, 77, 14, const Color(0xffbd9369));
      box(24, 46, 22, 27, CozyColors.sky);
      box(55, 46, 17, 35, const Color(0xff83b5a5));
      line(const Offset(35, 48), const Offset(35, 71), CozyColors.paper);
      c.drawCircle(
        const Offset(82, 19),
        10,
        Paint()..color = CozyColors.yellow,
      );
      box(3, 70, 13, 15, const Color(0xffcba181));
      c.drawOval(
        const Rect.fromLTWH(0, 52, 21, 24),
        Paint()..color = const Color(0xffa0bf8c),
      );
    } else {
      box(16, 23, 62, 62, const Color(0xff8eb6a5));
      box(24, 18, 61, 61, CozyColors.paper);
      box(24, 18, 10, 61, CozyColors.sky);
      line(const Offset(43, 35), const Offset(73, 35), CozyColors.line);
      line(const Offset(43, 44), const Offset(70, 44), CozyColors.line);
      line(const Offset(43, 53), const Offset(63, 53), CozyColors.line);
      paintVillageStar(c, const Offset(67, 66), 10, const Color(0xffe1b153));
      box(38, 9, 6, 19, CozyColors.peach, 2);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_CozyArtPainter old) => old.kind != kind;
}
