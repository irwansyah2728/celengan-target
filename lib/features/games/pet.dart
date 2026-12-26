import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/services/setelan.dart';
import '../../core/theme/app_theme.dart';
import '../../models/target_model.dart';

/// Peliharaan tumbuh dari jumlah hari menabung; suasana hati dari setoran terakhir.
class Pet extends StatefulWidget {
  const Pet(this.list, {super.key});
  final List<Target> list;
  @override
  State<Pet> createState() => _PetState();
}

class _PetState extends State<Pet> with SingleTickerProviderStateMixin {
  late final c = AnimationController(vsync: this, duration: const Duration(seconds: 2));

  @override
  void initState() {
    super.initState();
    if (Setelan.efek) c.repeat();
  }

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final setoran =
        widget.list.expand((t) => t.trx).where((x) => x.jumlah > 0).toList();
    final hari = {for (final x in setoran) DateUtils.dateOnly(x.waktu)};
    final n = hari.length;
    final tahap = n == 0 ? 0 : n < 7 ? 1 : n < 30 ? 2 : 3;
    final terakhir = setoran.isEmpty
        ? null
        : setoran.map((x) => x.waktu).reduce((a, b) => a.isAfter(b) ? a : b);
    final jeda = terakhir == null
        ? 99
        : DateUtils.dateOnly(DateTime.now()).difference(DateUtils.dateOnly(terakhir)).inDays;
    final suasana = jeda == 0 ? 'Senang' : jeda <= 2 ? 'Lapar koin' : 'Tidur';
    const nama = ['Telur Arwah', 'Bayi Tengkorak', 'Tengkorak Muda', 'Raja Tengkorak'];
    final berikut = [1, 7, 30, 30][tahap];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          AnimatedBuilder(
            animation: c,
            builder: (_, __) => CustomPaint(
                size: const Size(150, 150), painter: _Gambar(tahap, jeda, c.value)),
          ),
          Text(nama[tahap], style: const TextStyle(fontSize: 20, color: gold)),
          Text('$suasana • $n hari menabung'),
          if (tahap < 3) Text('Berubah di $berikut hari', style: const TextStyle(color: accent)),
        ]),
      ),
    );
  }
}

class _Gambar extends CustomPainter {
  _Gambar(this.tahap, this.jeda, this.v);
  final int tahap, jeda;
  final double v;

  @override
  void paint(Canvas canvas, Size s) {
    final o = Offset(s.width / 2, s.height / 2 + sin(v * 2 * pi) * (jeda > 2 ? 2 : 8));
    final tulang = Paint()..color = const Color(0xFFE9E4F5);
    final gelap = Paint()..color = bg;
    canvas.drawCircle(o, 45.0 + tahap * 6,
        Paint()..color = primary.withAlpha(50 + tahap * 25));
    if (tahap == 0) {
      canvas.drawOval(Rect.fromCenter(center: o, width: 68, height: 86), tulang);
      return;
    }
    final r = 26.0 + tahap * 6;
    canvas.drawCircle(o, r, tulang);
    canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: o + Offset(0, r * 0.85), width: r, height: r * 0.6),
            const Radius.circular(8)),
        tulang);
    for (final x in [-r * 0.4, r * 0.4]) {
      final mata = o + Offset(x, -2);
      if (jeda > 2) {
        canvas.drawRect(Rect.fromCenter(center: mata, width: 14, height: 3), gelap);
      } else {
        canvas.drawCircle(mata, r * 0.22, gelap);
        canvas.drawCircle(mata, r * 0.08, Paint()..color = jeda == 0 ? accent : primary);
      }
    }
    if (tahap == 3) {
      final y = o.dy - r - 4;
      final mahkota = Path()..moveTo(o.dx - 28, y);
      for (var i = 0; i < 3; i++) {
        mahkota
          ..lineTo(o.dx - 19 + i * 19, y - 22)
          ..lineTo(o.dx - 9 + i * 19 - (i == 2 ? -1 : 0), y - 6);
      }
      mahkota
        ..lineTo(o.dx + 28, y)
        ..close();
      canvas.drawPath(mahkota, Paint()..color = gold);
    }
  }

  @override
  bool shouldRepaint(_Gambar old) => old.v != v || old.tahap != tahap || old.jeda != jeda;
}
