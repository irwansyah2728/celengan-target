import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../models/target_model.dart';
import '../achievements/achievements_view.dart';
import '../../shared/widgets/efek.dart';
import '../../shared/widgets/foto.dart';
import '../../shared/widgets/toples.dart';
import 'target_form.dart';
import 'patungan.dart';

class TargetPage extends StatefulWidget {
  const TargetPage(
      {super.key, required this.target, required this.onUbah, required this.onHapus});
  final Target target;
  final void Function(Target) onUbah;
  final VoidCallback onHapus;
  @override
  State<TargetPage> createState() => _TargetPageState();
}

class _TargetPageState extends State<TargetPage> {
  late Target t = widget.target;

  void pesan(String s) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  Future<bool> yakin(String s) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(title: Text(s), actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(c, true), child: const Text('Hapus')),
        ]),
      ) ??
      false;

  Future<void> transaksi(bool setor) async {
    var jumlah = '', catatan = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(setor ? 'Setor uang' : 'Tarik uang'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Jumlah (Rp)'),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (v) => jumlah = v,
          ),
          TextField(
            decoration: const InputDecoration(labelText: 'Catatan'),
            onChanged: (v) => catatan = v,
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true), child: const Text('OK')),
        ],
      ),
    );
    final j = int.tryParse(jumlah) ?? 0;
    if (ok != true || j <= 0 || !mounted) return;
    if (!setor && j > t.saldo) return pesan('Saldo tidak cukup');
    catat(setor ? j : -j, catatan.trim());
  }

  void catat(int jumlah, String catatan) {
    final sebelum = (t.persen * 4).floor();
    setState(() => t.trx.add(Trx(jumlah, DateTime.now(), catatan)));
    widget.onUbah(t);
    if (jumlah > 0) pesta(context);
    final sesudah = (t.persen * 4).floor();
    if (sesudah > sebelum) rayakan(context, sesudah - 1);
  }

  Future<void> editTrx(int i) async {
    final x = t.trx[i];
    var jumlah = '${x.jumlah.abs()}', catatan = x.catatan;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Edit transaksi'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextFormField(
            initialValue: jumlah,
            decoration: const InputDecoration(labelText: 'Jumlah (Rp)'),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (v) => jumlah = v,
          ),
          const SizedBox(height: 8),
          TextFormField(
            initialValue: catatan,
            decoration: const InputDecoration(labelText: 'Catatan'),
            onChanged: (v) => catatan = v,
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true), child: const Text('Simpan')),
        ],
      ),
    );
    var j = int.tryParse(jumlah) ?? 0;
    if (ok != true || j <= 0 || !mounted) return;
    if (x.jumlah < 0) j = -j;
    if (t.saldo - x.jumlah + j < 0) return pesan('Saldo akan minus');
    setState(() => t.trx[i] = Trx(j, x.waktu, catatan.trim()));
    widget.onUbah(t);
  }

  Future<void> hapusTrx(int i) async {
    if (t.saldo - t.trx[i].jumlah < 0) {
      return pesan('Tidak bisa dihapus, saldo akan minus');
    }
    if (!await yakin('Hapus transaksi ini?') || !mounted) return;
    setState(() => t.trx.removeAt(i));
    widget.onUbah(t);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(t.nama), actions: [
          IconButton(
              tooltip: 'Nabung bareng',
              icon: const Icon(Icons.group_add),
              onPressed: () => bukaPatungan(context, t, catat)),
          IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () async {
                final b = await formTarget(context, t);
                if (b == null || !mounted) return;
                setState(() => t = b);
                widget.onUbah(b);
              }),
          IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () async {
                if (!await yakin('Hapus target beserta riwayatnya?') || !mounted) {
                  return;
                }
                widget.onHapus();
                Navigator.pop(this.context);
              }),
        ]),
        body: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: t.trx.length + 1,
          itemBuilder: (_, n) {
            if (n == 0) {
              return Column(children: [
                if (t.foto != null) ...[
                  Foto(t.foto!, lebar: double.infinity, tinggi: 210),
                  const SizedBox(height: 12),
                ],
                Toples(t.persen),
                Text(uang(t.saldo),
                    style: const TextStyle(fontSize: 34, color: accent)),
                Text('dari ${uang(t.nominal)} (${(t.persen * 100).floor()}%)'),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(
                      child: FilledButton(
                          onPressed: () => transaksi(true),
                          child: const Text('Setor'))),
                  const SizedBox(width: 12),
                  Expanded(
                      child: OutlinedButton(
                          onPressed: () => transaksi(false),
                          child: const Text('Tarik'))),
                ]),
                const SizedBox(height: 8),
                Wrap(spacing: 8, children: [
                  for (final n in const [10000, 20000, 50000])
                    ActionChip(
                        label: Text('+${rupiah(n)}'),
                        onPressed: () => catat(n, 'Setor cepat')),
                ]),
                const SizedBox(height: 8),
                Simulasi(t),
              ]);
            }
            final i = t.trx.length - n;
            final x = t.trx[i];
            return ListTile(
              onTap: () => editTrx(i),
              leading: Icon(
                  x.jumlah > 0 ? Icons.arrow_upward : Icons.arrow_downward,
                  color: x.jumlah > 0 ? accent : Colors.redAccent),
              title: Text('${x.jumlah > 0 ? '+' : '-'}${uang(x.jumlah.abs())}'),
              subtitle: Text('${tanggal(x.waktu)}  ${x.catatan}'),
              trailing: IconButton(
                  icon: const Icon(Icons.close), onPressed: () => hapusTrx(i)),
            );
          },
        ),
      );
}
