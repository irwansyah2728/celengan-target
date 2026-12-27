import 'package:flutter/material.dart';
import '../../core/constants/kategori.dart';
import '../../core/services/storage.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../core/utils/ucapan.dart';
import '../../models/target_model.dart';
import '../../shared/widgets/efek.dart';
import '../../shared/widgets/foto.dart';
import '../../shared/widgets/ikon_neon.dart';
import '../../shared/widgets/tengkorak.dart';
import '../../shared/widgets/toples.dart';
import '../../shared/widgets/partikel.dart';
import '../achievements/achievements_view.dart';
import '../arena/arena_view.dart';
import '../games/game_view.dart';
import '../../core/services/setelan.dart';
import '../settings/settings_page.dart';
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

  Future<void> buka(Target t) async {
    final i = list!.indexOf(t);
    await Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => TargetPage(
                  target: t,
                  onUbah: (b) => ubah(() => list![i] = b),
                  onHapus: () => ubah(() => list!.removeAt(i)),
                )));
    if (mounted) setState(() {});
  }

  Future<void> pengaturan() async {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => const SettingsPage()));
    try {
      final v = await Storage.muat();
      if (mounted) setState(() => list = v);
    } catch (_) {}
  }

  void setor(Target t, int jumlah, String catatan) {
    final sebelum = (t.persen * 4).floor();
    ubah(() => t.trx.add(Trx(jumlah, DateTime.now(), catatan)));
    pesta(context);
    final sesudah = (t.persen * 4).floor();
    if (sesudah > sebelum) rayakan(context, sesudah - 1);
  }

  // Menu aktif melebar dan menampilkan namanya.
  Widget menu(int i, IconData ikon, String nama) {
    final aktif = tab == i;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => tab = i),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: aktif ? Theme.of(context).colorScheme.secondary : Colors.transparent,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          AnimatedScale(
              scale: aktif ? 1 : 0.88,
              duration: const Duration(milliseconds: 280),
              child: IkonNeon(ikon, i)),
          if (aktif)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(nama,
                  textScaler: TextScaler.noScaling,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
        ]),
      ),
    );
  }

  Widget kartu(Target t) => Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => buka(t),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: t.persen),
                duration: const Duration(milliseconds: 1000),
                curve: Curves.easeOutCubic,
                builder: (_, v, __) => Stack(alignment: Alignment.center, children: [
                  SizedBox(
                      width: 64,
                      height: 64,
                      child: CircularProgressIndicator(
                          value: v,
                          strokeWidth: 7,
                          color: t.sisa == 0 ? gold : Theme.of(context).colorScheme.primary,
                          backgroundColor: Colors.white10)),
                  Text('${(v * 100).floor()}%'),
                ]),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Icon(kategori[t.kategori % kategori.length].$2, size: 20, color: accent),
                    const SizedBox(width: 6),
                    Expanded(
                        child: Text(t.nama,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold))),
                  ]),
                  Text('${uang(t.saldo)} / ${uang(t.nominal)}'),
                  Text(t.sisa == 0 ? 'Tercapai!' : 'Sisa ${uang(t.sisa)}',
                      style: const TextStyle(color: accent)),
                  if (t.perHari != null)
                    Text('${uang(t.perHari!)} per hari',
                        style: const TextStyle(color: gold)),
                ]),
              ),
              if (t.foto != null)
                Foto(t.foto!, lebar: 72, tinggi: 72)
              else
                const Icon(Icons.chevron_right),
            ]),
          ),
        ),
      );

  Widget beranda(List<Target> l) {
    final total = l.fold(0, (a, t) => a + t.saldo);
    final setoran = l.expand((t) => t.trx).where((x) => x.jumlah > 0);
    final xp = setoran.fold(0, (a, x) => a + 10 + x.jumlah ~/ 10000);
    final level = 1 + xp ~/ 100;
    const gelar = ['Pemula', 'Penabung', 'Pejuang', 'Master', 'Sultan'];
    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 100), children: [
      const Center(child: Tengkorak()),
      Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(ucapanOtomatis(l),
            textAlign: TextAlign.center, style: const TextStyle(color: accent)),
      ),
      Text('Level $level • ${gelar[((level - 1) ~/ 3).clamp(0, 4)]}',
          textAlign: TextAlign.center,
          style: const TextStyle(color: gold, fontSize: 18)),
      const SizedBox(height: 6),
      LinearProgressIndicator(
          value: (xp % 100) / 100, minHeight: 6, borderRadius: BorderRadius.circular(6)),
      const SizedBox(height: 16),
      Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [
            Theme.of(context).colorScheme.secondary,
            const Color(0xFF1B1030),
          ]),
          borderRadius: BorderRadius.circular(26),
          boxShadow: const [BoxShadow(color: Color(0x66B84DFF), blurRadius: 18)],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            const Expanded(child: Text('Total tabungan')),
            IconButton(
                icon: Icon(Setelan.sembunyi ? Icons.visibility_off : Icons.visibility),
                onPressed: () async {
                  await Setelan.simpan('sembunyi', !Setelan.sembunyi);
                  if (mounted) setState(() {});
                }),
          ]),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: total.toDouble()),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (_, v, __) => Text(uang(v.round()),
                style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 10),
          Row(children: [
            Api(streak(l)),
            Text(' Streak ${streak(l)} hari'),
            const Spacer(),
            Text('${l.where((t) => t.sisa > 0).length} target aktif'),
          ]),
        ]),
      ),
      const SizedBox(height: 16),
      if (l.isEmpty)
        const Center(child: Text('Belum ada target. Tekan + Target.')),
      for (var n = 0; n < l.length; n++) Muncul(urutan: n, child: kartu(l[n])),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l = list;
    if (l == null) {
      return Scaffold(
        body: Center(
          child: gagal
              ? const Text('Data gagal dibaca. Data tidak diubah.')
              : const CircularProgressIndicator(),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Celengan Target'), actions: [
        IconButton(
            icon: const IkonNeon(Icons.settings_rounded, 0, ukuran: 34),
            onPressed: pengaturan),
        const SizedBox(width: 6),
      ]),
      floatingActionButton: tab != 0
          ? null
          : FloatingActionButton.extended(
              backgroundColor: primary,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Target'),
              onPressed: () async {
                final t = await formTarget(context);
                if (t != null && mounted) ubah(() => l.add(t));
              },
            ),
      bottomNavigationBar: SafeArea(
        child: Container(
          height: 72,
          margin: const EdgeInsets.fromLTRB(14, 6, 14, 10),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(36),
            border: Border.all(color: const Color(0x887628D9)),
            boxShadow: const [BoxShadow(color: Color(0x55B84DFF), blurRadius: 18)],
          ),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            menu(0, Icons.cottage_rounded, 'Beranda'),
            menu(1, Icons.sports_esports_rounded, 'Main'),
            menu(2, Icons.insights_rounded, 'Statistik'),
            menu(3, Icons.military_tech_rounded, 'Prestasi'),
          ]),
        ),
      ),
      body: Stack(key: ValueKey(Setelan.efek), children: [
       const Positioned.fill(child: Partikel()),
       Positioned.fill(child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: KeyedSubtree(
          key: ValueKey(tab),
          child: tab == 1
              ? DefaultTabController(
                  length: 2,
                  child: Column(children: [
                    const TabBar(dividerColor: Colors.transparent, tabs: [
                      Tab(icon: IkonNeon(Icons.casino_rounded, 2), text: 'Arena'),
                      Tab(icon: IkonNeon(Icons.videogame_asset_rounded, 3), text: 'Game'),
                    ]),
                    Expanded(
                        child: TabBarView(
                            children: [ArenaView(l, onSetor: setor), GameView(l)])),
                  ]))
              : tab == 2
                  ? StatisticsView(l)
                  : tab == 3
                      ? AchievementsView(l, onTambah: (t) => ubah(() => l.add(t)))
                      : beranda(l),
        ),
      )),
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
