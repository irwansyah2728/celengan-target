import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../core/theme/app_theme.dart';

const _besar = TextStyle(fontSize: 22, fontWeight: FontWeight.bold);

class TebakGambar extends StatefulWidget {
  const TebakGambar({super.key});
  @override
  State<TebakGambar> createState() => _TebakState();
}

class _TebakState extends State<TebakGambar> {
  static const soal = [
    ('👁️ + 🦶', 'Mata kaki'),
    ('☀️ + 🌻', 'Bunga matahari'),
    ('🏠 + 🤒', 'Rumah sakit'),
    ('🚃 + 🔥', 'Kereta api'),
    ('💧 + 👁️', 'Air mata'),
    ('🌙 + 🍯', 'Bulan madu'),
    ('🍎 + ❤️', 'Buah hati'),
    ('🐐 + ⬛', 'Kambing hitam'),
    ('👶 + 🔑', 'Anak kunci'),
    ('✋ + ➡️', 'Tangan kanan'),
  ];
  var urut = [...soal]..shuffle();
  int no = 0, skor = 0;
  String? pilih;
  late List<String> opsi = buatOpsi();

  List<String> buatOpsi() {
    final benar = urut[no].$2;
    final lain = [for (final s in soal) if (s.$2 != benar) s.$2]..shuffle();
    return [benar, ...lain.take(3)]..shuffle();
  }

  Future<void> jawab(String j) async {
    if (pilih != null) return;
    setState(() {
      pilih = j;
      if (j == urut[no].$2) skor++;
    });
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() {
      no++;
      pilih = null;
      if (no < urut.length) opsi = buatOpsi();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (no >= urut.length) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('🏆', style: TextStyle(fontSize: 90)),
          Text('Skor $skor dari ${urut.length}', style: _besar),
          const SizedBox(height: 16),
          FilledButton(
              onPressed: () => setState(() {
                    urut.shuffle();
                    no = 0;
                    skor = 0;
                    opsi = buatOpsi();
                  }),
              child: const Text('Main lagi')),
        ]),
      );
    }
    return ListView(padding: const EdgeInsets.all(20), children: [
      LinearProgressIndicator(value: no / urut.length, minHeight: 8),
      const SizedBox(height: 12),
      Text('Soal ${no + 1}  •  Skor $skor', textAlign: TextAlign.center),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
        child: Container(
          key: ValueKey(no),
          margin: const EdgeInsets.symmetric(vertical: 24),
          padding: const EdgeInsets.symmetric(vertical: 44),
          decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: primary, width: 2)),
          child: Text(urut[no].$1,
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 54)),
        ),
      ),
      for (final o in opsi)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: FilledButton(
            style: FilledButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: pilih == null
                    ? const Color(0xFF7628D9)
                    : o == urut[no].$2
                        ? Colors.green
                        : o == pilih ? Colors.red : surface),
            onPressed: () => jawab(o),
            child: Text(o, style: const TextStyle(fontSize: 18, color: Colors.white)),
          ),
        ),
    ]);
  }
}

class Puzzle extends StatefulWidget {
  const Puzzle({super.key});
  @override
  State<Puzzle> createState() => _PuzzleState();
}

class _PuzzleState extends State<Puzzle> {
  // Isi tiap petak; 8 adalah petak kosong.
  final kotak = List.generate(9, (i) => i);
  int langkah = 0;
  bool angka = true;

  @override
  void initState() {
    super.initState();
    acak();
  }

  bool get beres => List.generate(9, (i) => kotak[i] == i).every((x) => x);

  bool geser(int i) {
    final k = kotak.indexOf(8);
    if ((i ~/ 3 - k ~/ 3).abs() + (i % 3 - k % 3).abs() != 1) return false;
    kotak[k] = kotak[i];
    kotak[i] = 8;
    return true;
  }

  // Diacak dengan langkah sah supaya selalu bisa diselesaikan.
  void acak() {
    final r = Random();
    for (var n = 0; n < 150 || beres; n++) {
      geser(r.nextInt(9));
    }
    langkah = 0;
  }

  @override
  Widget build(BuildContext context) {
    final sisi = min(MediaQuery.of(context).size.width - 32, 360.0);
    final p = sisi / 3;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text(beres ? '🎉 Selesai dalam $langkah langkah!' : 'Langkah: $langkah',
          textAlign: TextAlign.center, style: _besar),
      const SizedBox(height: 16),
      Center(
        child: SizedBox(
          width: sisi,
          height: sisi,
          child: Stack(children: [
            for (var v = 0; v < 9; v++)
              if (v != 8 || beres)
                AnimatedPositioned(
                  key: ValueKey(v),
                  duration: const Duration(milliseconds: 180),
                  left: kotak.indexOf(v) % 3 * p,
                  top: kotak.indexOf(v) ~/ 3 * p,
                  width: p,
                  height: p,
                  child: GestureDetector(
                    onTap: beres
                        ? null
                        : () => setState(() {
                              if (geser(kotak.indexOf(v))) langkah++;
                            }),
                    child: Container(
                      margin: const EdgeInsets.all(2),
                      clipBehavior: Clip.antiAlias,
                      decoration: BoxDecoration(
                          color: const Color(0xFF2A0F55),
                          borderRadius: BorderRadius.circular(12)),
                      child: Stack(fit: StackFit.expand, children: [
                        FittedBox(
                          fit: BoxFit.fill,
                          child: ClipRect(
                            child: Align(
                              alignment: Alignment(v % 3 - 1.0, v ~/ 3 - 1.0),
                              widthFactor: 1 / 3,
                              heightFactor: 1 / 3,
                              child: Image.asset('assets/images/logo.png',
                                  width: 360, height: 360),
                            ),
                          ),
                        ),
                        if (angka && !beres)
                          Positioned(left: 6, top: 2, child: Text('${v + 1}')),
                      ]),
                    ),
                  ),
                ),
          ]),
        ),
      ),
      SwitchListTile(
          title: const Text('Bantuan angka'),
          value: angka,
          onChanged: (v) => setState(() => angka = v)),
      FilledButton(onPressed: () => setState(acak), child: const Text('Acak ulang')),
    ]);
  }
}

