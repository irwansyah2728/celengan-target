import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../models/target_model.dart';

const _bulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

/// Semua setor dan tarik dari seluruh target, bisa disaring per bulan.
class RiwayatPage extends StatefulWidget {
  const RiwayatPage(this.list, {super.key});
  final List<Target> list;
  @override
  State<RiwayatPage> createState() => _RiwayatState();
}

class _RiwayatState extends State<RiwayatPage> {
  // Kunci bulan = tahun * 12 + bulan - 1; null berarti semua.
  int? pilih;

  int kunci(DateTime d) => d.year * 12 + d.month - 1;
  String nama(int k) => '${_bulan[k % 12]} ${k ~/ 12}';

  @override
  Widget build(BuildContext context) {
    final semua = [
      for (final t in widget.list)
        for (final x in t.trx) (t.nama, x)
    ]..sort((a, b) => b.$2.waktu.compareTo(a.$2.waktu));
    final bulan = {for (final e in semua) kunci(e.$2.waktu)}.toList();
    final tampil = [
      for (final e in semua)
        if (pilih == null || kunci(e.$2.waktu) == pilih) e
    ];
    var setor = 0, tarik = 0;
    for (final e in tampil) {
      if (e.$2.jumlah > 0) {
        setor += e.$2.jumlah;
      } else {
        tarik -= e.$2.jumlah;
      }
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Transaksi')),
      body: Column(children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(children: [
            for (final k in <int?>[null, ...bulan])
              Padding(
                padding: const EdgeInsets.all(4),
                child: ChoiceChip(
                    label: Text(k == null ? 'Semua' : nama(k)),
                    selected: pilih == k,
                    onSelected: (_) => setState(() => pilih = k)),
              ),
          ]),
        ),
        Card(
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
              Text('Setor\n${uang(setor)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: accent, fontSize: 16)),
              Text('Tarik\n${uang(tarik)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.redAccent, fontSize: 16)),
            ]),
          ),
        ),
        Expanded(
          child: tampil.isEmpty
              ? const Center(child: Text('Belum ada transaksi.'))
              : ListView.builder(
                  itemCount: tampil.length,
                  itemBuilder: (_, i) {
                    final (target, x) = tampil[i];
                    final masuk = x.jumlah > 0;
                    return ListTile(
                      leading: Icon(masuk ? Icons.arrow_upward : Icons.arrow_downward,
                          color: masuk ? accent : Colors.redAccent),
                      title: Text('${masuk ? '+' : '-'}${uang(x.jumlah.abs())}'),
                      subtitle: Text('$target • ${tanggal(x.waktu)}'
                          '${x.catatan.isEmpty ? '' : '\n${x.catatan}'}'),
                    );
                  },
                ),
        ),
      ]),
    );
  }
}
