import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../models/target_model.dart';
import '../../shared/widgets/ikon_neon.dart';
import 'riwayat_page.dart';

class StatisticsView extends StatefulWidget {
  const StatisticsView(this.list, {super.key});
  final List<Target> list;
  @override
  State<StatisticsView> createState() => _StatisticsViewState();
}

class _StatisticsViewState extends State<StatisticsView> {
  int hari = 7;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final batang = List<int>.filled(hari == 365 ? 12 : hari, 0);
    var setor = 0, tarik = 0;
    for (final x in widget.list.expand((t) => t.trx)) {
      final umur = DateTime.utc(now.year, now.month, now.day)
          .difference(DateTime.utc(x.waktu.year, x.waktu.month, x.waktu.day))
          .inDays;
      final mundur = hari == 365
          ? (now.year - x.waktu.year) * 12 + now.month - x.waktu.month
          : umur;
      if (mundur < 0 || mundur >= batang.length) continue;
      if (x.jumlah > 0) {
        setor += x.jumlah;
        batang[batang.length - 1 - mundur] += x.jumlah;
      } else {
        tarik -= x.jumlah;
      }
    }
    final maks = max(1, batang.reduce(max));
    Widget baris(String a, int n) => ListTile(
        title: Text(a),
        trailing: Text('${n < 0 ? '-' : ''}${uang(n.abs())}',
            style: const TextStyle(fontSize: 16, color: accent)));
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(
        child: ListTile(
          leading: const IkonNeon(Icons.receipt_long_rounded, 4),
          title: const Text('Riwayat Transaksi'),
          subtitle: const Text('Semua setor dan tarik per bulan'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => RiwayatPage(widget.list))),
        ),
      ),
      SegmentedButton<int>(
        segments: const [
          ButtonSegment(value: 7, label: Text('7 hari')),
          ButtonSegment(value: 30, label: Text('30 hari')),
          ButtonSegment(value: 365, label: Text('1 tahun')),
        ],
        selected: {hari},
        onSelectionChanged: (s) => setState(() => hari = s.first),
      ),
      const SizedBox(height: 24),
      SizedBox(
        height: 180,
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (final v in batang)
            Expanded(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: v / maks),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOutBack,
                builder: (_, h, __) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  height: (2 + 160 * h).clamp(2.0, 180.0),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [accent, primary]),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(6)),
                  ),
                ),
              ),
            ),
        ]),
      ),
      Text('Setoran tertinggi: ${uang(batang.reduce(max))}  (kanan = terbaru)'),
      baris('Total setoran', setor),
      baris('Total penarikan', tarik),
      baris('Saldo bersih', setor - tarik),
      baris('Rata-rata setoran per hari', setor ~/ hari),
    ]);
  }
}