class Memori extends StatefulWidget {
  const Memori({super.key});
  @override
  State<Memori> createState() => _MemoriState();
}

class _MemoriState extends State<Memori> {
  static const gambar = ['💀', '🔥', '💎', '👑', '🪙', '🚀', '🏍️', '📱'];
  late List<int> kartu;
  final buka = <int>[];
  final cocok = <int>{};
  int langkah = 0, ronde = 0;

  @override
  void initState() {
    super.initState();
    acak();
  }

  void acak() {
    kartu = [for (var i = 0; i < 16; i++) i % 8]..shuffle();
    buka.clear();
    cocok.clear();
    langkah = 0;
    ronde++;
  }

  Future<void> pilih(int i) async {
    if (buka.length == 2 || buka.contains(i) || cocok.contains(i)) return;
    setState(() => buka.add(i));
    if (buka.length < 2) return;
    langkah++;
    final r = ronde;
    final sama = kartu[buka[0]] == kartu[buka[1]];
    await Future.delayed(Duration(milliseconds: sama ? 400 : 800));
    if (!mounted || r != ronde) return;
    setState(() {
      if (sama) cocok.addAll(buka);
      buka.clear();
    });
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        Text(cocok.length == 16 ? '🎉 Menang! $langkah langkah' : 'Langkah: $langkah',
            textAlign: TextAlign.center, style: _besar),
        const SizedBox(height: 12),
        GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            childAspectRatio: 0.75,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 0; i < 16; i++)
                GestureDetector(
                  onTap: () => pilih(i),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: buka.contains(i) || cocok.contains(i) ? 1.0 : 0.0),
                    duration: const Duration(milliseconds: 300),
                    builder: (_, v, __) => Transform(
                      alignment: Alignment.center,
                      // Menyempit sampai tipis di tengah, lalu membuka sisi lain.
                      transform: Matrix4.diagonal3Values((1 - 2 * v).abs(), 1, 1),
                      child: Container(
                        margin: const EdgeInsets.all(4),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            gradient: LinearGradient(
                                colors: v > 0.5
                                    ? const [Color(0xFF3A146B), surface]
                                    : const [primary, Color(0xFF7628D9)]),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: cocok.contains(i) ? accent : Colors.white24, width: 2)),
                        child: Text(v > 0.5 ? gambar[kartu[i]] : '?',
                            style: const TextStyle(fontSize: 34)),
                      ),
                    ),
                  ),
                ),
            ]),
        TextButton(onPressed: () => setState(acak), child: const Text('Main lagi')),
      ]);
}

class TangkapKoin extends StatefulWidget {
  const TangkapKoin({super.key});
  @override
  State<TangkapKoin> createState() => _TangkapState();
}

class _TangkapState extends State<TangkapKoin> with SingleTickerProviderStateMixin {
  late final Ticker ticker;
  Duration lalu = Duration.zero;
  double keranjang = 0, x = 0, y = -1;
  int skor = 0, nyawa = 3;

  @override
  void initState() {
    super.initState();
    ticker = createTicker((waktu) {
      final dt = (waktu - lalu).inMicroseconds / 1e6;
      lalu = waktu;
      setState(() {
        y += dt * (0.8 + skor * 0.04);
        if (y < 0.82) return;
        // Jarak dihitung dalam satuan Alignment (-1 sampai 1).
        if ((x - keranjang).abs() < 0.3) {
          skor++;
        } else {
          nyawa--;
          if (nyawa == 0) ticker.stop();
        }
        y = -1;
        x = Random().nextDouble() * 2 - 1;
      });
    })
      ..start();
  }

  @override
  void dispose() {
    ticker.dispose();
    super.dispose();
  }

  void ulang() {
    setState(() {
      skor = 0;
      nyawa = 3;
      y = -1;
    });
    lalu = Duration.zero;
    ticker.start();
  }

  @override
  Widget build(BuildContext context) {
    final lebar = MediaQuery.of(context).size.width;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanUpdate: (d) => setState(
          () => keranjang = (keranjang + d.delta.dx * 2.4 / lebar).clamp(-1.0, 1.0)),
      child: Stack(children: [
        Align(
            alignment: const Alignment(0, -0.95),
            child: Text('Skor $skor   ${'❤️' * nyawa}', style: _besar)),
        if (nyawa > 0) ...[
          Align(alignment: Alignment(x, y), child: const Text('🪙', style: TextStyle(fontSize: 44))),
          Align(
              alignment: Alignment(keranjang, 0.9),
              child: const Text('🧺', style: TextStyle(fontSize: 64))),
          const Align(alignment: Alignment(0, 0.99), child: Text('Geser untuk bergerak')),
        ] else
          Center(
              child: FilledButton(onPressed: ulang, child: const Text('Game over, main lagi'))),
      ]),
    );
  }
}
