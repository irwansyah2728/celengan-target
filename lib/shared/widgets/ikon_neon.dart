import 'package:flutter/material.dart';

const _pasangan = [
  [Color(0xFFB84DFF), Color(0xFF5B21B6)],
  [Color(0xFF55F2C2), Color(0xFF0E7490)],
  [Color(0xFFFFD166), Color(0xFFE85D04)],
  [Color(0xFFFF4D8D), Color(0xFF7A1FA2)],
  [Color(0xFF4CC9F0), Color(0xFF3A0CA3)],
];

/// Ikon putih di kotak gradasi bercahaya.
class IkonNeon extends StatelessWidget {
  const IkonNeon(this.ikon, this.warna, {super.key, this.ukuran = 40});
  final IconData ikon;
  final int warna;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    final w = _pasangan[warna % _pasangan.length];
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight, colors: w),
        borderRadius: BorderRadius.circular(ukuran * 0.34),
        boxShadow: [BoxShadow(color: w[0].withAlpha(110), blurRadius: 10)],
      ),
      child: Icon(ikon, size: ukuran * 0.6, color: Colors.white),
    );
  }
}
