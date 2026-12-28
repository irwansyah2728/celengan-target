import 'package:flutter/material.dart';
import '../../models/target_model.dart';
import 'balok.dart';
import 'games.dart';
import 'puzzle.dart';
import 'tebak_gambar.dart';
import 'pet.dart';

class GameView extends StatelessWidget {
  const GameView(this.list, {super.key});
  final List<Target> list;

  @override
  Widget build(BuildContext context) {
    const menu = [
      ('Balok Meledak', '🟪', 'Penuhi baris, ledakkan', Color(0xFF2F80FF), BalokMeledak()),
      ('Tebak Gambar', '🖼️', 'Susun hurufnya', Color(0xFFFF4D8D), TebakGambar()),
      ('Susun Puzzle', '🧩', '30 level', Color(0xFF1C5FD0), Puzzle()),
      ('Memory Card', '🃏', 'Cari pasangannya', Color(0xFF1FA2FF), Memori()),
      ('Tangkap Koin', '🪙', 'Jangan sampai jatuh', Color(0xFFFF9F1C), TangkapKoin()),
    ];
    return ListView(padding: const EdgeInsets.all(16), children: [
      Pet(list),
      for (final m in menu)
        Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => Scaffold(
                        appBar: AppBar(title: Text(m.$1)),
                        body: SafeArea(child: m.$5)))),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: SizedBox(
                width: double.infinity,
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary.withAlpha(35),
                        borderRadius: BorderRadius.circular(14)),
                    child: Text(m.$2, style: const TextStyle(fontSize: 24)),
                  ),
                  const SizedBox(height: 14),
                  Text(m.$1,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(m.$3, style: const TextStyle(color: Colors.white54)),
                ]),
              ),
            ),
          ),
        ),
    ]);
  }
}
