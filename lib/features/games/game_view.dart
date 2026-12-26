import 'package:flutter/material.dart';
import '../../models/target_model.dart';
import 'balok.dart';
import 'games.dart';
import 'puzzle.dart';
import 'strategi.dart';
import 'tebak_gambar.dart';
import 'pet.dart';

class GameView extends StatelessWidget {
  const GameView(this.list, {super.key});
  final List<Target> list;

  @override
  Widget build(BuildContext context) {
    const menu = [
      ('Balok Meledak', '🟪', 'Penuhi baris, ledakkan', Color(0xFFB84DFF), BalokMeledak()),
      ('Tebak Gambar', '🖼️', 'Susun hurufnya', Color(0xFFFF4D8D), TebakGambar()),
      ('Susun Puzzle', '🧩', '30 level', Color(0xFF7628D9), Puzzle()),
      ('Memory Card', '🃏', 'Cari pasangannya', Color(0xFF1FA2FF), Memori()),
      ('Tangkap Koin', '🪙', 'Jangan sampai jatuh', Color(0xFFFF9F1C), TangkapKoin()),
      ('Perang Strategi', '🛡️', 'Kelola negara fiktif', Color(0xFF5F7F3F), PerangStrategi()),
    ];
    return ListView(padding: const EdgeInsets.all(16), children: [
      Pet(list),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 0.9,
        children: [
          for (final m in menu)
            Material(
              borderRadius: BorderRadius.circular(26),
              clipBehavior: Clip.antiAlias,
              child: Ink(
                decoration: BoxDecoration(
                    gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [m.$4, const Color(0xFF1B0F33)])),
                child: InkWell(
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => m.$5 is PerangStrategi
                              ? m.$5
                              : Scaffold(
                                  appBar: AppBar(title: Text(m.$1)),
                                  body: SafeArea(child: m.$5)))),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(m.$2, style: const TextStyle(fontSize: 54)),
                    const SizedBox(height: 8),
                    Text(m.$1,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    Text(m.$3, style: const TextStyle(fontSize: 12, color: Colors.white70)),
                  ]),
                ),
              ),
            ),
        ],
      ),
    ]);
  }
}
