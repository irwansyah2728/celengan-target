import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/partikel.dart';
import '../../shared/widgets/tengkorak.dart';
import '../dashboard/dashboard_page.dart';
import '../security/kunci.dart';

class IntroPage extends StatefulWidget {
  const IntroPage({super.key});
  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> with SingleTickerProviderStateMixin {
  late final AnimationController c;
  bool selesai = false;

  @override
  void initState() {
    super.initState();
    c = AnimationController(vsync: this, duration: const Duration(seconds: 5))
      ..forward().whenComplete(masuk);
  }

  void masuk() {
    if (selesai || !mounted) return;
    selesai = true;
    introSelesai.value = true;
    Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 700),
          pageBuilder: (_, __, ___) => const DashboardPage(),
          transitionsBuilder: (_, a, __, child) => FadeTransition(
              opacity: a,
              child: ScaleTransition(
                  scale: Tween(begin: 1.15, end: 1.0).animate(a), child: child)),
        ));
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  /// Nilai 0..1 untuk satu adegan, dari detik ke detik (dalam pecahan durasi).
  double adegan(double a, double b) => ((c.value - a) / (b - a)).clamp(0.0, 1.0);

  Widget cincin(double ukuran, double putar, Color warna) => Transform.rotate(
        angle: putar,
        child: SizedBox(
          width: ukuran,
          height: ukuran,
          child: CircularProgressIndicator(value: 0.65, strokeWidth: 3, color: warna),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: masuk,
          child: Stack(children: [
            const Positioned.fill(child: Partikel()),
            Center(
              child: AnimatedBuilder(
                animation: c,
                builder: (_, __) {
                  final naik = Curves.elasticOut.transform(adegan(0.08, 0.45));
                  final kilat = sin(adegan(0.38, 0.52) * pi * 3).abs() * (1 - adegan(0.38, 0.52));
                  const judul = 'CELENGAN TARGET';
                  final huruf = (judul.length * adegan(0.48, 0.75)).round();
                  return Column(mainAxisSize: MainAxisSize.min, children: [
                    SizedBox(
                      width: 320,
                      height: 320,
                      child: Stack(alignment: Alignment.center, children: [
                        Container(
                          width: 190,
                          height: 190,
                          decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [
                            BoxShadow(
                                color: primary.withAlpha((90 + 160 * kilat).round()),
                                blurRadius: 50 + 50 * kilat,
                                spreadRadius: 10 * adegan(0, 0.4)),
                          ]),
                        ),
                        cincin(300 * adegan(0, 0.3), c.value * 14, primary),
                        cincin(264 * adegan(0.1, 0.4), -c.value * 18, accent),
                        Transform.translate(
                          offset: Offset(sin(c.value * 90) * 7 * kilat, 120 * (1 - naik)),
                          child: Opacity(
                            opacity: adegan(0.08, 0.2),
                            child: Transform.scale(
                              scale: 0.4 + 0.6 * naik + 0.12 * kilat,
                              child: const GambarUtama(260),
                            ),
                          ),
                        ),
                      ]),
                    ),
                    const SizedBox(height: 12),
                    Text(judul.substring(0, huruf).padRight(judul.length),
                        style: const TextStyle(
                            fontSize: 26,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.bold,
                            shadows: [Shadow(color: primary, blurRadius: 18)])),
                    const SizedBox(height: 8),
                    Opacity(
                        opacity: adegan(0.72, 0.85),
                        child: const Text('Nabung hari ini, raih tujuan nanti')),
                    const SizedBox(height: 24),
                    SizedBox(width: 200, child: LinearProgressIndicator(value: c.value)),
                    const SizedBox(height: 6),
                    Text('${(c.value * 100).floor()}%', style: const TextStyle(color: accent)),
                  ]);
                },
              ),
            ),
          ]),
        ),
      );
}
