import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/services/setelan.dart';
import '../../core/theme/app_theme.dart';
import 'foto.dart';

/// Foto pilihan untuk beranda; null berarti tengkorak.
final avatar = ValueNotifier<String?>(null);

/// Gambar beranda yang melayang.
class Tengkorak extends StatefulWidget {
  const Tengkorak({super.key});
  @override
  State<Tengkorak> createState() => _TengkorakState();
}

class _TengkorakState extends State<Tengkorak> with SingleTickerProviderStateMixin {
  late final AnimationController c;
  String? get foto => avatar.value;

  void segarkan() => setState(() {});

  @override
  void initState() {
    super.initState();
    avatar.addListener(segarkan);
    c = AnimationController(vsync: this, duration: const Duration(seconds: 4));
    if (Setelan.efek) c.repeat();
    SharedPreferences.getInstance().then((p) {
      avatar.value = p.getString('avatar');
    });
  }

  @override
  void dispose() {
    avatar.removeListener(segarkan);
    c.dispose();
    super.dispose();
  }

  Widget gambar(bool kedip) {
    final f = foto;
    if (f != null) {
      return Center(
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [primary, accent]),
              boxShadow: [BoxShadow(color: Color(0x992F80FF), blurRadius: 22)]),
          child: ClipOval(
            child: Image.file(File(f),
                width: 160,
                height: 160,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    Image.asset('assets/images/logo.png', width: 160, height: 160)),
          ),
        ),
      );
    }
    return Stack(children: [
      Image.asset('assets/images/logo.png', width: 180, height: 180),
      for (final x in const [0.445, 0.575])
        Positioned(
          left: 180 * x - 7,
          top: 180 * 0.365 - 3,
          child: Container(
            width: 14,
            height: kedip ? 1 : 6,
            decoration: const BoxDecoration(boxShadow: [
              BoxShadow(color: Color(0xCC2F80FF), blurRadius: 10, spreadRadius: 1),
            ]),
          ),
        ),
    ]);
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 180,
        height: 180,
        child: AnimatedBuilder(
          animation: c,
          builder: (_, __) => Transform.translate(
            offset: Offset(0, sin(c.value * 2 * pi) * 5),
            child: gambar(c.value > 0.46 && c.value < 0.5),
          ),
        ),
      );
}

Future<void> gantiAvatar(BuildContext context) async {
  final pilih = await showModalBottomSheet<String>(
    context: context,
    builder: (s) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        ListTile(
            leading: const Icon(Icons.photo_library),
            title: const Text('Pilih foto dari galeri'),
            onTap: () => Navigator.pop(s, 'galeri')),
        ListTile(
            leading: const Icon(Icons.restore),
            title: const Text('Pakai tengkorak lagi'),
            onTap: () => Navigator.pop(s, 'asli')),
      ]),
    ),
  );
  if (pilih == null) return;
  final baru = pilih == 'galeri' ? await pilihFoto() : null;
  if (pilih == 'galeri' && baru == null) return;
  final p = await SharedPreferences.getInstance();
  if (baru == null) {
    await p.remove('avatar');
  } else {
    await p.setString('avatar', baru);
  }
  avatar.value = baru;
}

/// Foto pilihan (bulat), atau logo tengkorak kalau belum diganti.
class GambarUtama extends StatelessWidget {
  const GambarUtama(this.ukuran, {super.key});
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    final logo = Image.asset('assets/images/logo.png', width: ukuran, height: ukuran);
    final f = avatar.value;
    if (f == null) return logo;
    return Center(
      widthFactor: 1,
      heightFactor: 1,
      child: ClipOval(
        child: Image.file(File(f),
            width: ukuran * 0.85,
            height: ukuran * 0.85,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => logo),
      ),
    );
  }
}
