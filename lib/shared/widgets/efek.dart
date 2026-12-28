import 'dart:math';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/setelan.dart';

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
final _pemutar = AudioPlayer();

void pesta(BuildContext context) {
  if (Setelan.suara) {
    _pemutar.play(AssetSource('sounds/koin.wav')).catchError((_) {});
  }
  if (Setelan.getar) HapticFeedback.heavyImpact();
  if (!Setelan.efek) return;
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
  static const warna = [Color(0xFF2F80FF), Color(0xFF55F2C2), Color(0xFFFFD166)];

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

/// Toples celengan bergetar lalu pecah saat target 100%.
void pecah(BuildContext context) {
  if (Setelan.getar) HapticFeedback.vibrate();
  showDialog<void>(
    context: context,
    builder: (c) => GestureDetector(
      onTap: () => Navigator.pop(c),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 2200),
        builder: (_, v, __) => CustomPaint(
          painter: _Toples(v),
          child: Align(
            alignment: const Alignment(0, 0.6),
            child: Opacity(
              opacity: ((v - 0.5) * 2).clamp(0.0, 1.0),
              child: const Text('TARGET TERCAPAI!\nKetuk untuk tutup',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 24, color: Color(0xFFFFD166), decoration: TextDecoration.none)),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Toples extends CustomPainter {
  _Toples(this.v);
  final double v;

  @override
  void paint(Canvas canvas, Size s) {
    final pusat = Offset(s.width / 2, s.height * 0.42);
    final kaca = Paint()..color = const Color(0xCC2F80FF);
    final koin = Paint()..color = const Color(0xFFFFD166);
    if (v < 0.4) {
      final o = pusat + Offset(sin(v * 120) * v * 25, 0);
      canvas.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromCenter(center: o, width: 150, height: 180), const Radius.circular(40)),
          kaca);
      canvas.drawRect(
          Rect.fromCenter(center: o - const Offset(0, 100), width: 100, height: 24), kaca);
      canvas.drawCircle(o, 30, koin);
      return;
    }
    final t = (v - 0.4) / 0.6;
    final r = Random(3);
    for (var i = 0; i < 50; i++) {
      final a = r.nextDouble() * 2 * pi;
      final j = (80 + r.nextDouble() * 220) * t;
      final p = pusat + Offset(cos(a) * j, sin(a) * j + 260 * t * t);
      if (i.isEven) {
        canvas.drawCircle(p, 9, koin);
      } else {
        final z = 24 * (1 - t * 0.5);
        canvas.drawPath(
            Path()
              ..moveTo(p.dx, p.dy - z)
              ..lineTo(p.dx + z * cos(a), p.dy + z * 0.6)
              ..lineTo(p.dx - z * 0.7, p.dy + z * sin(a))
              ..close(),
            kaca);
      }
    }
  }

  @override
  bool shouldRepaint(_Toples old) => old.v != v;
}
