import 'dart:math';
import 'package:flutter/material.dart';

/// Kartu muncul bergeser dan memudar, berurutan.
class Muncul extends StatelessWidget {
  const Muncul({super.key, required this.urutan, required this.child});
  final int urutan;
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: 350 + min(urutan, 6) * 120),
        curve: Curves.easeOutCubic,
        child: child,
        builder: (_, v, c) => Opacity(
            opacity: v,
            child: Transform.translate(offset: Offset(0, 40 * (1 - v)), child: c)),
      );
}

/// Hujan koin dan konfeti sekali jalan.
void pesta(BuildContext context) {
  final overlay = Overlay.of(context);
  late final OverlayEntry e;
  e = OverlayEntry(
    builder: (_) => Positioned.fill(
      child: IgnorePointer(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1500),
          onEnd: () => e.remove(),
          builder: (_, v, __) => CustomPaint(painter: _Konfeti(v)),
        ),
      ),
    ),
  );
  overlay.insert(e);
}

class _Konfeti extends CustomPainter {
  _Konfeti(this.v);
  final double v;
  static const warna = [Color(0xFFB84DFF), Color(0xFF55F2C2), Color(0xFFFFD166)];

  @override
  void paint(Canvas canvas, Size s) {
    final r = Random(7);
    final cat = Paint();
    for (var i = 0; i < 60; i++) {
      final x = r.nextDouble() * s.width + sin(v * 8 + i) * 18;
      final y = -40 - r.nextDouble() * s.height * 0.5 + v * s.height * (1 + r.nextDouble());
      cat.color = warna[i % 3].withAlpha(((1 - v * v) * 255).round());
      canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: 10 * cos(v * 12 + i).abs() + 2, height: 10),
          cat);
    }
  }

  @override
  bool shouldRepaint(_Konfeti old) => old.v != v;
}
