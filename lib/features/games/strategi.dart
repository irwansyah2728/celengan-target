import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/ikon_neon.dart';

// Negara khayalan: bendera, nama, pasukan (HP), serangan, hadiah emas.
const _musuh = [
  ('🏴', 'Desa Perompak', 40, 6, 300),
  ('🐺', 'Kerajaan Serigala', 90, 13, 600),
  ('🦂', 'Gurun Kalajengking', 170, 26, 900),
  ('🦅', 'Kekaisaran Elang', 300, 48, 1500),
  ('🐉', 'Naga Hitam', 500, 85, 3000),
];

class PerangStrategi extends StatefulWidget {
  const PerangStrategi({super.key});
  @override
  State<PerangStrategi> createState() => _PerangState();
}

class _PerangState extends State<PerangStrategi> {
  Map<String, int> d = {};
  String berita = 'Kalahkan 5 musuh untuk menguasai benua!';

  static const _awal = {
    'emas': 500, 'tentara': 40, 'senjata': 1, 'benteng': 1,
    'tambang': 1, 'hari': 1, 'musuh': 0,
  };

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      final s = p.getString('war_v2');
      if (!mounted) return;
      setState(() => d = s == null ? {..._awal} : Map<String, int>.from(jsonDecode(s)));
    });
  }

  Future<void> simpan() async {
    final p = await SharedPreferences.getInstance();
    await p.setString('war_v2', jsonEncode(d));
  }

  int get pasukan => d['tentara']! + d['benteng']! * 20;
  int get serang => (d['tentara']! * (1 + d['senjata']! * 0.3) * 0.18 + 3).round();
  int get pendapatan => 150 + d['tambang']! * 80;

  void beli(int harga, String kunci, int tambah, String kabar) {
    if (d['emas']! < harga) {
      setState(() => berita = 'Emas kurang. Tekan "Hari berikutnya".');
      return;
    }
    setState(() {
      d['emas'] = d['emas']! - harga;
      d[kunci] = d[kunci]! + tambah;
      berita = kabar;
    });
    simpan();
  }

  void lanjutHari() {
    setState(() {
      d['hari'] = d['hari']! + 1;
      d['emas'] = d['emas']! + pendapatan;
      berita = 'Hari ${d['hari']}: tambang menghasilkan $pendapatan emas.';
      if (d['hari']! % 6 == 0 && d['benteng']! < d['musuh']! + 2) {
        final curi = d['emas']! ~/ 5;
        d['emas'] = d['emas']! - curi;
        berita = '⚠️ Musuh menyerbu! $curi emas dicuri. Perkuat benteng.';
      }
    });
    simpan();
  }

  Future<void> serbu() async {
    final i = d['musuh']!;
    final m = _musuh[i];
    final menang = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _Tempur(pasukan, serang, i),
    );
    if (menang == null || !mounted) return;
    setState(() {
      if (menang) {
        d['musuh'] = i + 1;
        d['emas'] = d['emas']! + m.$5;
        d['tentara'] = max(10, (d['tentara']! * 0.85).round());
        berita = '🏆 ${m.$2} takluk! Rampasan ${m.$5} emas.';
      } else {
        d['tentara'] = max(10, d['tentara']! ~/ 2);
        berita = '💀 Kalah. Separuh tentara gugur. Tambah kekuatan dulu.';
      }
    });
    simpan();
  }

  Widget angka(String label, String nilai) => Expanded(
        child: Column(children: [
          Text(nilai, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.white70)),
        ]),
      );

  Widget aksi(IconData ikon, int warna, String judul, String isi, VoidCallback tekan) => Card(
        child: ListTile(
          leading: IkonNeon(ikon, warna),
          title: Text(judul),
          subtitle: Text(isi),
          onTap: tekan,
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Perang Benua'), actions: [
        IconButton(
            icon: const Icon(Icons.restart_alt),
            onPressed: () async {
              final ya = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(title: const Text('Mulai dari awal?'), actions: [
                  TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
                  TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Ya')),
                ]),
              );
              if (ya != true || !mounted) return;
              setState(() {
                d = {..._awal};
                berita = 'Perang baru dimulai.';
              });
              simpan();
            }),
      ]),
      body: d.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(16), children: isi()),
    );
  }

  List<Widget> isi() {
    final i = d['musuh']!;
    if (i >= _musuh.length) {
      return const [
        SizedBox(height: 80),
        Text('👑', textAlign: TextAlign.center, style: TextStyle(fontSize: 110)),
        Text('KAMU PENGUASA BENUA!',
            textAlign: TextAlign.center, style: TextStyle(fontSize: 24, color: gold)),
        Text('Tekan ikon ulang di atas untuk main lagi.', textAlign: TextAlign.center),
      ];
    }
    final m = _musuh[i];
    final peluang = (pasukan * serang) / (m.$3 * m.$4);
    return [
      // Peta jalan: lima musuh berurutan.
      Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
        for (var j = 0; j < _musuh.length; j++)
          Opacity(
            opacity: j <= i ? 1 : 0.3,
            child: Column(children: [
              Text(_musuh[j].$1, style: TextStyle(fontSize: j == i ? 40 : 28)),
              Icon(j < i ? Icons.check_circle : j == i ? Icons.gps_fixed : Icons.lock,
                  size: 16, color: j < i ? accent : gold),
            ]),
          ),
      ]),
      const SizedBox(height: 12),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(children: [
            Text('TUJUAN: taklukkan ${m.$2}', style: const TextStyle(fontSize: 18, color: gold)),
            Text('Musuh: pasukan ${m.$3} • serangan ${m.$4}'),
            Text('Kamu: pasukan $pasukan • serangan $serang',
                style: const TextStyle(color: accent)),
            const SizedBox(height: 8),
            Text(peluang >= 1.3 ? '🟢 Peluang menang besar' : peluang >= 0.8
                ? '🟡 Pertarungan seimbang'
                : '🔴 Terlalu kuat, perkuat dulu'),
            const SizedBox(height: 8),
            FilledButton.icon(
                onPressed: serbu,
                icon: const Icon(Icons.flash_on),
                label: const Text('SERANG SEKARANG')),
          ]),
        ),
      ),
      Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            angka('Hari', '${d['hari']}'),
            angka('🪙 Emas', '${d['emas']}'),
            angka('Tentara', '${d['tentara']}'),
          ]),
        ),
      ),
      Text(berita, textAlign: TextAlign.center),
      const SizedBox(height: 10),
      aksi(Icons.groups, 1, 'Rekrut 10 tentara', '100 emas',
          () => beli(100, 'tentara', 10, '10 tentara baru bergabung.')),
      aksi(Icons.construction, 3, 'Asah senjata (Lv ${d['senjata']})',
          '${d['senjata']! * 200} emas • serangan naik',
          () => beli(d['senjata']! * 200, 'senjata', 1, 'Senjata makin tajam.')),
      aksi(Icons.fort, 0, 'Bangun benteng (Lv ${d['benteng']})',
          '${d['benteng']! * 180} emas • pasukan +20, tahan serbuan',
          () => beli(d['benteng']! * 180, 'benteng', 1, 'Benteng makin kokoh.')),
      aksi(Icons.diamond, 2, 'Tambang emas (Lv ${d['tambang']})',
          '${d['tambang']! * 250} emas • pemasukan naik',
          () => beli(d['tambang']! * 250, 'tambang', 1, 'Tambang diperluas.')),
      FilledButton.tonalIcon(
          onPressed: lanjutHari,
          icon: const Icon(Icons.wb_sunny),
          label: Text('Hari berikutnya (+$pendapatan emas)')),
    ];
  }
}

