import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/setelan.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/ucapan.dart';
import '../../models/target_model.dart';

/// Peliharaan tumbuh dari jumlah hari menabung; suasana hati dari setoran terakhir.
class Pet extends StatefulWidget {
  const Pet(this.list, {super.key});
  final List<Target> list;
  @override
  State<Pet> createState() => _PetState();
}

class _PetState extends State<Pet> with TickerProviderStateMixin {
  late final c = AnimationController(vsync: this, duration: const Duration(seconds: 2));

  late final aksi =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  static const kostum = [('🎩 Topi', 7), ('🕶️ Kacamata', 30), ('🗡️ Pedang', 100)];
  static const ucapan = [
    'Sudah nabung belum, bang?',
    'Koin! Aku mau koin!',
    'Jajan terus, targetnya kapan?',
    'Semangat, dikit lagi!',
    'Hehe, geli!',
  ];
  final dipakai = <int>{};
  String bicara = '';
  bool makan = false;

  @override
  void initState() {
    super.initState();
    if (Setelan.efek) c.repeat();
    muat();
  }

  // Kalau ada setoran baru sejak terakhir dilihat, dia makan koin.
  Future<void> muat() async {
    final p = await SharedPreferences.getInstance();
    final n = widget.list.expand((t) => t.trx).where((x) => x.jumlah > 0).length;
    final lama = p.getInt('pet_makan') ?? n;
    await p.setInt('pet_makan', n);
    if (!mounted) return;
    setState(() {
      dipakai.addAll((p.getStringList('pet_kostum') ?? []).map(int.parse));
      if (n > lama) {
        makan = true;
        bicara = 'Nyam nyam! Makasih sudah setor 🪙';
      }
    });
    if (n > lama) aksi.forward(from: 0);
  }

  void ketuk() {
    setState(() {
      makan = false;
      bicara = ucapan[Random().nextInt(ucapan.length)];
    });
    aksi.forward(from: 0);
  }

  Future<void> pakai(int i) async {
    setState(() {
      if (!dipakai.remove(i)) dipakai.add(i);
    });
    final p = await SharedPreferences.getInstance();
    await p.setStringList('pet_kostum', [for (final k in dipakai) '$k']);
  }

  @override
  void dispose() {
    aksi.dispose();
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final setoran =
        widget.list.expand((t) => t.trx).where((x) => x.jumlah > 0).toList();
    final hari = {for (final x in setoran) DateUtils.dateOnly(x.waktu)};
    final n = hari.length;
    // Streak terpanjang membuka kostum.
    final urut = hari.toList()..sort();
    var rekor = 0, deret = 0;
    for (var i = 0; i < urut.length; i++) {
      final lanjut = i > 0 && (urut[i].difference(urut[i - 1]).inHours / 24).round() == 1;
      deret = lanjut ? deret + 1 : 1;
      rekor = max(rekor, deret);
    }
    final terbuka = {
      for (var i = 0; i < kostum.length; i++)
        if (rekor >= kostum[i].$2) i
    };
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
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: const Color(0xFF3A146B), borderRadius: BorderRadius.circular(16)),
              child: Text(bicara.isNotEmpty ? bicara : ucapanOtomatis(widget.list),
                  textAlign: TextAlign.center),
            ),
          GestureDetector(
            onTap: ketuk,
            child: AnimatedBuilder(
              animation: Listenable.merge([c, aksi]),
              builder: (_, __) => CustomPaint(
                  size: const Size(180, 210),
                  painter: _Gambar(tahap, jeda, c.value, aksi.value, makan,
                      dipakai.intersection(terbuka))),
            ),
          ),
          Text(nama[tahap], style: const TextStyle(fontSize: 20, color: gold)),
          Text('$suasana • $n hari menabung'),
          if (tahap < 3) Text('Berubah di $berikut hari', style: const TextStyle(color: accent)),
          const SizedBox(height: 10),
          Text('Lemari kostum • streak terbaik $rekor hari'),
          Wrap(spacing: 6, alignment: WrapAlignment.center, children: [
            for (var i = 0; i < kostum.length; i++)
              FilterChip(
                label: Text(terbuka.contains(i)
                    ? kostum[i].$1
                    : '🔒 ${kostum[i].$2} hari'),
                selected: terbuka.contains(i) && dipakai.contains(i),
                onSelected: terbuka.contains(i) && tahap > 0 ? (_) => pakai(i) : null,
              ),
          ]),
        ]),
      ),
    );
  }
}

class _Gambar extends CustomPainter {
  _Gambar(this.tahap, this.jeda, this.v, this.a, this.makan, this.kostum);
  final int tahap, jeda;
  final double v, a;
  final bool makan;
  final Set<int> kostum;

