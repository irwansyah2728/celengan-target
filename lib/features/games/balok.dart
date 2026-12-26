import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/setelan.dart';
import '../../core/theme/app_theme.dart';

// Tiap bentuk: baris dipisah koma, 1 = balok.
const _bentuk = [
  '1', '11', '1,1', '111', '1,1,1', '1111', '1,1,1,1', '11,11', '111,111,111',
  '10,11', '01,11', '11,10', '11,01', '111,010', '100,100,111', '110,011', '011,110',
];
const _warna = [primary, accent, gold, Color(0xFFFF4D8D), Color(0xFF1FA2FF)];

class _Balok {
  _Balok(String s, this.warna)
      : lebar = s.split(',').first.length,
        tinggi = s.split(',').length,
        sel = [
          for (final (y, baris) in s.split(',').indexed)
            for (var x = 0; x < baris.length; x++)
              if (baris[x] == '1') Point(x, y)
        ];
  final int warna, lebar, tinggi;
  final List<Point<int>> sel;
}

class BalokMeledak extends StatefulWidget {
  const BalokMeledak({super.key});
  @override
  State<BalokMeledak> createState() => _BalokState();
}

class _BalokState extends State<BalokMeledak> {
  final papan = List<int>.filled(64, -1);
  final kunciPapan = GlobalKey();
  List<_Balok?> stok = [];
  Point<int>? bayang;
  _Balok? dibawa;
  int skor = 0, rekor = 0;
  bool habis = false;

  @override
  void initState() {
    super.initState();
    isiStok();
    SharedPreferences.getInstance().then((p) {
      if (mounted) setState(() => rekor = p.getInt('best_balok') ?? 0);
    });
  }

  void isiStok() {
    final r = Random();
    stok = List.generate(
        3, (_) => _Balok(_bentuk[r.nextInt(_bentuk.length)], r.nextInt(_warna.length)));
  }

  bool muat(_Balok b, int x, int y) => b.sel.every((s) {
        final cx = x + s.x, cy = y + s.y;
        return cx >= 0 && cx < 8 && cy >= 0 && cy < 8 && papan[cy * 8 + cx] < 0;
      });

  void taruh(int i, Point<int> p) {
    final b = stok[i]!;
    if (!muat(b, p.x, p.y)) return;
    for (final s in b.sel) {
      papan[(p.y + s.y) * 8 + p.x + s.x] = b.warna;
    }
    skor += b.sel.length;
    stok[i] = null;
    final penuh = <int>{};
    var garis = 0;
    for (var a = 0; a < 8; a++) {
      final baris = List.generate(8, (j) => a * 8 + j);
      final kolom = List.generate(8, (j) => j * 8 + a);
      for (final g in [baris, kolom]) {
        if (g.every((c) => papan[c] >= 0)) {
          penuh.addAll(g);
          garis++;
        }
      }
    }
    for (final c in penuh) {
      papan[c] = -1;
    }
    if (garis > 0) {
      skor += garis * garis * 10;
      if (Setelan.getar) HapticFeedback.heavyImpact();
    }
    if (stok.every((x) => x == null)) isiStok();
    habis = !stok.whereType<_Balok>().any(
        (b) => List.generate(64, (c) => c).any((c) => muat(b, c % 8, c ~/ 8)));
    if (skor > rekor) {
      rekor = skor;
      SharedPreferences.getInstance().then((p) => p.setInt('best_balok', rekor));
    }
  }

  Point<int> posisi(Offset global, double sel) {
    final box = kunciPapan.currentContext!.findRenderObject() as RenderBox;
    final o = box.globalToLocal(global);
    return Point((o.dx / sel).round(), (o.dy / sel).round());
  }

  Widget ubin(Color warna, double sisi) => AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        width: sisi,
        height: sisi,
        padding: const EdgeInsets.all(1.5),
        child: DecoratedBox(
            decoration: BoxDecoration(color: warna, borderRadius: BorderRadius.circular(5))),
      );

  Widget bentuk(_Balok b, double sel) => SizedBox(
        width: b.lebar * sel,
        height: b.tinggi * sel,
        child: Stack(children: [
          for (final s in b.sel)
            Positioned(left: s.x * sel, top: s.y * sel, child: ubin(_warna[b.warna], sel)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final sel = min(MediaQuery.of(context).size.width - 32, 360.0) / 8;
    final bayangan = <int>{
      if (bayang != null && dibawa != null && muat(dibawa!, bayang!.x, bayang!.y))
        for (final s in dibawa!.sel) (bayang!.y + s.y) * 8 + bayang!.x + s.x
    };
    // DragTarget membungkus seluruh layar agar baris bawah tetap terjangkau.
    return DragTarget<int>(
      onMove: (d) => setState(() {
        dibawa = stok[d.data];
        bayang = posisi(d.offset, sel);
      }),
      onAcceptWithDetails: (d) => setState(() {
        taruh(d.data, posisi(d.offset, sel));
        bayang = null;
      }),
      builder: (_, __, ___) => Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text('$skor', style: const TextStyle(fontSize: 46, color: gold)),
        Text('Rekor $rekor'),
        const SizedBox(height: 12),
        SizedBox(
          key: kunciPapan,
          width: sel * 8,
          height: sel * 8,
          child: Wrap(children: [
            for (var c = 0; c < 64; c++)
              ubin(
                  papan[c] >= 0
                      ? _warna[papan[c]]
                      : bayangan.contains(c) ? Colors.white30 : surface,
                  sel),
          ]),
        ),
        const SizedBox(height: 24),
        if (habis)
          FilledButton(
              onPressed: () => setState(() {
                    papan.fillRange(0, 64, -1);
                    skor = 0;
                    habis = false;
                    isiStok();
                  }),
              child: const Text('Tidak muat lagi. Main ulang'))
        else
          SizedBox(
            height: 110,
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
              for (var i = 0; i < 3; i++)
                SizedBox(
                  width: 100,
                  child: stok[i] == null
                      ? null
                      : Center(
                          child: Draggable<int>(
                            data: i,
                            // Balok melayang di atas jari supaya kelihatan.
                            dragAnchorStrategy: (_, __, ___) => Offset(
                                stok[i]!.lebar * sel / 2, stok[i]!.tinggi * sel + 50),
                            feedback: bentuk(stok[i]!, sel),
                            childWhenDragging: const SizedBox(),
                            onDragEnd: (_) => setState(() => bayang = null),
                            child: bentuk(stok[i]!, 18),
                          ),
                        ),
                ),
            ]),
          ),
      ]),
    );
  }
}
