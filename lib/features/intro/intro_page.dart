import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../dashboard/dashboard_page.dart';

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
    c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3500))
      ..forward().whenComplete(masuk);
  }

  void masuk() {
    if (selesai || !mounted) return;
    selesai = true;
    Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, __, ___) => const DashboardPage(),
          transitionsBuilder: (_, a, __, child) =>
              FadeTransition(opacity: a, child: child),
        ));
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Widget mata(double x, double kuat) => Positioned(
        left: 300 * x - 12,
        top: 300 * 0.365 - 7,
        child: Container(
          width: 24,
          height: 14,
          decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [
            BoxShadow(
                color: primary.withAlpha((kuat * 230).round()),
                blurRadius: 18,
                spreadRadius: 2),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: masuk,
          child: Center(
            child: AnimatedBuilder(
              animation: c,
              builder: (_, __) {
                final muncul = Curves.easeOutBack.transform((c.value * 2.5).clamp(0.0, 1.0));
                final gelombang = sin(c.value * pi * 4);
                final nyala = c.value < 0.3 ? 0.0 : 0.6 + 0.4 * sin(c.value * pi * 10);
                final teks = ((c.value - 0.4) * 3).clamp(0.0, 1.0);
                return Column(mainAxisSize: MainAxisSize.min, children: [
                  Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()
                      ..setEntry(3, 2, 0.0015)
                      ..rotateY(gelombang * 0.25),
                    child: Transform.translate(
                      offset: Offset(0, gelombang * 8),
                      child: Transform.scale(
                        scale: muncul,
                        child: SizedBox(
                          width: 300,
                          height: 300,
                          child: Stack(children: [
                            Center(
                              child: Transform.rotate(
                                angle: c.value * 4 * pi,
                                child: Container(
                                  width: 290,
                                  height: 290,
                                  padding: const EdgeInsets.all(7),
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: SweepGradient(colors: [
                                      Colors.transparent,
                                      primary,
                                      Colors.transparent,
                                      accent,
                                      Colors.transparent,
                                    ]),
                                  ),
                                  child: const DecoratedBox(
                                      decoration: BoxDecoration(
                                          shape: BoxShape.circle, color: bg)),
                                ),
                              ),
                            ),
                            Image.asset('assets/images/logo.png'),
                            mata(0.445, nyala),
                            mata(0.575, nyala),
                          ]),
                        ),
                      ),
                    ),
                  ),
                  Opacity(
                    opacity: teks,
                    child: const Column(children: [
                      Text('CELENGAN TARGET',
                          style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 3,
                              shadows: [Shadow(color: primary, blurRadius: 14)])),
                      SizedBox(height: 8),
                      Text('Nabung hari ini, raih tujuan nanti'),
                      SizedBox(height: 14),
                      Text('by Muhammad Irwansyah Abdillah',
                          style: TextStyle(fontSize: 12, color: accent)),
                    ]),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(width: 180, child: LinearProgressIndicator(value: c.value)),
                ]);
              },
            ),
          ),
        ),
      );
}
