import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/setelan.dart';
import '../../core/services/storage.dart';
import '../../models/target_model.dart';
import '../security/kunci.dart';
import '../updater/updater.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});
  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool kunci = false;
  String versi = '';

  @override
  void initState() {
    super.initState();
    muat();
  }

  Future<void> muat() async {
    final p = await SharedPreferences.getInstance();
    final i = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      kunci = p.getBool('kunci') ?? false;
      versi = '${i.version} (${i.buildNumber})';
    });
  }

  void pesan(String s) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));

  Future<void> backup() async {
    try {
      final list = await Storage.muat();
      await Clipboard.setData(
          ClipboardData(text: jsonEncode(list.map((t) => t.toJson()).toList())));
      if (mounted) pesan('Backup disalin. Tempel dan kirim ke chat pribadi abang.');
    } catch (_) {
      if (mounted) pesan('Backup gagal');
    }
  }

  Future<void> pulihkan() async {
    var isi = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Pulihkan data'),
        content: TextField(
          maxLines: 5,
          decoration: const InputDecoration(
              hintText: 'Tempel teks backup. Data sekarang akan diganti.'),
          onChanged: (v) => isi = v,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true), child: const Text('Ganti data')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      final list = (jsonDecode(isi.trim()) as List)
          .map((e) => Target.fromJson(e))
          .toList();
      await Storage.simpan(list);
      if (mounted) pesan('${list.length} target dipulihkan');
    } catch (_) {
      if (mounted) pesan('Teks backup tidak valid. Data tidak diubah.');
    }
  }

  Widget saklar(String judul, IconData ikon, bool nilai, String kunciPref) =>
      SwitchListTile(
        secondary: Icon(ikon),
        title: Text(judul),
        value: nilai,
        onChanged: (v) async {
          await Setelan.simpan(kunciPref, v);
          if (mounted) setState(() {});
        },
      );

  Widget menu(String judul, IconData ikon, VoidCallback aksi) => ListTile(
      leading: Icon(ikon),
      title: Text(judul),
      trailing: const Icon(Icons.chevron_right),
      onTap: aksi);

  Widget grup(List<Widget> isi) => Card(child: Column(children: isi));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Pengaturan')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          grup([
            SwitchListTile(
              secondary: const Icon(Icons.fingerprint),
              title: const Text('Kunci sidik jari'),
              value: kunci,
              onChanged: (_) async {
                await aturKunci(context);
                await muat();
              },
            ),
          ]),
          grup([
            saklar('Suara koin', Icons.volume_up, Setelan.suara, 'suara'),
            saklar('Getar', Icons.vibration, Setelan.getar, 'getar'),
            saklar('Animasi efek', Icons.auto_awesome, Setelan.efek, 'efek'),
          ]),
          grup([
            menu('Salin backup', Icons.backup, backup),
            menu('Pulihkan data', Icons.restore, pulihkan),
          ]),
          grup([
            menu('Periksa update', Icons.system_update,
                () => cekUpdate(context, manual: true)),
            ListTile(
                leading: const Icon(Icons.info),
                title: const Text('Versi aplikasi'),
                trailing: Text(versi)),
          ]),
        ]),
      );
}
