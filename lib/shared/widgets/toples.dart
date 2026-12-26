import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/services/setelan.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../models/target_model.dart';

/// Controller berulang yang diam kalau animasi efek dimatikan.
abstract class _Gerak<T extends StatefulWidget> extends State<T>
    with SingleTickerProviderStateMixin<T> {
  late final AnimationController c;
  Duration get lama;

  @override
  void initState() {
    super.initState();
    c = AnimationController(vsync: this, duration: lama);
    if (Setelan.efek) c.repeat();
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }
}

/// Toples yang terisi sesuai progres, dengan koin jatuh.
class Toples extends StatefulWidget {
  const Toples(this.persen, {super.key});
  final double persen;
  @override
  State<Toples> createState() => _ToplesState();
}

class _ToplesState extends _Gerak<Toples> {
  @override
  Duration get lama => const Duration(seconds: 3);

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: widget.persen),
          duration: const Duration(milliseconds: 1200),
          curve: Curves.easeOutCubic,
          builder: (_, p, __) => CustomPaint(size: const Size(140, 180), painter: _Isi(c, p)),
        ),
      );
}

class _Isi extends CustomPainter {
  _Isi(this.t, this.p) : super(repaint: t);
  final Animation<double> t;
  final double p;

  @override
  void paint(Canvas canvas, Size s) {
    final badan = RRect.fromLTRBR(8, 30, s.width - 8, s.height, const Radius.circular(34));
    final koin = Paint()..color = gold;
    final jatuh = (t.value * 2) % 1;
    final dasar = s.height - (s.height - 30) * p;
    canvas.drawOval(
        Rect.fromCenter(
            center: Offset(s.width / 2, jatuh * jatuh * max(40, dasar)),
            width: 6 + 18 * cos(t.value * 25).abs(),
            height: 22),
        koin);
    canvas.save();
    canvas.clipRRect(badan);
    final air = Path()..moveTo(0, s.height);
    for (var x = 0.0; x <= s.width; x += 6) {
      air.lineTo(x, dasar + sin(x / 18 + t.value * 2 * pi) * 4);
    }
    air
      ..lineTo(s.width, s.height)
      ..close();
    canvas.drawPath(air, Paint()..color = primary.withAlpha(190));
    canvas.restore();
    final garis = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = Colors.white70;
    canvas.drawRRect(badan, garis);
    canvas.drawRect(Rect.fromLTRB(30, 18, s.width - 30, 30), garis);
  }

  @override
  bool shouldRepaint(_Isi old) => old.p != p;
}

/// Api streak yang berkedip; ungu setelah 7 hari.
class Api extends StatefulWidget {
  const Api(this.hari, {super.key});
  final int hari;
  @override
  State<Api> createState() => _ApiState();
}

class _ApiState extends _Gerak<Api> {
  @override
  Duration get lama => const Duration(milliseconds: 900);

  @override
  Widget build(BuildContext context) {
    if (widget.hari == 0) return const Icon(Icons.local_fire_department, color: Colors.grey);
    return AnimatedBuilder(
      animation: c,
      builder: (_, __) => Transform.scale(
        scale: 1.15 + 0.15 * sin(c.value * 2 * pi),
        child: Icon(Icons.local_fire_department,
            color: widget.hari >= 7 ? primary : Colors.orange),
      ),
    );
  }
}

/// Geser nabung per hari, lihat kapan target tercapai.
class Simulasi extends StatefulWidget {
  const Simulasi(this.t, {super.key});
  final Target t;
  @override
  State<Simulasi> createState() => _SimulasiState();
}

class _SimulasiState extends State<Simulasi> {
  double perHari = 10000;

  @override
  Widget build(BuildContext context) {
    if (widget.t.sisa == 0) return const SizedBox.shrink();
    final hari = (widget.t.sisa / perHari).ceil();
    final kapan = hari > 36500
        ? 'lebih dari 100 tahun'
        : tanggal(DateTime.now().add(Duration(days: hari))).substring(0, 10);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          Text('Kalau nabung ${rupiah(perHari.round())} per hari'),
          Slider(
              min: 2000,
              max: 200000,
              divisions: 99,
              value: perHari,
              onChanged: (v) => setState(() => perHari = v)),
          Text('Tercapai $hari hari lagi ($kapan)', style: const TextStyle(color: gold)),
        ]),
      ),
    );
  }
}
