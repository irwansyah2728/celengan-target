import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../core/theme/app_theme.dart';

const _besar = TextStyle(fontSize: 22, fontWeight: FontWeight.bold);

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
