import 'package:flutter/material.dart';
import '../../core/services/storage.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../models/target_model.dart';
import '../targets/target_form.dart';
import '../targets/target_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<Target>? list;
  bool gagal = false;

  @override
  void initState() {
    super.initState();
    Storage.muat().then((v) {
      if (mounted) setState(() => list = v);
    }).catchError((_) {
      // Jangan timpa data yang tidak bisa dibaca.
      if (mounted) setState(() => gagal = true);
    });
  }

  void ubah(VoidCallback f) {
    setState(f);
    Storage.simpan(list!);
  }

  Widget kartu(Target t) {
    var i = list!.indexOf(t);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        title: Text(t.nama),
        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${rupiah(t.saldo)} / ${rupiah(t.nominal)}'),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: t.persen, minHeight: 8),
          const SizedBox(height: 6),
          Text(t.sisa == 0 ? 'Tercapai!' : 'Sisa ${rupiah(t.sisa)}'),
          if (t.perHari != null)
            Text('Nabung ${rupiah(t.perHari!)} per hari',
                style: const TextStyle(color: gold)),
        ]),
        trailing: Text('${(t.persen * 100).floor()}%'),
        onTap: () async {
          await Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => TargetPage(
                        target: t,
                        onUbah: (b) => ubah(() => list![i] = b),
                        onHapus: () => ubah(() => list!.removeAt(i)),
                      )));
          if (mounted) setState(() {});
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = list;
    if (l == null) {
      return Scaffold(
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Image.asset('assets/images/logo.png', width: 180),
            const SizedBox(height: 16),
            gagal
                ? const Text('Data gagal dibaca. Data tidak diubah.')
                : const CircularProgressIndicator(),
          ]),
        ),
      );
    }
    final total = l.fold(0, (a, t) => a + t.saldo);
    final aktif = l.where((t) => t.sisa > 0).length;
    final dekat = l.where((t) => t.persen >= 0.75 && t.sisa > 0).length;
    return Scaffold(
      appBar: AppBar(
          title: const Text('Celengan Target'),
          leading: Padding(
              padding: const EdgeInsets.all(8),
              child: Image.asset('assets/images/logo.png'))),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Target'),
        onPressed: () async {
          final t = await formTarget(context);
          if (t != null && mounted) ubah(() => l.add(t));
        },
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 90), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: primary),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Total tabungan'),
            Text(rupiah(total),
                style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold)),
            Text('$aktif target aktif, $dekat hampir tercapai'),
          ]),
        ),
        const SizedBox(height: 16),
        if (l.isEmpty) const Center(child: Text('Belum ada target.')),
        for (final t in l) kartu(t),
      ]),
    );
  }
}
