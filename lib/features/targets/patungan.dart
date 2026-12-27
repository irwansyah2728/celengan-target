import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/utils/format.dart';
import '../../models/target_model.dart';

const awalan = 'Patungan: ';

/// Rekap per nama, plus tambah setoran teman. Dicatat di HP ini saja.
void bukaPatungan(BuildContext context, Target t, void Function(int, String) catat) {
  var nama = '', jumlah = '';
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (s) {
      final per = <String, int>{};
      for (final x in t.trx) {
        final n = x.catatan.startsWith(awalan) ? x.catatan.substring(awalan.length) : 'Saya';
        per[n] = (per[n] ?? 0) + x.jumlah;
      }
      return Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(s).viewInsets.bottom),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Nabung Bareng', style: TextStyle(fontSize: 20)),
            for (final e in per.entries)
              ListTile(
                  leading: const Icon(Icons.person),
                  title: Text(e.key),
                  trailing: Text(uang(e.value))),
            TextField(
                decoration: const InputDecoration(labelText: 'Nama teman'),
                onChanged: (v) => nama = v),
            const SizedBox(height: 10),
            TextField(
                decoration: const InputDecoration(labelText: 'Jumlah (Rp)'),
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: (v) => jumlah = v),
            const SizedBox(height: 10),
            FilledButton(
                onPressed: () {
                  final j = int.tryParse(jumlah) ?? 0;
                  if (nama.trim().isEmpty || j <= 0) return;
                  Navigator.pop(s);
                  catat(j, '$awalan${nama.trim()}');
                },
                child: const Text('Catat setoran teman')),
          ]),
        ),
      );
    },
  );
}
