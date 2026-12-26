import 'package:flutter/material.dart';

const bg = Color(0xFF08050F);
const surface = Color(0xFF151020);
const primary = Color(0xFFB84DFF);
const accent = Color(0xFF55F2C2);
const gold = Color(0xFFFFD166);

final appTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: bg,
  colorScheme: const ColorScheme.dark(
    primary: primary,
    onPrimary: Colors.white,
    secondary: Color(0xFF7628D9),
    surface: surface,
  ),
  appBarTheme: const AppBarTheme(backgroundColor: bg, centerTitle: true),
  cardTheme: CardThemeData(
    color: surface,
    margin: const EdgeInsets.only(bottom: 12),
    shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: Color(0x557628D9))),
  ),
  navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: surface, indicatorColor: Color(0xFF7628D9)),
  inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
);
