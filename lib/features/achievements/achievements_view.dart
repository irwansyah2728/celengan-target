import 'package:flutter/material.dart';
import '../../core/services/setelan.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/efek.dart';
import '../../shared/widgets/ikon_neon.dart';
import 'galeri_page.dart';
import '../../models/target_model.dart';

const _badge = [
  ('Pemula', 25),
  ('Pejuang', 50),
  ('Master', 75),
  ('Legend', 100),
];

void rayakan(BuildContext context, int i) {
  if (i >= 3 && Setelan.efek) return pecah(context);
  showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        content: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 900),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Image.asset('assets/images/logo.png', width: 180),
            Text('Selamat! Badge ${_badge[i].$1}',
                style: const TextStyle(fontSize: 20, color: gold)),
            Text('Target sudah ${_badge[i].$2}%'),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Mantap')),
        ],
      ),
    );
}

class AchievementsView extends StatelessWidget {
  const AchievementsView(this.list, {super.key});
  final List<Target> list;

  @override
  Widget build(BuildContext context) => Column(children: [
        Card(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: ListTile(
            leading: const IkonNeon(Icons.photo_library_rounded, 2),
            title: const Text('Galeri Sudah Kebeli'),
            subtitle: Text('${list.where((t) => t.sisa == 0).length} target tercapai'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => GaleriPage(list))),
          ),
        ),
        Expanded(child: GridView.count(
        crossAxisCount: 2,
        padding: const EdgeInsets.all(16),
        children: [
          for (final b in _badge)
            Builder(builder: (_) {
              final n = list.where((t) => t.persen * 100 >= b.$2).length;
              return Card(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(n > 0 ? Icons.workspace_premium : Icons.lock,
                      size: 60, color: n > 0 ? gold : Colors.grey),
                  Text('${b.$1} ${b.$2}%'),
                  Text(n > 0 ? '$n target' : 'Terkunci'),
                ]),
              );
            }),
        ],
      )),
      ]);
}
