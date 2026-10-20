import 'package:flutter/material.dart';

const ink = Color(0xff17324d);
const blue = Color(0xff2878c8);
ThemeData ganpanTheme() => ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: blue,
    primary: blue,
    surface: const Color(0xfff6f7f9),
  ),
  scaffoldBackgroundColor: const Color(0xfff6f7f9),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xfff6f7f9),
    foregroundColor: ink,
    centerTitle: false,
    titleTextStyle: TextStyle(
      color: ink,
      fontSize: 19,
      fontWeight: FontWeight.w700,
    ),
  ),
  cardTheme: CardThemeData(
    color: Colors.white,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),
  navigationBarTheme: const NavigationBarThemeData(
    backgroundColor: Colors.white,
    indicatorColor: Color(0xffeaf3fb),
    height: 72,
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(48, 52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(48, 50),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      side: const BorderSide(color: Color(0xffdce4ec)),
    ),
  ),
  chipTheme: ChipThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    side: const BorderSide(color: Color(0xffdce4ec)),
  ),
  textTheme: const TextTheme(
    headlineLarge: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w800,
      color: ink,
    ),
    headlineSmall: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w700,
      color: ink,
    ),
    titleLarge: TextStyle(fontWeight: FontWeight.w700, color: ink),
    bodyLarge: TextStyle(color: ink),
    bodyMedium: TextStyle(color: ink, height: 1.5),
  ),
);
