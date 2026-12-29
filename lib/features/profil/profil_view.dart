import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/utils/format.dart';
import '../../models/target_model.dart';
import '../../shared/widgets/foto.dart';
import '../../shared/widgets/ikon_neon.dart';
import '../dashboard/dashboard_page.dart';

/// Profil pemakai aplikasi beserta ringkasan tabungannya.
class ProfilView extends StatefulWidget {
  const ProfilView(this.list, {super.key});
  final List<Target> list;
  @override
  State<ProfilView> createState() => _ProfilState();
}

class _ProfilState extends State<ProfilView> {
  String nama = '';
  String? foto;

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() {
        nama = p.getString('nama') ?? '';
        foto = p.getString('foto_profil');
      });
    });
  }

  Future<void> gantiFoto() async {
    final f = await pilihFoto();
    if (f == null) return;
    final p = await SharedPreferences.getInstance();
    await p.setString('foto_profil', f);
    if (mounted) setState(() => foto = f);
  }

  Future<void> gantiNama() async {
    var isi = nama;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Nama kamu'),
        content: TextFormField(initialValue: nama, onChanged: (v) => isi = v),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true), child: const Text('Simpan')),
        ],
      ),
    );
    if (ok != true || isi.trim().isEmpty) return;
    final p = await SharedPreferences.getInstance();
    await p.setString('nama', isi.trim());
    if (mounted) setState(() => nama = isi.trim());
  }

  Widget info(IconData ikon, String judul, String nilai) => Card(
        child: ListTile(
          leading: IkonNeon(ikon, 0),
          title: Text(judul),
          subtitle: Text(nilai,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final l = widget.list;
    final setoran = l.expand((t) => t.trx).where((x) => x.jumlah > 0).toList();
    final level = 1 + setoran.fold(0, (a, x) => a + 10 + x.jumlah ~/ 10000) ~/ 100;
    final awal = setoran.isEmpty
        ? null
        : setoran.map((x) => x.waktu).reduce((a, b) => a.isBefore(b) ? a : b);
    final f = foto;
    return ListView(padding: const EdgeInsets.all(18), children: [
      Center(
        child: GestureDetector(
          onTap: gantiFoto,
          child: Stack(alignment: Alignment.bottomRight, children: [
            CircleAvatar(
              radius: 58,
              backgroundImage: f == null ? null : FileImage(File(f)),
              child: f == null ? const Icon(Icons.person, size: 60) : null,
            ),
            const CircleAvatar(radius: 16, child: Icon(Icons.camera_alt, size: 17)),
          ]),
        ),
      ),
      const SizedBox(height: 12),
      TextButton.icon(
        onPressed: gantiNama,
        icon: const Icon(Icons.edit, size: 18),
        label: Text(nama.isEmpty ? 'Isi nama kamu' : nama,
            style: const TextStyle(fontSize: 22)),
      ),
      const SizedBox(height: 12),
      info(Icons.military_tech_outlined, 'Level', 'Level $level'),
      info(Icons.savings_outlined, 'Total tabungan',
          uang(l.fold(0, (a, t) => a + t.saldo))),
      info(Icons.local_fire_department_outlined, 'Streak', '${streak(l)} hari'),
      info(Icons.flag_outlined, 'Target',
          '${l.length} dibuat, ${l.where((t) => t.sisa == 0).length} tercapai'),
      info(Icons.calendar_today_outlined, 'Menabung sejak',
          awal == null ? 'Belum ada setoran' : tanggal(awal).substring(0, 10)),
    ]);
  }
}
