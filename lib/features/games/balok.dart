import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/setelan.dart';
import '../../core/theme/app_theme.dart';

const _lebar = 10, _tinggi = 16;
const _bentuk = ['1111', '11,11', '010,111', '100,111', '001,111', '110,011', '011,110'];
const _warna = [accent, gold, primary, Color(0xFF1FA2FF), Color(0xFFFF9F1C), Color(0xFFFF4D8D), Colors.green];

class BalokMeledak extends StatefulWidget {
  const BalokMeledak({super.key});
  @override
  State<BalokMeledak> createState() => _BalokState();
}

class _BalokState extends State<BalokMeledak> with WidgetsBindingObserver {
  final papan = List<int>.filled(_lebar * _tinggi, -1);
  List<Point<int>> balok = [], berikut = [];
  int warna = 0, warnaBerikut = 0, x = 3, y = 0, skor = 0, baris = 0, rekor = 0;
  bool habis = false, jeda = false;
  double geser = 0;
  Timer? timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ulang();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => rekor = p.getInt('best_jatuh') ?? 0);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s != AppLifecycleState.resumed && mounted) setState(() => jeda = true);
  }

  List<Point<int>> buat(int i) => [
        for (final (b, isi) in _bentuk[i].split(',').indexed)
          for (var k = 0; k < isi.length; k++)
            if (isi[k] == '1') Point(k, b)
      ];

  void acakBerikut() {
    warnaBerikut = Random().nextInt(_bentuk.length);
    berikut = buat(warnaBerikut);
  }

  void ulang() {
    papan.fillRange(0, papan.length, -1);
    skor = baris = 0;
    habis = jeda = false;
    acakBerikut();
    munculkan();
    jalankan();
  }

  // Makin banyak baris, makin cepat.
  void jalankan() {
    timer?.cancel();
    timer = Timer.periodic(Duration(milliseconds: max(150, 700 - baris * 20)), (_) {
      if (!jeda && !habis) setState(turun);
    });
  }

  bool muat(List<Point<int>> b, int px, int py) => b.every((s) {
        final cx = px + s.x, cy = py + s.y;
        return cx >= 0 && cx < _lebar && cy < _tinggi && papan[cy * _lebar + cx] < 0;
      });

  void munculkan() {
    balok = berikut;
    warna = warnaBerikut;
    acakBerikut();
    x = 3;
    y = 0;
    if (!muat(balok, x, y)) habis = true;
  }

  bool turun() {
    if (muat(balok, x, y + 1)) {
      y++;
      return true;
    }
    for (final s in balok) {
      papan[(y + s.y) * _lebar + x + s.x] = warna;
    }
    var hilang = 0;
    for (var r = 0; r < _tinggi; r++) {
      final a = r * _lebar;
      if (papan.sublist(a, a + _lebar).every((c) => c >= 0)) {
        papan.setRange(_lebar, a + _lebar, papan.sublist(0, a));
        papan.fillRange(0, _lebar, -1);
        hilang++;
      }
    }
    if (hilang > 0) {
      baris += hilang;
      skor += hilang * hilang * 100;
      if (Setelan.getar) HapticFeedback.heavyImpact();
      jalankan();
    }
    skor += 4;
    if (skor > rekor) {
      rekor = skor;
      SharedPreferences.getInstance().then((p) => p.setInt('best_jatuh', rekor));
    }
    munculkan();
    return false;
  }

  bool get main => !habis && !jeda;

  void pindah(int d) {
    if (main && muat(balok, x + d, y)) setState(() => x += d);
  }

  void putar() {
    if (!main) return;
    final h = balok.map((s) => s.y).reduce(max) + 1;
    final baru = [for (final s in balok) Point(h - 1 - s.y, s.x)];
    for (final d in const [0, -1, 1, -2, 2, -3]) {
      if (muat(baru, x + d, y)) {
        setState(() {
          balok = baru;
          x += d;
        });
        return;
      }
    }
  }

  void jatuhkan() {
    if (!main) return;
    setState(() {
      while (turun()) {}
    });
  }

  Widget tombol(IconData ikon, VoidCallback aksi) => Expanded(
        child: Padding(
          padding: const EdgeInsets.all(5),
          child: FilledButton(
            style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(68), padding: EdgeInsets.zero),
            onPressed: aksi,
            child: Icon(ikon, size: 38),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final aktif = {
      if (!habis)
        for (final s in balok) (y + s.y) * _lebar + x + s.x
    };
    var dasar = y;
    while (!habis && muat(balok, x, dasar + 1)) {
      dasar++;
    }
    final bayang = {for (final s in balok) (dasar + s.y) * _lebar + x + s.x};
    return Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        Text('Skor $skor', style: const TextStyle(fontSize: 22, color: gold)),
        Text('Rekor $rekor'),
        IconButton(
            icon: Icon(jeda ? Icons.play_arrow : Icons.pause),
            onPressed: () => setState(() => jeda = !jeda)),
      ]),
      Expanded(
        child: Center(
          child: AspectRatio(
            aspectRatio: _lebar / _tinggi,
            child: GestureDetector(
              onTap: putar,
              onHorizontalDragUpdate: (d) {
                geser += d.delta.dx;
                if (geser.abs() > 24) {
                  pindah(geser > 0 ? 1 : -1);
                  geser = 0;
                }
              },
              child: Stack(fit: StackFit.expand, children: [
                GridView.count(
                  crossAxisCount: _lebar,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  children: [
                    for (var c = 0; c < papan.length; c++)
                      Container(
                        margin: const EdgeInsets.all(1),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(4),
                            color: aktif.contains(c)
                                ? _warna[warna]
                                : papan[c] >= 0
                                    ? _warna[papan[c]]
                                    : !habis && bayang.contains(c) ? Colors.white24 : surface),
                      ),
                  ],
                ),
                if (habis || jeda)
                  ColoredBox(
                    color: Colors.black87,
                    child: Center(
                      child: FilledButton(
                          onPressed: () => setState(() {
                                if (habis) {
                                  ulang();
                                } else {
                                  jeda = false;
                                }
                              }),
                          child: Text(habis ? 'Game over. Main lagi' : 'Lanjutkan')),
                    ),
                  ),
              ]),
            ),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(8),
        child: Row(children: [
          tombol(Icons.arrow_left, () => pindah(-1)),
          tombol(Icons.rotate_right, putar),
          tombol(Icons.arrow_right, () => pindah(1)),
          tombol(Icons.keyboard_double_arrow_down, jatuhkan),
        ]),
      ),
    ]);
  }
}
