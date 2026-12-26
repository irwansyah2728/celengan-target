import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/target_model.dart';
import 'games.dart';
import 'pet.dart';

class GameView extends StatelessWidget {
  const GameView(this.list, {super.key});
  final List<Target> list;

  @override
  Widget build(BuildContext context) => ListView(padding: const EdgeInsets.all(16), children: [
        Pet(list),
        for (final (judul, ikon, game) in <(String, IconData, Widget)>[
          ('Tebak Angka', Icons.question_mark, const TebakAngka()),
          ('Puzzle Geser', Icons.grid_view, const Puzzle()),
          ('Memory Card', Icons.style, const Memori()),
          ('Susun Koin', Icons.layers, const SusunKoin()),
        ])
          Card(
            child: ListTile(
              leading: Icon(ikon, color: gold, size: 32),
              title: Text(judul),
              trailing: const Icon(Icons.play_arrow),
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => Scaffold(
                          appBar: AppBar(title: Text(judul)), body: SafeArea(child: game)))),
            ),
          ),
      ]);
}
