import 'package:flutter/material.dart';
import 'app_theme.dart';

const daftarWarna = [
  ('Ungu', Color(0xFFB84DFF), Color(0xFF7628D9)),
  ('Hijau', Color(0xFF12B886), Color(0xFF087F5B)),
  ('Merah', Color(0xFFFF4D5E), Color(0xFFA51128)),
  ('Biru', Color(0xFF339AF0), Color(0xFF1864AB)),
];

final warnaTema = ValueNotifier(0);

ThemeData temaWarna(int i) {
  final (_, utama, gelap) = daftarWarna[i % daftarWarna.length];
  return appTheme.copyWith(
    colorScheme: appTheme.colorScheme.copyWith(primary: utama, secondary: gelap),
    navigationBarTheme: NavigationBarThemeData(indicatorColor: gelap),
  );
}
