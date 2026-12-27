import 'package:flutter/material.dart';
import '../../core/constants/kategori.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/format.dart';
import '../../models/target_model.dart';
import '../../shared/widgets/foto.dart';
import 'story_page.dart';

/// Tanggal saat saldo mencapai target (yang terakhir kali).
DateTime? tercapaiPada(Target t) {
  var saldo = 0;
  DateTime? kapan;
  for (final x in t.trx) {
    saldo += x.jumlah;
    if (saldo >= t.nominal) {
      kapan ??= x.waktu;
    } else {
      kapan = null;
    }
  }
  return kapan;
}

class GaleriPage extends StatelessWidget {
  const GaleriPage(this.list, {super.key});
  final List<Target> list;

  @override
  Widget build(BuildContext context) {
    final kebeli = [for (final t in list) if (t.sisa == 0) t];
    return Scaffold(
      appBar: AppBar(title: const Text('Sudah Kebeli')),
      body: kebeli.isEmpty
          ? const Center(
              child: Text('🏆\nBelum ada target tercapai.\nAyo nabung!',
                  textAlign: TextAlign.center, style: TextStyle(fontSize: 20)))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: kebeli.length,
              itemBuilder: (_, i) {
                final t = kebeli[i];
                final kapan = tercapaiPada(t);
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutBack,
                  builder: (_, v, c) => Transform.scale(scale: 0.8 + 0.2 * v, child: c),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(children: [
                        RepaintBoundary(
                          child: Container(
                            color: surface,
                            padding: const EdgeInsets.all(12),
                            child: Column(children: [
                        Stack(alignment: Alignment.center, children: [
                          if (t.foto != null)
                            Foto(t.foto!, lebar: double.infinity, tinggi: 220)
                          else
                            SizedBox(
                                height: 220,
                                child: Icon(kategori[t.kategori % kategori.length].$2,
                                    size: 110, color: primary)),
                          // Cap miring di atas foto.
                          Transform.rotate(
                            angle: -0.3,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                              decoration: BoxDecoration(
                                  color: Colors.black54,
                                  border: Border.all(color: gold, width: 4),
                                  borderRadius: BorderRadius.circular(10)),
                              child: const Text('KEBELI!',
                                  style: TextStyle(
                                      fontSize: 34, fontWeight: FontWeight.bold, color: gold)),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 10),
                        Text(t.nama,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        Text(uang(t.nominal), style: const TextStyle(color: accent)),
                        if (kapan != null)
                          Text('Tercapai ${tanggal(kapan).substring(0, 10)}'),
                        const SizedBox(height: 6),
                        const Text('💀 Celengan Target', style: TextStyle(color: primary)),
                            ]),
                          ),
                        ),
                        const SizedBox(height: 8),
                        FilledButton.icon(
                            onPressed: () => Navigator.push(
                                context, MaterialPageRoute(builder: (_) => StoryPage(t))),
                            icon: const Icon(Icons.share),
                            label: const Text('Buat story keren')),
                      ]),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
