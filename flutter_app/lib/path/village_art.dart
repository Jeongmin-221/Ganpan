import '../l10n/localization.dart';

import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/cozy_tokens.dart';

const villageCream = CozyColors.cream;
const villageInk = CozyColors.ink;
const villageBlue = CozyColors.blue;

class VillageTheme {
  final String fieldId, chapter, subtitle, sign;
  final Color accent, soft;
  const VillageTheme(
    this.fieldId,
    this.chapter,
    this.subtitle,
    this.sign,
    this.accent,
    this.soft,
  );
  static VillageTheme forField(String id) => switch (id) {
    'restaurant' => const VillageTheme(
      'restaurant',
      '',
      '',
      '음식점',
      Color(0xffb96f51),
      Color(0xfffce7dc),
    ),
    'directions' => const VillageTheme(
      'directions',
      '',
      '',
      '',
      Color(0xff438a71),
      Color(0xffe3f2e9),
    ),
    'sightseeing' => const VillageTheme(
      'sightseeing',
      '',
      '',
      '',
      Color(0xff728848),
      Color(0xffe6efd9),
    ),
    'transport' => const VillageTheme(
      'transport',
      'Around the station',
      'A little trip through the city',
      '역',
      Color(0xff378caa),
      Color(0xffdceff4),
    ),
    'shopping' => const VillageTheme(
      'shopping',
      'Market-day discoveries',
      'Small shops, useful words',
      '상점',
      Color(0xffcc7866),
      Color(0xffffe6d9),
    ),
    'places' => const VillageTheme(
      'places',
      'Our little neighborhood',
      'Find the places you need',
      '약국',
      Color(0xff4d957e),
      Color(0xffdeeee2),
    ),
    'travel' => const VillageTheme(
      'travel',
      'A new corner of Korea',
      'Check in, then explore',
      '호텔',
      Color(0xff8a80b5),
      Color(0xffeae4f5),
    ),
    'daily' => const VillageTheme(
      'daily',
      'Hello, neighbor!',
      'Every conversation starts small',
      '안녕',
      Color(0xffc68b37),
      Color(0xffffedc4),
    ),
    _ => const VillageTheme(
      'food',
      'A stroll down café lane',
      'Good food. A few new words.',
      '카페',
      Color(0xffb97b4c),
      Color(0xfff7e4ca),
    ),
  };
}

/// Original vector scenes, drawn locally. Decorations have no learning meaning.
class VillageScene extends StatelessWidget {
  final String fieldId;
  final int variant;
  final double size;
  const VillageScene({
    super.key,
    required this.fieldId,
    this.variant = 0,
    this.size = 80,
  });
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: RepaintBoundary(
        child: SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _ScenePainter(
              VillageTheme.forField(fieldId),
              variant,
              ui(context, 'Hi!'),
              ui(context, 'Hi'),
              ui(context, 'BUS'),
            ),
          ),
        ),
      ),
    ),
  );
}

