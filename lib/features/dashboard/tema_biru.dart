import 'package:flutter/material.dart';

const birulatar = Color(0xFF06080D);
const birukartu = Color(0xFF11151E);
const biru = Color(0xFF2F80FF);

/// Warna biru khusus beranda dan menu bawah.
class TemaBiru extends StatelessWidget {
  const TemaBiru({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return Theme(
      data: t.copyWith(
        colorScheme: t.colorScheme.copyWith(
            primary: biru, secondary: const Color(0xFF1C5FD0), surface: birukartu),
        cardTheme: CardThemeData(
          color: birukartu,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: Color(0x22FFFFFF))),
        ),
      ),
      child: child,
    );
  }
}
