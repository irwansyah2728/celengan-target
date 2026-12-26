import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../core/services/storage.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../models/target_model.dart';
import '../../shared/widgets/efek.dart';
import '../achievements/achievements_view.dart';
import '../security/kunci.dart';
import '../statistics/statistics_view.dart';
import '../targets/target_form.dart';
import '../targets/target_page.dart';
import '../updater/updater.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  List<Target>? list;
  bool gagal = false;
  int tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) cekUpdate(context);
    });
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
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFF7628D9))),
      child: ListTile(
        leading: const Icon(Icons.savings, color: accent, size: 34),
        contentPadding: const EdgeInsets.all(14),
        title: Text(t.nama),
        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${rupiah(t.saldo)} / ${rupiah(t.nominal)}'),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: t.persen),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => LinearProgressIndicator(
                value: v, minHeight: 8, borderRadius: BorderRadius.circular(8)),
          ),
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
          title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Celengan Target'),
            FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (_, x) => Text(x.hasData ? 'v${x.data!.version}' : '',
                  style: const TextStyle(fontSize: 12, color: accent)),
            ),
          ]),
          actions: [
            IconButton(
                tooltip: 'Kunci sidik jari',
                icon: const Icon(Icons.fingerprint),
                onPressed: () => aturKunci(context)),
            IconButton(
                tooltip: 'Periksa update',
                icon: const Icon(Icons.system_update),
                onPressed: () => cekUpdate(context, manual: true)),
          ],
          leading: Padding(
              padding: const EdgeInsets.all(8),
              child: Image.asset('assets/images/logo.png'))),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Statistik'),
          NavigationDestination(icon: Icon(Icons.emoji_events), label: 'Prestasi'),
        ],
      ),
      floatingActionButton: tab != 0 ? null : FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Target'),
        onPressed: () async {
          final t = await formTarget(context);
          if (t != null && mounted) ubah(() => l.add(t));
        },
      ),
      body: tab == 1 ? StatisticsView(l) : tab == 2 ? AchievementsView(l) : ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 90), children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFF3A146B), surface]),
            boxShadow: const [BoxShadow(color: Color(0x66B84DFF), blurRadius: 16)],
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: primary),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Total tabungan'),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: total.toDouble()),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (_, v, __) => Text(rupiah(v.round()),
                  style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold)),
            ),
            Text('$aktif target aktif, $dekat hampir tercapai'),
          ]),
        ),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 900),
              curve: Curves.elasticOut,
              builder: (_, v, c) => Transform.scale(scale: v, child: c),
              child: Icon(Icons.local_fire_department,
                  size: 30 + streak(l).clamp(0, 14).toDouble(),
                  color: streak(l) > 0 ? Colors.orange : Colors.grey),
            ),
            title: Text('Streak ${streak(l)} hari'),
            subtitle: const Text('Setor tiap hari agar api tetap menyala'),
          ),
        ),
        const SizedBox(height: 12),
        if (l.isEmpty) const Center(child: Text('Belum ada target.')),
        for (var n = 0; n < l.length; n++) Muncul(urutan: n, child: kartu(l[n])),
      ]),
    );
  }
}

/// Jumlah hari berturut-turut ada setoran, sampai hari ini atau kemarin.
int streak(List<Target> l) {
  final hari = {
    for (final t in l)
      for (final x in t.trx)
        if (x.jumlah > 0) DateTime.utc(x.waktu.year, x.waktu.month, x.waktu.day)
  };
  final n = DateTime.now();
  const sehari = Duration(days: 1);
  var d = DateTime.utc(n.year, n.month, n.day);
  if (!hari.contains(d)) d = d.subtract(sehari);
  var jumlah = 0;
  while (hari.contains(d)) {
    jumlah++;
    d = d.subtract(sehari);
  }
  return jumlah;
}
