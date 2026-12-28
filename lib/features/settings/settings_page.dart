import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/services/setelan.dart';
import '../../core/services/storage.dart';
import '../../core/theme/warna.dart';
import '../../models/target_model.dart';
import '../../shared/widgets/tengkorak.dart';
import '../../shared/widgets/ikon_neon.dart';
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

  static const _unduh =
      'https://github.com/irwansyah2728/celengan-target/releases/latest/download/app-release.apk';

  Future<void> bukaLink(String url) async {
    try {
      if (await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {}
    if (mounted) pesan('Tidak bisa membuka link');
  }

  Widget saklar(String judul, IconData ikon, bool nilai, String kunciPref) =>
      SwitchListTile(
        secondary: IkonNeon(ikon, ikon.codePoint),
        title: Text(judul),
        value: nilai,
        onChanged: (v) async {
          await Setelan.simpan(kunciPref, v);
          if (mounted) setState(() {});
        },
      );

  Widget menu(String judul, IconData ikon, VoidCallback aksi) => ListTile(
      leading: IkonNeon(ikon, ikon.codePoint),
      title: Text(judul),
      trailing: const Icon(Icons.chevron_right),
      onTap: aksi);

  // Tiap pilihan punya kartunya sendiri.
  Widget grup(List<Widget> isi) => Column(children: [
        for (final w in isi)
          Card(child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: w)),
        const SizedBox(height: 10),
      ]);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Pengaturan')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          grup([
            SwitchListTile(
              secondary: const IkonNeon(Icons.fingerprint_rounded, 1),
              title: const Text('Kunci sidik jari'),
              value: kunci,
              onChanged: (_) async {
                await aturKunci(context);
                await muat();
              },
            ),
          ]),
          grup([
            ListTile(
              title: const Text('Warna tema'),
              subtitle: Wrap(spacing: 6, children: [
                for (var i = 0; i < daftarWarna.length; i++)
                  ChoiceChip(
                    avatar: CircleAvatar(backgroundColor: daftarWarna[i].$2),
                    label: Text(daftarWarna[i].$1),
                    showCheckmark: false,
                    selected: warnaTema.value == i,
                    onSelected: (_) async {
                      setState(() => warnaTema.value = i);
                      final p = await SharedPreferences.getInstance();
                      await p.setInt('warna', i);
                    },
                  ),
              ]),
            ),
            menu('Gambar beranda', Icons.image, () => gantiAvatar(context)),
            saklar('Suara koin', Icons.volume_up, Setelan.suara, 'suara'),
            saklar('Getar', Icons.vibration, Setelan.getar, 'getar'),
            saklar('Animasi efek', Icons.auto_awesome, Setelan.efek, 'efek'),
          ]),
          grup([
            menu('Salin backup', Icons.backup, backup),
            menu('Pulihkan data', Icons.restore, pulihkan),
          ]),
          grup([
            const ListTile(
                leading: CircleAvatar(
                    backgroundImage: AssetImage('assets/images/logo.png')),
                title: Text('Muhammad Irwansyah Abdillah'),
                subtitle: Text('Pembuat aplikasi')),
            menu('WhatsApp', Icons.chat,
                () => bukaLink('https://wa.me/6285122630874')),
            menu('Instagram @1rwansyah28', Icons.camera_alt,
                () => bukaLink('https://www.instagram.com/1rwansyah28')),
            menu('TikTok @irwwn_21', Icons.music_note,
                () => bukaLink('https://www.tiktok.com/@irwwn_21')),
          ]),
          grup([
            menu(
                'Bagikan lewat WhatsApp',
                Icons.share,
                () => bukaLink(
                    'https://wa.me/?text=${Uri.encodeComponent('Coba aplikasi Celengan Target: $_unduh')}')),
            menu('Salin link unduh', Icons.link, () async {
              await Clipboard.setData(const ClipboardData(text: _unduh));
              if (mounted) pesan('Link disalin');
            }),
          ]),
          grup([
            menu('Periksa update', Icons.system_update,
                () => cekUpdate(context, manual: true)),
            ListTile(
                leading: const IkonNeon(Icons.info_rounded, 4),
                title: const Text('Versi aplikasi'),
                trailing: Text(versi)),
          ]),
        ]),
      );
}
