import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

const _url =
    'https://github.com/irwansyah2728/celengan-target/releases/latest/download/latest.json';

/// manual = true: tampilkan juga pesan "sudah terbaru" dan pesan gagal.
Future<void> cekUpdate(BuildContext context, {bool manual = false}) async {
  void pesan(String s) {
    if (manual && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s)));
    }
  }

  try {
    final info = await PackageInfo.fromPlatform();
    final r = await http.get(Uri.parse(_url)).timeout(const Duration(seconds: 15));
    if (r.statusCode != 200) return pesan('Info update tidak tersedia (${r.statusCode})');
    final d = jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
    if ((d['versionCode'] as int) <= int.parse(info.buildNumber)) {
      return pesan('Sudah versi terbaru (${info.version})');
    }
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DialogUpdate(d, info.version),
    );
  } catch (_) {
    pesan('Gagal cek update. Periksa koneksi internet.');
  }
}

class _DialogUpdate extends StatefulWidget {
  const _DialogUpdate(this.d, this.lama);
  final Map<String, dynamic> d;
  final String lama;
  @override
  State<_DialogUpdate> createState() => _DialogUpdateState();
}

class _DialogUpdateState extends State<_DialogUpdate> {
  double? progres;
  String status = '';

  Future<void> unduh() async {
    setState(() {
      progres = 0;
      status = 'Mengunduh...';
    });
    final client = http.Client();
    try {
      final total = widget.d['fileSize'] as int;
      final url = Uri.parse(widget.d['apkUrl']);
      if (url.scheme != 'https') throw 'URL tidak aman';
      final res = await client
          .send(http.Request('GET', url))
          .timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) throw 'Server menjawab ${res.statusCode}';
      final file = File('${(await getTemporaryDirectory()).path}/update.apk');
      final sink = file.openWrite();
      var terima = 0;
      try {
        await for (final b in res.stream.timeout(const Duration(seconds: 30))) {
          sink.add(b);
          terima += b.length;
          if (mounted) setState(() => progres = (terima / total).clamp(0.0, 1.0));
        }
      } finally {
        await sink.close();
      }
      final hash = (await sha256.bind(file.openRead()).first).toString();
      if (terima != total || hash != widget.d['sha256']) {
        throw 'File rusak atau tidak cocok';
      }
      final hasil = await OpenFilex.open(file.path,
          type: 'application/vnd.android.package-archive');
      if (hasil.type != ResultType.done) {
        throw 'Installer tidak terbuka. Izinkan "Instal aplikasi tidak dikenal" '
            'untuk Celengan Target di Pengaturan, lalu coba lagi.';
      }
      if (mounted) setState(() => status = 'Setujui instalasi di layar Android.');
    } catch (e) {
      if (mounted) setState(() => status = 'Gagal: $e');
    } finally {
      client.close();
      if (mounted) setState(() => progres = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.d;
    final wajib = d['mandatory'] == true;
    final total = (d['fileSize'] as int) / 1048576;
    final baru = '${d['changelog']}'
        .split(RegExp(r'[;\n]'))
        .map((x) => x.trim())
        .where((x) => x.isNotEmpty);
    final p = progres;
    return PopScope(
      canPop: !wajib && p == null,
      child: AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
            side: const BorderSide(color: Color(0xFF2F80FF))),
        title: Text('Update v${d['version']}'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('v${widget.lama} → v${d['version']}  •  ${total.toStringAsFixed(1)} MB'),
            const SizedBox(height: 16),
            const Align(
                alignment: Alignment.centerLeft,
                child: Text('Yang baru:', style: TextStyle(fontWeight: FontWeight.bold))),
            for (final x in baru)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('✦ ', style: TextStyle(color: Color(0xFFFFD166))),
                Expanded(child: Text(x)),
              ]),
            if (p != null) ...[
              const SizedBox(height: 20),
              Stack(alignment: Alignment.center, children: [
                SizedBox(
                    width: 120,
                    height: 120,
                    child: CircularProgressIndicator(
                        value: p, strokeWidth: 10, backgroundColor: Colors.white12)),
                Text('${(p * 100).floor()}%',
                    style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              ]),
              const SizedBox(height: 8),
              Text('${(p * total).toStringAsFixed(1)} / ${total.toStringAsFixed(1)} MB'),
            ],
            const SizedBox(height: 8),
            Text(status, textAlign: TextAlign.center),
          ]),
        ),
        actions: [
          if (!wajib)
            TextButton(
                onPressed: p == null ? () => Navigator.pop(context) : null,
                child: const Text('Nanti')),
          FilledButton(
              onPressed: p == null ? unduh : null,
              child: const Text('Update sekarang')),
        ],
      ),
    );
  }
}