class _ScenePainter extends CustomPainter {
  final VillageTheme theme;
  final int variant;
  final String greeting, shortGreeting, bus;
  _ScenePainter(
    this.theme,
    this.variant,
    this.greeting,
    this.shortGreeting,
    this.bus,
  );
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final outline = const Color(0xff506568);
    void box(double x, double y, double w, double h, Color c, [double r = 4]) =>
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, w, h),
            Radius.circular(r),
          ),
          Paint()..color = c,
        );
    void oval(double x, double y, double w, double h, Color c) =>
        canvas.drawOval(Rect.fromLTWH(x, y, w, h), Paint()..color = c);
    void line(Offset a, Offset b, Color c, [double w = 3]) => canvas.drawLine(
      a,
      b,
      Paint()
        ..color = c
        ..strokeWidth = w
        ..strokeCap = StrokeCap.round,
    );
    void label(
      String text,
      double x,
      double y,
      double width, {
      double font = 11,
      Color color = villageInk,
    }) {
      final p = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: 'Noto Sans KR',
            fontFamilyFallback: const ['Plus Jakarta Sans'],
            fontSize: font,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout(maxWidth: width);
      p.paint(canvas, Offset(x, y));
    }

    void leaves(double x, double y) {
      line(Offset(x, y + 10), Offset(x, y + 28), const Color(0xff8d7650), 4);
      oval(x - 12, y - 8, 24, 27, const Color(0xffa0bd85));
      oval(x - 5, y - 15, 22, 25, const Color(0xffbdd19b));
    }

    oval(9, 85, 83, 9, const Color(0xffe8dec5));
    if (variant % 3 == 2) {
      // Theme-specific small props rather than interchangeable generic icons.
      switch (theme.fieldId) {
        case 'food':
          box(22, 40, 42, 34, const Color(0xfffff3d7), 9);
          canvas.drawArc(
            Rect.fromLTWH(52, 43, 24, 25),
            -math.pi / 2,
            math.pi,
            false,
            Paint()
              ..color = theme.accent
              ..strokeWidth = 6
              ..style = PaintingStyle.stroke,
          );
          box(21, 40, 44, 8, theme.accent, 4);
          line(const Offset(35, 31), const Offset(32, 19), theme.accent, 2);
          line(const Offset(48, 29), const Offset(51, 17), theme.accent, 2);
          oval(15, 77, 66, 7, const Color(0xffc1d8b1));
          break;
        case 'transport':
          box(44, 23, 7, 65, outline, 2);
          box(19, 19, 57, 28, theme.accent, 8);
          label(bus, 25, 25, 50, font: 15, color: Colors.white);
          box(64, 68, 22, 16, const Color(0xffd3b58f), 2);
          break;
        case 'shopping':
          box(25, 39, 49, 43, theme.soft, 5);
          canvas.drawArc(
            Rect.fromLTWH(37, 23, 23, 31),
            math.pi,
            math.pi,
            false,
            Paint()
              ..color = theme.accent
              ..strokeWidth = 5
              ..style = PaintingStyle.stroke,
          );
          box(47, 39, 7, 43, theme.accent, 0);
          box(25, 55, 49, 7, theme.accent, 0);
          break;
        case 'places':
          box(27, 35, 48, 49, theme.soft, 7);
          box(43, 43, 14, 32, theme.accent, 2);
          box(34, 52, 32, 14, theme.accent, 2);
          break;
        case 'travel':
          box(28, 35, 44, 47, theme.accent, 8);
          box(38, 22, 24, 18, outline, 5);
          box(42, 25, 16, 13, villageCream, 2);
          line(const Offset(40, 45), const Offset(40, 72), theme.soft);
          line(const Offset(60, 45), const Offset(60, 72), theme.soft);
          oval(34, 81, 8, 8, outline);
          oval(60, 81, 8, 8, outline);
          break;
        default:
          box(13, 24, 56, 39, theme.soft, 12);
          canvas.drawPath(
            Path()
              ..moveTo(25, 59)
              ..lineTo(21, 73)
              ..lineTo(43, 60),
            Paint()..color = theme.soft,
          );
          label('안녕', 20, 32, 49, font: 17);
          box(51, 62, 34, 22, const Color(0xffd9e9df), 8);
          label(greeting, 57, 64, 29, font: 12);
      }
    } else if (theme.fieldId == 'directions') {
      final map = Path()
        ..moveTo(10, 36)
        ..lineTo(36, 28)
        ..lineTo(62, 36)
        ..lineTo(88, 28)
        ..lineTo(88, 80)
        ..lineTo(62, 88)
        ..lineTo(36, 80)
        ..lineTo(10, 88)
        ..close();
      canvas.drawPath(map, Paint()..color = theme.soft);
      line(const Offset(36, 30), const Offset(36, 80), Colors.white, 2);
      line(const Offset(62, 37), const Offset(62, 87), Colors.white, 2);
      final route = Path()
        ..moveTo(20, 70)
        ..lineTo(37, 58)
        ..lineTo(52, 68)
        ..lineTo(70, 48);
      canvas.drawPath(
        route,
        Paint()
          ..color = theme.accent
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
      oval(56, 12, 28, 30, theme.accent);
      final pin = Path()
        ..moveTo(58, 33)
        ..lineTo(70, 51)
        ..lineTo(82, 33)
        ..close();
      canvas.drawPath(pin, Paint()..color = theme.accent);
      oval(64, 20, 12, 12, Colors.white);
    } else if (theme.fieldId == 'sightseeing') {
      leaves(12, 53);
      leaves(90, 53);
      box(27, 44, 46, 40, const Color(0xfff5dfbb), 2);
      box(40, 55, 20, 29, theme.accent, 8);
      line(const Offset(29, 48), const Offset(29, 83), outline, 4);
      line(const Offset(71, 48), const Offset(71, 83), outline, 4);
      final roof = Path()
        ..moveTo(10, 44)
        ..quadraticBezierTo(31, 37, 50, 20)
        ..quadraticBezierTo(69, 37, 90, 44)
        ..quadraticBezierTo(50, 53, 10, 44);
      canvas.drawPath(roof, Paint()..color = theme.accent);
      line(const Offset(15, 47), const Offset(85, 47), outline, 3);
      box(22, 83, 56, 5, const Color(0xffc5b9a1), 2);
    } else if (theme.fieldId == 'transport') {
      // A friendly city bus with a station sign.
      box(13, 35, 73, 43, theme.accent, 11);
      box(20, 40, 37, 19, const Color(0xffdeeff3), 4);
      box(62, 40, 16, 29, const Color(0xfff5df99), 3);
      line(const Offset(37, 40), const Offset(37, 58), theme.accent, 3);
      oval(22, 72, 15, 15, outline);
      oval(65, 72, 15, 15, outline);
      oval(26, 76, 7, 7, const Color(0xffeef2e8));
      oval(69, 76, 7, 7, const Color(0xffeef2e8));
      box(18, 64, 7, 4, const Color(0xffffe09a));
      box(7, 17, 47, 15, theme.soft);
      label('서울', 10, 18, 44, font: 10);
    } else if (theme.fieldId == 'daily') {
      box(9, 23, 61, 42, theme.soft, 14);
      canvas.drawPath(
        Path()
          ..moveTo(28, 62)
          ..lineTo(23, 77)
          ..lineTo(44, 62),
        Paint()..color = theme.soft,
      );
      label(variant.isEven ? '가 나' : '안 녕', 18, 33, 50, font: 17);
      box(57, 57, 30, 26, const Color(0xffc6e0d9), 10);
      label(shortGreeting, 63, 61, 24, font: 12);
      oval(7, 81, 8, 8, theme.accent);
    } else {
      final isHotel = theme.fieldId == 'travel';
      box(
        20,
        isHotel ? 20 : 36,
        61,
        isHotel ? 65 : 49,
        isHotel ? theme.soft : const Color(0xffffedcd),
        5,
      );
      box(16, isHotel ? 14 : 28, 69, 14, theme.accent, 4);
      label(
        theme.sign,
        24,
        isHotel ? 15 : 28,
        54,
        font: 11,
        color: Colors.white,
      );
      box(57, 57, 17, 28, theme.accent, 3);
      box(60, 61, 10, 13, const Color(0xffe4f1ee), 2);
      oval(67, 77, 2, 2, villageCream);
      box(27, 54, 23, 23, const Color(0xffc4dfdf), 3);
      line(const Offset(38, 55), const Offset(38, 76), villageCream, 3);
      if (isHotel) {
        box(28, 34, 13, 14, const Color(0xffffdf98), 2);
        box(48, 34, 13, 14, const Color(0xffffdf98), 2);
        box(67, 34, 8, 14, const Color(0xffffdf98), 2);
      } else if (theme.fieldId == 'places') {
        box(31, 44, 7, 19, theme.accent, 1);
        box(25, 50, 19, 7, theme.accent, 1);
      } else {
        box(17, 42, 67, 10, theme.soft, 1);
        for (var i = 0; i < 5; i++) {
          box(18 + i * 13, 42, 7, 12, theme.accent, 2);
        }
      }
      leaves(9, 65);
      box(1, 80, 15, 8, const Color(0xffcd9677), 2);
      if (theme.fieldId == 'shopping') {
        box(81, 64, 14, 18, theme.soft, 2);
        line(const Offset(84, 64), const Offset(91, 64), theme.accent, 3);
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScenePainter old) =>
      old.theme.fieldId != theme.fieldId ||
      old.variant != variant ||
      old.greeting != greeting ||
      old.shortGreeting != shortGreeting ||
      old.bus != bus;
}

void paintVillageStar(
  Canvas canvas,
  Offset center,
  double radius,
  Color color,
) {
  final path = Path();
  for (var i = 0; i < 10; i++) {
    final a = -math.pi / 2 + i * math.pi / 5;
    final r = i.isEven ? radius : radius * .46;
    final p = center + Offset(math.cos(a) * r, math.sin(a) * r);
    if (i == 0) {
      path.moveTo(p.dx, p.dy);
    } else {
      path.lineTo(p.dx, p.dy);
    }
  }
  canvas.drawPath(path..close(), Paint()..color = color);
}
