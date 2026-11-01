import 'package:flutter/material.dart';

abstract final class CozyColors {
  static const cream = Color(0xfffbfaf5),
      paper = Color(0xffffffff),
      ink = Color(0xff20352f),
      primary = Color(0xff176b60),
      muted = Color(0xff596963),
      mint = Color(0xffe3f2e9),
      peach = Color(0xfffce7dc),
      yellow = Color(0xfffff1c7),
      line = Color(0xffe1e7de),
      sky = Color(0xffe8f3ed),
      danger = Color(0xffa92e25),
      dangerSoft = Color(0xffffece7),
      dangerOutline = Color(0xffe9b5ad);
  // Kept for existing screens; all primary actions share the same token.
  static const blue = primary;
  static const radius = 22.0, gap = 16.0;
  static const compactGap = 8.0, rowRadius = 16.0;
}
