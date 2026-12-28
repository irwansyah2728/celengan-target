import 'package:flutter/material.dart';

const bg = Color(0xFF06080D);
const surface = Color(0xFF11151E);
const primary = Color(0xFF2F80FF);
const accent = Color(0xFF55F2C2);
const gold = Color(0xFFFFD166);

final appTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: bg,
  colorScheme: const ColorScheme.dark(
    primary: primary,
    onPrimary: Colors.white,
    secondary: Color(0xFF1C5FD0),
    surface: surface,
  ),
  appBarTheme: const AppBarTheme(backgroundColor: bg, centerTitle: true),
  cardTheme: CardThemeData(
    color: surface,
    margin: const EdgeInsets.only(bottom: 12),
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: Color(0x22FFFFFF))),
  ),
  navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: surface, indicatorColor: Color(0xFF1C5FD0)),
  inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
);
