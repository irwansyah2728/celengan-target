import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../models/target_model.dart';

const _nilai = [2000, 5000, 10000, 15000, 20000, 50000];

class ArenaView extends StatefulWidget {
  const ArenaView(this.list, {super.key, required this.onSetor});
  final List<Target> list;
  final void Function(Target, int, String) onSetor;
  @override
  State<ArenaView> createState() => _ArenaViewState();
}

class _ArenaViewState extends State<ArenaView> with SingleTickerProviderStateMixin {
  late final c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 3500));
  double akhir = 0;

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Future<void> setor(int jumlah, String catatan) async {
    final aktif = widget.list.where((t) => t.sisa > 0).toList();
    if (aktif.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Buat target dulu di Beranda')));
      return;
    }
    final t = await showDialog<Target>(
      context: context,
      builder: (d) => SimpleDialog(
        title: Text('Setor ${rupiah(jumlah)} ke mana?'),
        children: [
          for (final t in aktif)
            SimpleDialogOption(
                onPressed: () => Navigator.pop(d, t), child: Text(t.nama)),
          SimpleDialogOption(
              onPressed: () => Navigator.pop(d),
              child: const Text('Batal', style: TextStyle(color: Colors.grey))),
        ],
      ),
    );
    if (t != null && mounted) widget.onSetor(t, jumlah, catatan);
  }

  Future<void> putar() async {
    if (c.isAnimating) return;
    final k = Random().nextInt(_nilai.length);
    akhir = 2 * pi * 6 - (k + 0.5) * 2 * pi / _nilai.length;
    await c.forward(from: 0);
    if (mounted) await setor(_nilai[k], 'Roda nabung');
  }

  @override
  Widget build(BuildContext context) {
    final terbuka = <int>{
      for (final t in widget.list)
        for (final x in t.trx)
          if (x.jumlah > 0 && x.catatan.startsWith('Amplop #'))
            int.tryParse(x.catatan.substring(8)) ?? 0
    };
    final ditahan = widget.list
        .expand((t) => t.trx)
        .where((x) => x.catatan.startsWith('Godaan'))
        .fold(0, (a, x) => a + x.jumlah);
    return ListView(padding: const EdgeInsets.all(16), children: [
      Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(children: [
            const Text('Godaan Ditahan', style: TextStyle(fontSize: 20, color: gold)),
            const Text('Batal jajan? Pindahkan uangnya ke tabungan.'),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: ditahan.toDouble()),
              duration: const Duration(milliseconds: 900),
              builder: (_, v, __) => Text(rupiah(v.round()),
                  style: const TextStyle(fontSize: 28, color: accent)),
            ),
            Wrap(spacing: 8, children: [
              for (final g in const [
                ('Kopi', 15000),
                ('Jajan', 10000),
                ('Pesan makan', 30000),
              ])
                ActionChip(
                    label: Text('${g.$1} ${rupiah(g.$2)}'),
                    onPressed: () => setor(g.$2, 'Godaan: ${g.$1}')),
            ]),
          ]),
        ),
      ),
      const SizedBox(height: 16),
      const Text('Roda Nabung',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 22, color: gold)),
      const Icon(Icons.arrow_drop_down, size: 44, color: gold),
      Center(
        child: AnimatedBuilder(
          animation: c,
          builder: (_, __) => Transform.rotate(
            angle: akhir * Curves.easeOutQuart.transform(c.value),
            child: const CustomPaint(size: Size(250, 250), painter: _Roda()),
          ),
        ),
      ),
      const SizedBox(height: 12),
      FilledButton(onPressed: putar, child: const Text('PUTAR')),
      const SizedBox(height: 28),
      Text('Tantangan 100 Amplop  (${terbuka.length}/100)',
          style: const TextStyle(fontSize: 20, color: gold)),
      const Text('Buka amplop nomor N, lalu tabung N × Rp1.000.'),
      const SizedBox(height: 12),
      GridView.count(
        crossAxisCount: 5,
        shrinkWrap: true,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          for (var n = 1; n <= 100; n++)
            Material(
              color: terbuka.contains(n) ? primary : surface,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: terbuka.contains(n)
                    ? null
                    : () => setor(n * 1000, 'Amplop #$n'),
                child: Center(
                    child: terbuka.contains(n)
                        ? const Icon(Icons.check)
                        : Text('$n')),
              ),
            ),
        ],
      ),
    ]);
  }
}

class _Roda extends CustomPainter {
  const _Roda();

  @override
  void paint(Canvas canvas, Size s) {
    final kotak = Offset.zero & s;
    final sapu = 2 * pi / _nilai.length;
    for (var i = 0; i < _nilai.length; i++) {
      canvas.drawArc(kotak, -pi / 2 + i * sapu, sapu, true,
          Paint()..color = i.isEven ? const Color(0xFF7628D9) : const Color(0xFF2A0F55));
      final teks = TextPainter(
          text: TextSpan(
              text: '${_nilai[i] ~/ 1000}rb',
              style: const TextStyle(fontSize: 16, color: Colors.white)),
          textDirection: TextDirection.ltr)
        ..layout();
      canvas.save();
      canvas.translate(s.width / 2, s.height / 2);
      canvas.rotate((i + 0.5) * sapu);
      teks.paint(canvas, Offset(-teks.width / 2, -s.height / 2 + 24));
      canvas.restore();
    }
    canvas.drawCircle(kotak.center, 22, Paint()..color = const Color(0xFFFFD166));
  }

  @override
  bool shouldRepaint(_Roda old) => false;
}
