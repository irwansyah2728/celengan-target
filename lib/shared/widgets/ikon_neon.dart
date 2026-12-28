import 'package:flutter/material.dart';

/// Ikon menu: kotak lembut sewarna tema.
class IkonNeon extends StatelessWidget {
  const IkonNeon(this.ikon, this.warna, {super.key, this.ukuran = 44});
  final IconData ikon;
  // Dipertahankan agar pemanggil lama tetap jalan.
  final int warna;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    final w = Theme.of(context).colorScheme.primary;
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
          color: w.withAlpha(35), borderRadius: BorderRadius.circular(ukuran * 0.3)),
      child: Icon(ikon, size: ukuran * 0.55, color: w),
    );
  }
}
