import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

const _besar = TextStyle(fontSize: 22);

class TebakAngka extends StatefulWidget {
  const TebakAngka({super.key});
  @override
  State<TebakAngka> createState() => _TebakState();
}

class _TebakState extends State<TebakAngka> {
  int rahasia = Random().nextInt(100) + 1, coba = 0;
  double tebak = 50;
  String hasil = 'Tebak angka 1 sampai 100';
  bool menang = false;

  @override
  Widget build(BuildContext context) =>
      Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(hasil, style: _besar),
        Text('${tebak.round()}', style: const TextStyle(fontSize: 64, color: gold)),
        Slider(
            min: 1,
            max: 100,
            divisions: 99,
            value: tebak,
            onChanged: (v) => setState(() => tebak = v)),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton(
              onPressed: () => setState(() => tebak = max(1, tebak - 1)),
              icon: const Icon(Icons.remove)),
          FilledButton(
              onPressed: () => setState(() {
                    if (menang) {
                      rahasia = Random().nextInt(100) + 1;
                      coba = 0;
                      menang = false;
                      hasil = 'Angka baru, tebak lagi';
                      return;
                    }
                    coba++;
                    final t = tebak.round();
                    menang = t == rahasia;
                    hasil = menang
                        ? 'Benar! $coba percobaan'
                        : t < rahasia ? 'Terlalu kecil' : 'Terlalu besar';
                  }),
              child: Text(menang ? 'Main lagi' : 'Tebak')),
          IconButton(
              onPressed: () => setState(() => tebak = min(100, tebak + 1)),
              icon: const Icon(Icons.add)),
        ]),
      ]);
}

class Puzzle extends StatefulWidget {
  const Puzzle({super.key});
  @override
  State<Puzzle> createState() => _PuzzleState();
}

class _PuzzleState extends State<Puzzle> {
  final kotak = [1, 2, 3, 4, 5, 6, 7, 8, 0];
  int langkah = 0;

  @override
  void initState() {
    super.initState();
    acak();
  }

  bool dekat(int a, int b) => (a ~/ 3 - b ~/ 3).abs() + (a % 3 - b % 3).abs() == 1;
  bool get beres => List.generate(8, (i) => kotak[i] == i + 1).every((x) => x);

  void geser(int i) {
    final k = kotak.indexOf(0);
    if (!dekat(i, k)) return;
    kotak[k] = kotak[i];
    kotak[i] = 0;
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
  Widget build(BuildContext context) =>
      Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(beres ? 'Selesai dalam $langkah langkah!' : 'Langkah: $langkah', style: _besar),
        Padding(
          padding: const EdgeInsets.all(24),
          child: GridView.count(crossAxisCount: 3, shrinkWrap: true, children: [
            for (var i = 0; i < 9; i++)
              kotak[i] == 0
                  ? const SizedBox()
                  : Padding(
                      padding: const EdgeInsets.all(4),
                      child: FilledButton(
                          onPressed: beres
                              ? null
                              : () => setState(() {
                                    final k = kotak.indexOf(0);
                                    if (dekat(i, k)) langkah++;
                                    geser(i);
                                  }),
                          child: Text('${kotak[i]}', style: _besar)),
                    ),
          ]),
        ),
        TextButton(onPressed: () => setState(acak), child: const Text('Acak ulang')),
      ]);
}

class Memori extends StatefulWidget {
  const Memori({super.key});
  @override
  State<Memori> createState() => _MemoriState();
}

class _MemoriState extends State<Memori> {
  static const ikon = [
    Icons.savings, Icons.star, Icons.bolt, Icons.favorite,
    Icons.flight, Icons.smartphone, Icons.two_wheeler, Icons.diamond,
  ];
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
    await Future.delayed(Duration(milliseconds: sama ? 250 : 700));
    if (!mounted || r != ronde) return;
    setState(() {
      if (sama) cocok.addAll(buka);
      buka.clear();
    });
  }

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        Text(cocok.length == 16 ? 'Menang! $langkah langkah' : 'Langkah: $langkah',
            textAlign: TextAlign.center, style: _besar),
        GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 0; i < 16; i++)
                GestureDetector(
                  onTap: () => pilih(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                        color: buka.contains(i) || cocok.contains(i) ? primary : surface,
                        borderRadius: BorderRadius.circular(14)),
                    child: Icon(buka.contains(i) || cocok.contains(i)
                        ? ikon[kartu[i]]
                        : Icons.question_mark),
                  ),
                ),
            ]),
        TextButton(onPressed: () => setState(acak), child: const Text('Main lagi')),
      ]);
}

class SusunKoin extends StatefulWidget {
  const SusunKoin({super.key});
  @override
  State<SusunKoin> createState() => _SusunState();
}

class _SusunState extends State<SusunKoin> with SingleTickerProviderStateMixin {
  late final c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))
        ..repeat(reverse: true);
  // Posisi mendatar tiap koin, dari -1 sampai 1.
  final susunan = <double>[0];
  bool kalah = false;

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  void jatuhkan() => setState(() {
        if (kalah) {
          susunan
            ..clear()
            ..add(0);
          kalah = false;
          c.repeat(reverse: true);
          return;
        }
        final x = c.value * 2 - 1;
        if ((x - susunan.last).abs() > 0.35) {
          kalah = true;
          c.stop();
        } else {
          susunan.add(x);
        }
      });

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => jatuhkan(),
        child: Column(children: [
          Text(
              kalah
                  ? 'Jatuh! Skor ${susunan.length - 1}. Ketuk untuk ulang'
                  : 'Skor ${susunan.length - 1} • ketuk untuk menjatuhkan',
              style: const TextStyle(fontSize: 18)),
          Expanded(
            child: AnimatedBuilder(
              animation: c,
              builder: (_, __) => Stack(children: [
                koin(c.value * 2 - 1, -0.8),
                for (var i = max(0, susunan.length - 10); i < susunan.length; i++)
                  koin(susunan[i], 0.9 - (i - max(0, susunan.length - 10)) * 0.13),
              ]),
            ),
          ),
        ]),
      );

  Widget koin(double x, double y) => Align(
        alignment: Alignment(x, y),
        child: Container(
          width: 80,
          height: 24,
          decoration: BoxDecoration(
              color: gold,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange, width: 2)),
        ),
      );
}
