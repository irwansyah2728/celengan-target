import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/utils/format.dart';
import '../../models/target_model.dart';

/// Form tambah/edit target. Mengembalikan true jika disimpan.
Future<Target?> formTarget(BuildContext context, [Target? lama]) {
  var nama = lama?.nama ?? '';
  var nominal = lama?.nominal.toString() ?? '';
  var deadline = lama?.deadline;
  return showDialog<Target>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, set) => AlertDialog(
        title: Text(lama == null ? 'Tambah target' : 'Edit target'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextFormField(
              initialValue: nama,
              decoration: const InputDecoration(labelText: 'Nama tabungan'),
              onChanged: (v) => nama = v,
            ),
            TextFormField(
              initialValue: nominal,
              decoration: const InputDecoration(labelText: 'Target (Rp)'),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (v) => nominal = v,
            ),
            TextButton.icon(
              icon: const Icon(Icons.event),
              label: Text(deadline == null
                  ? 'Pilih deadline (opsional)'
                  : tanggal(deadline!).substring(0, 10)),
              onPressed: () async {
                final now = DateTime.now();
                final d = await showDatePicker(
                    context: c, firstDate: now, lastDate: DateTime(now.year + 20));
                if (d != null && c.mounted) set(() => deadline = d);
              },
            ),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: const Text('Batal')),
          FilledButton(
            onPressed: () {
              final n = int.tryParse(nominal) ?? 0;
              if (nama.trim().isEmpty || n <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Isi nama dan nominal dengan benar')));
                return;
              }
              Navigator.pop(
                  c,
                  Target(
                      nama: nama.trim(),
                      nominal: n,
                      deadline: deadline,
                      trx: lama?.trx));
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    ),
  );
}