/// Animasi pertempuran; mengembalikan true kalau menang.
class _Tempur extends StatefulWidget {
  const _Tempur(this.pasukan, this.serang, this.level);
  final int pasukan, serang, level;
  @override
  State<_Tempur> createState() => _TempurState();
}

class _TempurState extends State<_Tempur> {
  late double kita = widget.pasukan.toDouble();
  late double lawan = _musuh[widget.level].$3.toDouble();
  int ronde = 0;
  Timer? timer;

  bool get selesai => kita <= 0 || lawan <= 0;

  @override
  void initState() {
    super.initState();
    final r = Random();
    timer = Timer.periodic(const Duration(milliseconds: 650), (t) {
      setState(() {
        ronde++;
        lawan -= widget.serang * (0.8 + r.nextDouble() * 0.4);
        if (lawan > 0) kita -= _musuh[widget.level].$4 * (0.8 + r.nextDouble() * 0.4);
      });
      if (selesai) t.cancel();
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Widget pihak(String lambang, String nama, double sisa, int penuh, double arah) =>
      Column(children: [
        AnimatedSlide(
          duration: const Duration(milliseconds: 200),
          offset: Offset(!selesai && ronde.isOdd ? arah : 0, 0),
          child: Text(lambang, style: const TextStyle(fontSize: 56)),
        ),
        Text(nama),
        TweenAnimationBuilder<double>(
          tween: Tween(end: (sisa / penuh).clamp(0.0, 1.0)),
          duration: const Duration(milliseconds: 400),
          builder: (_, v, __) => LinearProgressIndicator(
              value: v, minHeight: 12, color: v > 0.35 ? accent : Colors.red),
        ),
      ]);

  @override
  Widget build(BuildContext context) {
    final m = _musuh[widget.level];
    return PopScope(
      canPop: false,
      child: AlertDialog(
        title: Text(selesai ? (lawan <= 0 ? '🏆 MENANG!' : '💀 KALAH') : '⚔️ Ronde $ronde'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          pihak('🏰', 'Kamu', kita, widget.pasukan, 0.2),
          Text(selesai ? '' : '💥', style: const TextStyle(fontSize: 34)),
          pihak(m.$1, m.$2, lawan, m.$3, -0.2),
        ]),
        actions: [
          if (selesai)
            FilledButton(
                onPressed: () => Navigator.pop(context, lawan <= 0),
                child: const Text('Lanjut')),
        ],
      ),
    );
  }
}
