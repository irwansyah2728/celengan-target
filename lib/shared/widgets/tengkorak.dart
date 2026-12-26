import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/services/setelan.dart';

/// Tengkorak melayang dengan mata berkedip.
class Tengkorak extends StatefulWidget {
  const Tengkorak({super.key});
  @override
  State<Tengkorak> createState() => _TengkorakState();
}

class _TengkorakState extends State<Tengkorak> with SingleTickerProviderStateMixin {
  late final AnimationController c;

  @override
  void initState() {
    super.initState();
    c = AnimationController(vsync: this, duration: const Duration(seconds: 4));
    if (Setelan.efek) c.repeat();
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: AnimatedBuilder(
          animation: c,
          child: Image.asset('assets/images/logo.png', width: 180, height: 180),
          builder: (_, gambar) {
            final kedip = c.value > 0.46 && c.value < 0.5;
            return Transform.translate(
              offset: Offset(0, sin(c.value * 2 * pi) * 5),
              child: Stack(children: [
                gambar!,
                for (final x in const [0.445, 0.575])
                  Positioned(
                    left: 180 * x - 7,
                    top: 180 * 0.365 - 3,
                    child: Container(
                      width: 14,
                      height: kedip ? 1 : 6,
                      decoration: const BoxDecoration(boxShadow: [
                        BoxShadow(color: Color(0xCCB84DFF), blurRadius: 10, spreadRadius: 1),
                      ]),
                    ),
                  ),
              ]),
            );
          },
        ),
      );
}
