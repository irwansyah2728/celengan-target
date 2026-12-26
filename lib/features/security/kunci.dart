import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../shared/widgets/tengkorak.dart';

Future<bool> _verifikasi() async {
  try {
    return await LocalAuthentication()
        .authenticate(localizedReason: 'Buka Celengan Target');
  } catch (_) {
    return false;
  }
}

/// Menyalakan atau mematikan kunci. Selalu minta sidik jari dulu.
Future<void> aturKunci(BuildContext context) async {
  final p = await SharedPreferences.getInstance();
  final aktif = p.getBool('kunci') ?? false;
  var pesan = 'Verifikasi gagal. Pastikan HP sudah punya sidik jari atau kunci layar.';
  if (await _verifikasi()) {
    await p.setBool('kunci', !aktif);
    pesan = aktif ? 'Kunci sidik jari dimatikan' : 'Kunci sidik jari aktif';
  }
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
  }
}

/// Kunci baru bekerja setelah intro selesai.
final introSelesai = ValueNotifier(false);

class Gerbang extends StatefulWidget {
  const Gerbang({super.key, required this.child});
  final Widget child;
  @override
  State<Gerbang> createState() => _GerbangState();
}

class _GerbangState extends State<Gerbang> with WidgetsBindingObserver {
  bool terkunci = false;
  bool proses = false;
  DateTime? keluar;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    introSelesai.addListener(periksa);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    introSelesai.removeListener(periksa);
    super.dispose();
  }

  Future<void> periksa() async {
    final p = await SharedPreferences.getInstance();
    if (!(p.getBool('kunci') ?? false)) {
      if (mounted) setState(() => terkunci = false);
      return;
    }
    if (mounted) setState(() => terkunci = true);
    await buka();
  }

  Future<void> buka() async {
    if (proses) return;
    proses = true;
    final ok = await _verifikasi();
    proses = false;
    if (ok && mounted) setState(() => terkunci = false);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState s) {
    if (s == AppLifecycleState.paused && !proses) keluar = DateTime.now();
    if (s == AppLifecycleState.resumed) {
      final k = keluar;
      keluar = null;
      if (introSelesai.value && k != null && DateTime.now().difference(k).inSeconds >= 30) periksa();
    }
  }

  @override
  Widget build(BuildContext context) => Stack(children: [
        widget.child,
        if (terkunci)
          Positioned.fill(
            child: Material(
              color: const Color(0xFF08050F),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const GambarUtama(220),
                const SizedBox(height: 24),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.8, end: 1),
                  duration: const Duration(milliseconds: 800),
                  curve: Curves.elasticOut,
                  builder: (_, v, c) => Transform.scale(scale: v, child: c),
                  child: FilledButton.icon(
                      onPressed: buka,
                      icon: const Icon(Icons.fingerprint, size: 32),
                      label: const Text('Buka dengan sidik jari')),
                ),
              ]),
            ),
          ),
      ]);
}
