import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/services/setelan.dart';

/// Bara ungu yang naik pelan di latar.
class Partikel extends StatefulWidget {
  const Partikel({super.key});
  @override
  State<Partikel> createState() => _PartikelState();
}

class _PartikelState extends State<Partikel> with SingleTickerProviderStateMixin {
  late final AnimationController c;

  @override
  void initState() {
    super.initState();
    c = AnimationController(vsync: this, duration: const Duration(seconds: 12));
    if (Setelan.efek) c.repeat();
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      IgnorePointer(child: RepaintBoundary(child: CustomPaint(painter: _Lukis(c))));
}

class _Lukis extends CustomPainter {
  _Lukis(this.t) : super(repaint: t);
  final Animation<double> t;

  @override
  void paint(Canvas canvas, Size s) {
    final r = Random(11);
    final cat = Paint();
    for (var i = 0; i < 35; i++) {
      final maju = (r.nextDouble() + t.value * (1 + i % 2)) % 1;
      final x = r.nextDouble() * s.width + sin(maju * 2 * pi + i) * 14;
      cat.color = (i % 5 == 0 ? const Color(0xFF55F2C2) : const Color(0xFF2F80FF))
          .withAlpha((sin(maju * pi) * 130).round().clamp(0, 255));
      canvas.drawCircle(Offset(x, s.height * (1 - maju)), 1 + r.nextDouble() * 2.5, cat);
    }
  }

  @override
  bool shouldRepaint(_Lukis old) => false;
}
