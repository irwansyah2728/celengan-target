import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';

/// 30 level: gambar berganti, ukuran 3x3 → 4x4 → 5x5, model geser dan tukar.
class Puzzle extends StatefulWidget {
  const Puzzle({super.key});
  @override
  State<Puzzle> createState() => _PuzzleState();
}

class _PuzzleState extends State<Puzzle> {
  static const gambar = ['', '🚀', '🏍️', '🐉', '🦁', '🏝️', '👑', '🦅', '🏰', '🌋'];
  int level = 0, n = 3, langkah = 0;
  List<int> kotak = [];
  int? pilih;

  bool get geserModel => level % 2 == 1;
  bool get beres => List.generate(kotak.length, (i) => kotak[i] == i).every((x) => x);

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (mounted) muat(p.getInt('lvl_puzzle') ?? 0);
    });
  }

  void muat(int l) => setState(() {
        level = l % 30;
        n = 3 + level ~/ 10;
        kotak = List.generate(n * n, (i) => i);
        final r = Random();
        if (geserModel) {
          // Langkah sah supaya selalu bisa diselesaikan.
          for (var i = 0; i < n * n * 15 || beres; i++) {
            geser(r.nextInt(n * n));
          }
        } else {
          while (beres) {
            kotak.shuffle();
          }
        }
        langkah = 0;
        pilih = null;
      });

  bool geser(int i) {
    final k = kotak.indexOf(n * n - 1);
    if ((i ~/ n - k ~/ n).abs() + (i % n - k % n).abs() != 1) return false;
    kotak[k] = kotak[i];
    kotak[i] = n * n - 1;
    return true;
  }

  Future<void> ketuk(int i) async {
    if (beres) return;
    setState(() {
      if (geserModel) {
        if (geser(i)) langkah++;
      } else if (pilih == null) {
        pilih = i;
      } else {
        if (pilih != i) {
          final t = kotak[i];
          kotak[i] = kotak[pilih!];
          kotak[pilih!] = t;
          langkah++;
        }
        pilih = null;
      }
    });
    if (beres) {
      final p = await SharedPreferences.getInstance();
      await p.setInt('lvl_puzzle', level + 1);
    }
  }

  Widget utuh() {
    final e = gambar[level % gambar.length];
    if (e.isEmpty) return Image.asset('assets/images/logo.png', width: 300, height: 300);
    return Container(
      width: 300,
      height: 300,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFF4D8D), Color(0xFF1C5FD0), Color(0xFF1FA2FF)])),
      child: Text(e, style: const TextStyle(fontSize: 190)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (kotak.isEmpty) return const Center(child: CircularProgressIndicator());
    final sisi = min(MediaQuery.of(context).size.width - 32, 360.0);
    final p = sisi / n;
    return ListView(padding: const EdgeInsets.all(16), children: [
      Text('LEVEL ${level + 1}  •  ${n}x$n  •  ${geserModel ? 'Geser' : 'Tukar'}',
          textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, color: gold)),
      Text(beres ? '🎉 Selesai! $langkah langkah' : 'Langkah: $langkah',
          textAlign: TextAlign.center),
      const SizedBox(height: 12),
      Center(child: SizedBox(width: 90, height: 90, child: FittedBox(child: utuh()))),
      const SizedBox(height: 12),
      Center(
        child: SizedBox(
          width: sisi,
          height: sisi,
          child: Stack(children: [
            for (var v = 0; v < n * n; v++)
              if (!geserModel || v != n * n - 1 || beres)
                AnimatedPositioned(
                  key: ValueKey('$level-$v'),
                  duration: const Duration(milliseconds: 200),
                  left: kotak.indexOf(v) % n * p,
                  top: kotak.indexOf(v) ~/ n * p,
                  width: p,
                  height: p,
                  child: GestureDetector(
                    onTap: () => ketuk(kotak.indexOf(v)),
                    child: Container(
                      padding: EdgeInsets.all(beres ? 0 : 2),
                      color: pilih == kotak.indexOf(v) ? accent : Colors.transparent,
                      child: FittedBox(
                        fit: BoxFit.fill,
                        child: ClipRect(
                          child: Align(
                            alignment: Alignment(
                                (v % n) * 2 / (n - 1) - 1, (v ~/ n) * 2 / (n - 1) - 1),
                            widthFactor: 1 / n,
                            heightFactor: 1 / n,
                            child: utuh(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
          ]),
        ),
      ),
      const SizedBox(height: 16),
      FilledButton(
          onPressed: () => muat(beres ? level + 1 : level),
          child: Text(beres ? 'Level berikutnya' : 'Acak ulang')),
    ]);
  }
}
