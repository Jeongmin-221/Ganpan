import '../l10n/localization.dart';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
export '../theme/app_theme.dart' show ink, blue;

Widget gap([double height = 16]) => SizedBox(height: height);
Widget panel(Widget child, {Color color = Colors.white}) => Container(
  width: double.infinity,
  padding: const EdgeInsets.all(20),
  decoration: BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(22),
  ),
  child: child,
);
Widget heading(String text) => Padding(
  padding: const EdgeInsets.only(top: 24, bottom: 12),
  child: LText(
    text,
    style: const TextStyle(
      fontSize: 19,
      fontWeight: FontWeight.w700,
      color: ink,
    ),
  ),
);