  @override
  void paint(Canvas canvas, Size s) {
    final tidur = jeda > 2;
    final gerak = sin(v * 2 * pi);
    final warna = tahap == 3 ? gold : primary;
    final pusat = Offset(s.width / 2, s.height / 2 + 15);

    // Aura: cahaya berdenyut dan lidah api yang berputar.
    for (var i = 3; i >= 1; i--) {
      canvas.drawCircle(pusat, 34.0 + i * 12 + gerak * 3,
          Paint()..color = warna.withAlpha(18 + tahap * 8));
    }
    for (var i = 0; i < 10 + tahap * 3; i++) {
      final sudut = i * 2 * pi / (10 + tahap * 3) + v * 2 * pi / (10 + tahap * 3) * 2;
      final j = 62 + 8 * sin(v * 2 * pi * 3 + i);
      canvas.drawCircle(pusat + Offset(cos(sudut) * j, sin(sudut) * j),
          i.isEven ? 4 : 2.5, Paint()..color = (i % 3 == 0 ? accent : warna).withAlpha(tidur ? 60 : 200));
    }

    final tulang = Paint()..color = const Color(0xFFE9E4F5);
    if (tahap == 0) {
      canvas.save();
      canvas.translate(pusat.dx, pusat.dy + 30);
      canvas.rotate(gerak * 0.08);
      canvas.drawOval(Rect.fromCenter(center: const Offset(0, -30), width: 60, height: 76), tulang);
      canvas.restore();
      return;
    }

    final skala = 0.72 + tahap * 0.12;
    canvas.save();
    final lompat = makan ? 0.0 : sin(a * pi) * 24;
    canvas.translate(pusat.dx, pusat.dy + (tidur ? 4 : gerak * 4) - lompat);
    canvas.scale(skala);
    final garis = Paint()
      ..color = tulang.color
      ..strokeWidth = 7
      ..strokeCap = StrokeCap.round;
    void ruas(List<Offset> titik) {
      for (var i = 0; i + 1 < titik.length; i++) {
        canvas.drawLine(titik[i], titik[i + 1], garis);
      }
      canvas.drawCircle(titik.last, 6, tulang);
    }

    // Jubah di belakang badan.
    if (tahap >= 2) {
      canvas.drawPath(
          Path()
            ..moveTo(-20, -12)
            ..lineTo(-42 - gerak * 4, 52)
            ..quadraticBezierTo(0, 40, 42 + gerak * 4, 52)
            ..lineTo(20, -12)
            ..close(),
          Paint()..color = const Color(0xFF5B21B6));
    }
    // Kaki, lalu tulang punggung, rusuk, dan panggul.
    ruas([const Offset(-8, 30), const Offset(-14, 50), const Offset(-17, 70)]);
    ruas([const Offset(8, 30), const Offset(14, 50), const Offset(17, 70)]);
    canvas.drawLine(const Offset(0, -8), const Offset(0, 30), garis);
    for (var i = 0; i < 3; i++) {
      final y = -1.0 + i * 10;
      final w = 17.0 - i * 3;
      canvas.drawLine(Offset(-w, y + 3), Offset(0, y - 2), garis..strokeWidth = 4);
      canvas.drawLine(Offset(w, y + 3), Offset(0, y - 2), garis);
    }
    garis.strokeWidth = 7;
    canvas.drawLine(const Offset(-11, 30), const Offset(11, 30), garis);
    // Tangan: kanan melambai kalau sudah setor hari ini.
    final lambai = jeda == 0 ? gerak * 9 : 0.0;
    ruas([const Offset(-7, -5), const Offset(-28, 9), Offset(-33, 30 + (tidur ? 0 : gerak * 3))]);
    ruas(jeda == 0
        ? [const Offset(7, -5), const Offset(30, -2), Offset(40 + lambai, -28)]
        : [const Offset(7, -5), const Offset(28, 9), const Offset(33, 30)]);

    // Kepala.
    canvas.drawCircle(const Offset(0, -34), 24, tulang);
    canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(-13, -20, 26, 14), const Radius.circular(6)),
        tulang);
    final gelap = Paint()..color = bg;
    for (final x in const [-9.0, 9.0]) {
      if (tidur) {
        canvas.drawRect(Rect.fromCenter(center: Offset(x, -34), width: 11, height: 3), gelap);
      } else {
        canvas.drawCircle(Offset(x, -34), 7, gelap);
        canvas.drawCircle(Offset(x, -34), 3, Paint()..color = jeda == 0 ? accent : primary);
      }
      canvas.drawLine(Offset(x / 2, -15), Offset(x / 2, -8), gelap..strokeWidth = 1.5);
    }
    canvas.drawCircle(const Offset(0, -24), 2.5, gelap);
    if (makan && a > 0 && a < 1) {
      // Mulut terbuka dan koin jatuh ke dalamnya.
      canvas.drawOval(
          Rect.fromCenter(
              center: const Offset(0, -12), width: 14, height: 4 + 8 * sin(a * pi * 6).abs()),
          gelap);
      if (a < 0.7) {
        canvas.drawCircle(Offset(0, -100 + 88 * a / 0.7), 7, Paint()..color = gold);
      }
    }
    if (kostum.contains(1)) {
      final lensa = Paint()..color = Colors.black;
      for (final x in const [-10.0, 10.0]) {
        canvas.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromCenter(center: Offset(x, -34), width: 17, height: 11),
                const Radius.circular(4)),
            lensa);
      }
      canvas.drawLine(const Offset(-2, -35), const Offset(2, -35), lensa..strokeWidth = 2);
    }
    if (kostum.contains(2)) {
      final bilah = Paint()
        ..color = accent
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(const Offset(-34, 30), const Offset(-56, -26), bilah);
      canvas.drawLine(const Offset(-45, 22), const Offset(-25, 15), bilah..color = gold);
    }
    if (kostum.contains(0)) {
      final topi = Paint()..color = const Color(0xFF111111);
      canvas.drawRect(const Rect.fromLTWH(-17, -82, 34, 27), topi);
      canvas.drawRect(const Rect.fromLTWH(-27, -57, 54, 6), topi);
      canvas.drawRect(const Rect.fromLTWH(-17, -64, 34, 6), Paint()..color = primary);
    }
    if (tahap == 3 && !kostum.contains(0)) {
      canvas.drawPath(
          Path()
            ..moveTo(-22, -52)
            ..lineTo(-15, -74)
            ..lineTo(-7, -60)
            ..lineTo(0, -78)
            ..lineTo(7, -60)
            ..lineTo(15, -74)
            ..lineTo(22, -52)
            ..close(),
          Paint()..color = gold);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Gambar old) => true;
}
