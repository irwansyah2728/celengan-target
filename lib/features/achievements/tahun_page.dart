import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../models/target_model.dart';

/// Buat target dengan batas akhir 2027 dan hitung cicilan per minggu.
class ResolusiPage extends StatefulWidget {
  const ResolusiPage({super.key, required this.onTambah});
  final void Function(Target) onTambah;
  @override
  State<ResolusiPage> createState() => _ResolusiState();
}

class _ResolusiState extends State<ResolusiPage> {
  String nama = '';
  int nominal = 0;

  @override
  Widget build(BuildContext context) {
    final awal = DateTime(2027);
    final mulai = DateTime.now().isAfter(awal) ? DateTime.now() : awal;
    final minggu = max(1, (DateTime(2027, 12, 31).difference(mulai).inDays / 7).ceil());
    return Scaffold(
      appBar: AppBar(title: const Text('Resolusi 2027')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        const Text('🎯', textAlign: TextAlign.center, style: TextStyle(fontSize: 70)),
        TextField(
            decoration: const InputDecoration(labelText: 'Mau beli apa di 2027?'),
            onChanged: (v) => setState(() => nama = v.trim())),
        const SizedBox(height: 16),
        TextField(
            decoration: const InputDecoration(labelText: 'Harganya (Rp)'),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (v) => setState(() => nominal = int.tryParse(v) ?? 0)),
        const SizedBox(height: 20),
        if (nominal > 0)
          Text('Tabung ${rupiah((nominal / minggu).ceil())} per minggu\nselama $minggu minggu',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, color: gold)),
        const SizedBox(height: 20),
        FilledButton(
            onPressed: nama.isEmpty || nominal <= 0
                ? null
                : () {
                    widget.onTambah(Target(
                        nama: nama, nominal: nominal, deadline: DateTime(2027, 12, 31)));
                    Navigator.pop(context);
                  },
            child: const Text('Jadikan target')),
      ]),
    );
  }
}

/// Ringkasan 2026 yang bisa dibagikan sebagai story.
class KilasPage extends StatefulWidget {
  const KilasPage(this.list, {super.key});
  final List<Target> list;
  @override
  State<KilasPage> createState() => _KilasState();
}

class _KilasState extends State<KilasPage> {
  final kunci = GlobalKey();

  Future<void> bagikan() async {
    try {
      final batas = kunci.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final gambar = await batas.toImage(pixelRatio: 3);
      final data = await gambar.toByteData(format: ui.ImageByteFormat.png);
      final file = File('${(await getTemporaryDirectory()).path}/kilas2026.png');
      await file.writeAsBytes(data!.buffer.asUint8List());
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Gagal membagikan')));
      }
    }
  }

  Widget baris(String label, String nilai) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Column(children: [
          Text(label,
              textScaler: TextScaler.noScaling,
              style: const TextStyle(fontSize: 13, color: Colors.white70)),
          Text(nilai,
              textScaler: TextScaler.noScaling,
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: gold)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final setoran = widget.list
        .expand((t) => t.trx)
        .where((x) => x.jumlah > 0 && x.waktu.year == 2026)
        .toList();
    final total = setoran.fold(0, (a, x) => a + x.jumlah);
    final terbesar = setoran.fold(0, (a, x) => max(a, x.jumlah));
    final perHari = List.filled(7, 0);
    for (final x in setoran) {
      perHari[x.waktu.weekday - 1]++;
    }
    const hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    final rajin = setoran.isEmpty ? '-' : hari[perHari.indexOf(perHari.reduce(max))];
    return Scaffold(
      appBar: AppBar(title: const Text('Kilas Balik 2026')),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Center(
                child: FittedBox(
                  child: RepaintBoundary(
                    key: kunci,
                    child: Container(
                      width: 360,
                      height: 640,
                      decoration: const BoxDecoration(
                          gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFF2A0845), Color(0xFF6A11CB), Color(0xFF020B2D)])),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const Text('🎆 💀 🎆', style: TextStyle(fontSize: 40)),
                        const Text('TABUNGANKU 2026',
                            textScaler: TextScaler.noScaling,
                            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 18),
                        baris('Total disetor', uang(total)),
                        baris('Jumlah setoran', '${setoran.length} kali'),
                        baris('Setoran terbesar', uang(terbesar)),
                        baris('Hari paling rajin', rajin),
                        baris('Target tercapai',
                            '${widget.list.where((t) => t.sisa == 0).length}'),
                        const SizedBox(height: 24),
                        const Text('Sampai jumpa di 2027 ✨\nCelengan Target',
                            textAlign: TextAlign.center),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: FilledButton.icon(
                onPressed: bagikan,
                icon: const Icon(Icons.share),
                label: const Text('Bagikan ke Story')),
          ),
        ]),
      ),
    );
  }
}
