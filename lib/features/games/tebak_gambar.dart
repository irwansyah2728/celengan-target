import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';

const _sulit = '''
🧼🧠 CUCI OTAK;🪨❤️ HATI BATU;🪨🗣️ KERAS KEPALA;🐘🗣️ BESAR KEPALA;📏✋ PANJANG TANGAN
🪶✋ RINGAN TANGAN;🪑💚 MEJA HIJAU;🦶5️⃣ KAKI LIMA;🌀🛌 GULUNG TIKAR;⬆️🍃 NAIK DAUN
🌳👪 POHON KELUARGA;🦶✋ KAKI TANGAN
''';

const batasSalah = 3;

const _soal = '''
👁️🦶 MATA KAKI;☀️🌻 BUNGA MATAHARI;🏠🤒 RUMAH SAKIT;🚃🔥 KERETA API;💧👁️ AIR MATA
🌙🍯 BULAN MADU;🍎❤️ BUAH HATI;🐐⬛ KAMBING HITAM;👶🔑 ANAK KUNCI;✋➡️ TANGAN KANAN
📖✍️ BUKU TULIS;🐟🔥 IKAN BAKAR;🍚🍳 NASI GORENG;🌴🥥 POHON KELAPA;🧥🌧️ JAS HUJAN
🪟👁️ KACA MATA;👟⚽ SEPATU BOLA;🚪😴 KAMAR TIDUR;🚪🛁 KAMAR MANDI;❤️🐒 CINTA MONYET
⚽💡 BOLA LAMPU;🍃👂 DAUN TELINGA;🍃🚪 DAUN PINTU;🚢🌊 KAPAL LAUT;🚢🕊️ KAPAL TERBANG
🐎🌊 KUDA LAUT;🌸🔥 KEMBANG API;👁️💧 MATA AIR;⏰✋ JAM TANGAN;⭐🌊 BINTANG LAUT
🐍🪜 ULAR TANGGA;🐜📚 KUTU BUKU;🏠🍽️ RUMAH MAKAN;🚲⚙️ SEPEDA MOTOR;🐀🏢 TIKUS KANTOR
👶🐔 ANAK AYAM;🍞🔥 ROTI BAKAR;🍽️🪑 MEJA MAKAN
''';

class TebakGambar extends StatefulWidget {
  const TebakGambar({super.key});
  @override
  State<TebakGambar> createState() => _TebakState();
}

class _TebakState extends State<TebakGambar> {
  // Tiap tiga soal mudah diselingi satu soal sulit.
  final soal = () {
    final mudah = _soal.trim().split(RegExp(r'[;\n]'));
    final sulit = _sulit.trim().split(RegExp(r'[;\n]'));
    return [
      for (var i = 0; i < mudah.length; i++) ...[
        mudah[i],
        if (i % 3 == 2 && i ~/ 3 < sulit.length) sulit[i ~/ 3],
      ]
    ];
  }();
  int salah = 0;
  bool get susah => _sulit.contains(jawaban);
  int level = 0;
  String gambar = '', jawaban = '';
  List<String> huruf = [];
  final dipilih = <int>[];
  bool? benar;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      salah = p.getInt('salah_gambar') ?? 0;
      muat(p.getInt('lvl_gambar') ?? 0);
    });
  }

  void muat(int n) => setState(() {
        level = n;
        final s = soal[n % soal.length];
        final i = s.indexOf(' ');
        gambar = s.substring(0, i);
        jawaban = s.substring(i + 1);
        final r = Random();
        huruf = jawaban.replaceAll(' ', '').split('')
          ..addAll(List.generate(susah ? 7 : 3, (_) => String.fromCharCode(65 + r.nextInt(26))))
          ..shuffle();
        dipilih.clear();
        benar = null;
      });

  Future<void> pilih(int i) async {
    final butuh = jawaban.replaceAll(' ', '').length;
    if (dipilih.contains(i) || dipilih.length >= butuh) return;
    setState(() => dipilih.add(i));
    if (dipilih.length < butuh) return;
    final ok = dipilih.map((x) => huruf[x]).join() == jawaban.replaceAll(' ', '');
    setState(() => benar = ok);
    final p = await SharedPreferences.getInstance();
    if (ok) {
      await p.setInt('lvl_gambar', level + 1);
      return;
    }
    salah++;
    final kalah = salah >= batasSalah;
    if (kalah) {
      salah = 0;
      await p.setInt('lvl_gambar', 0);
    }
    await p.setInt('salah_gambar', salah);
    if (!mounted) return;
    if (!kalah) {
      await Future.delayed(const Duration(milliseconds: 700));
      if (mounted) {
        setState(() {
          dipilih.clear();
          benar = null;
        });
      }
      return;
    }
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (c) => AlertDialog(
        title: const Text('💀 Kesempatan habis'),
        content: const Text('Kembali ke level 1.'),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(c), child: const Text('Ulang')),
        ],
      ),
    );
    if (mounted) muat(0);
  }

  Widget kotak(String t, Color warna, VoidCallback? aksi) => GestureDetector(
        onTap: aksi,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 38,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: warna, borderRadius: BorderRadius.circular(10)),
          child: Text(t, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    if (jawaban.isEmpty) return const Center(child: CircularProgressIndicator());
    var k = 0;
    final warna = benar == null ? surface : benar! ? Colors.green : Colors.red;
    return ListView(padding: const EdgeInsets.all(20), children: [
      Text('LEVEL ${level + 1}',
          textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, color: gold)),
      Text('${susah ? '🔥 SULIT' : '🙂 MUDAH'}   ${'❤️' * (batasSalah - salah)}',
          textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
      Container(
        margin: const EdgeInsets.symmetric(vertical: 24),
        padding: const EdgeInsets.symmetric(vertical: 40),
        decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: primary, width: 2)),
        child: Text(gambar, textAlign: TextAlign.center, style: const TextStyle(fontSize: 70)),
      ),
      for (final kata in jawaban.split(' '))
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Wrap(alignment: WrapAlignment.center, spacing: 5, runSpacing: 5, children: [
            for (var j = 0; j < kata.length; j++)
              () {
                final n = k++;
                final isi = n < dipilih.length;
                return kotak(isi ? huruf[dipilih[n]] : '', warna,
                    isi && benar != true
                        ? () => setState(() {
                              dipilih.removeAt(n);
                              benar = null;
                            })
                        : null);
              }(),
          ]),
        ),
      const SizedBox(height: 20),
      if (benar == true)
        FilledButton(onPressed: () => muat(level + 1), child: const Text('Level berikutnya'))
      else
        Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 8, children: [
          for (var i = 0; i < huruf.length; i++)
            dipilih.contains(i)
                ? const SizedBox(width: 38, height: 44)
                : kotak(huruf[i], const Color(0xFF7628D9), () => pilih(i)),
        ]),
    ]);
  }
}
