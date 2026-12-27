import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/kategori.dart';
import '../../core/utils/format.dart';
import '../../models/target_model.dart';

// nama tema, warna latar, warna aksen, stiker (6 buah)
const _tema = [
  ('Neon', [Color(0xFF2A0845), Color(0xFF6A11CB), Color(0xFF0F0524)], Color(0xFF55F2C2),
      ['💀', '🔥', '✨', '💜', '👑', '⚡']),
  ('Pastel', [Color(0xFFFF9A9E), Color(0xFFA18CD1), Color(0xFF84C7F5)], Color(0xFFFFF3B0),
      ['🌸', '🦋', '✨', '💖', '🎀', '🌈']),
  ('Sultan', [Color(0xFF1A1200), Color(0xFF6B4E00), Color(0xFF0B0700)], Color(0xFFFFD166),
      ['👑', '💰', '💎', '🏆', '🥂', '✨']),
  ('Tahun Baru', [Color(0xFF020B2D), Color(0xFF14296B), Color(0xFF3B0A45)], Color(0xFFFFD166),
      ['🎆', '🎇', '🎉', '🥳', '✨', '🎊']),
  ('Ramadan', [Color(0xFF022C22), Color(0xFF047857), Color(0xFF012019)], Color(0xFFFDE68A),
      ['🌙', '⭐', '🕌', '✨', '🏮', '🌴']),
  ('Ultah', [Color(0xFF7A1FA2), Color(0xFFFF4D8D), Color(0xFFFF9F1C)], Color(0xFFFFF3B0),
      ['🎂', '🎈', '🎁', '🥳', '🍭', '🎉']),
];

// posisi x, y, ukuran, kemiringan
const _letak = [
  (14.0, 34.0, 46.0, -0.3),
  (292.0, 52.0, 42.0, 0.35),
  (8.0, 300.0, 34.0, 0.2),
  (312.0, 270.0, 38.0, -0.2),
  (20.0, 548.0, 44.0, 0.25),
  (290.0, 556.0, 46.0, -0.25),
];

/// Pratinjau story 9:16 yang dipotret menjadi gambar 1080x1920.
class StoryPage extends StatefulWidget {
  const StoryPage(this.t, {super.key});
  final Target t;
  @override
  State<StoryPage> createState() => _StoryState();
}

class _StoryState extends State<StoryPage> {
  final kunci = GlobalKey();
  int tema = 0;
  bool proses = false;

  Future<void> bagikan() async {
    setState(() => proses = true);
    try {
      final batas = kunci.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final gambar = await batas.toImage(pixelRatio: 3);
      final data = await gambar.toByteData(format: ui.ImageByteFormat.png);
      final file = File('${(await getTemporaryDirectory()).path}/story.png');
      await file.writeAsBytes(data!.buffer.asUint8List());
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Gagal membagikan story')));
      }
    }
    if (mounted) setState(() => proses = false);
  }

  Widget tulisan(String s, double ukuran, Color warna) => Text(s,
      textAlign: TextAlign.center,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textScaler: TextScaler.noScaling,
      style: TextStyle(
          fontSize: ukuran,
          color: warna,
          fontWeight: FontWeight.bold,
          shadows: const [Shadow(color: Colors.black54, blurRadius: 10)]));

  Widget kartu() {
    final t = widget.t;
    final (_, latar, aksen, stiker) = _tema[tema];
    final kosong = Container(
        color: latar[1],
        child: Icon(kategori[t.kategori % kategori.length].$2, size: 130, color: aksen));
    return Container(
      width: 360,
      height: 640,
      decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft, end: Alignment.bottomRight, colors: latar)),
      child: Stack(children: [
        Column(children: [
          const SizedBox(height: 58),
          tulisan('TARGET TERCAPAI', 24, Colors.white),
          tulisan('✦ ✦ ✦', 16, aksen),
          const SizedBox(height: 16),
          // Bingkai polaroid agak miring.
          Transform.rotate(
            angle: -0.05,
            child: Container(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 40),
              decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: const [BoxShadow(color: Colors.black54, blurRadius: 24)]),
              child: SizedBox(
                width: 256,
                height: 280,
                child: t.foto == null
                    ? kosong
                    : Image.file(File(t.foto!),
                        fit: BoxFit.cover, errorBuilder: (_, __, ___) => kosong),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Transform.rotate(
            angle: -0.08,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 4),
              decoration: BoxDecoration(
                  color: aksen, borderRadius: BorderRadius.circular(30)),
              child: const Text('KEBELI! 🎉',
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(
                      fontSize: 28, color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 14),
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: tulisan(t.nama, 26, Colors.white)),
          tulisan(uang(t.nominal), 22, aksen),
          const Spacer(),
          tulisan('💀 Celengan Target', 14, Colors.white70),
          const SizedBox(height: 18),
        ]),
        for (var i = 0; i < _letak.length; i++)
          Positioned(
            left: _letak[i].$1,
            top: _letak[i].$2,
            child: Transform.rotate(
              angle: _letak[i].$4,
              child: Text(stiker[i],
                  textScaler: TextScaler.noScaling,
                  style: TextStyle(fontSize: _letak[i].$3)),
            ),
          ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Buat Story')),
        body: SafeArea(
          child: Column(children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Center(
                  child: FittedBox(child: RepaintBoundary(key: kunci, child: kartu())),
                ),
              ),
            ),
            Wrap(spacing: 10, children: [
              for (var i = 0; i < _tema.length; i++)
                ChoiceChip(
                    label: Text(_tema[i].$1),
                    selected: tema == i,
                    onSelected: (_) => setState(() => tema = i)),
            ]),
            Padding(
              padding: const EdgeInsets.all(12),
              child: FilledButton.icon(
                  onPressed: proses ? null : bagikan,
                  icon: const Icon(Icons.share),
                  label: const Text('Bagikan ke Story')),
            ),
          ]),
        ),
      );
}
