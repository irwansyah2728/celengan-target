import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/kategori.dart';
import '../../core/utils/format.dart';
import '../../models/target_model.dart';
import '../../shared/widgets/foto.dart';

/// Form tambah/edit target. Mengembalikan true jika disimpan.
Future<Target?> formTarget(BuildContext context, [Target? lama]) {
  var nama = lama?.nama ?? '';
  var nominal = lama?.nominal.toString() ?? '';
  var deadline = lama?.deadline;
  var jenis = lama?.kategori ?? 0;
  var foto = lama?.foto;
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
            const SizedBox(height: 16),
            TextFormField(
              initialValue: nominal,
              decoration: const InputDecoration(labelText: 'Target (Rp)'),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (v) => nominal = v,
            ),
            const SizedBox(height: 12),
            Wrap(spacing: 6, children: [
              for (var k = 0; k < kategori.length; k++)
                ChoiceChip(
                  avatar: Icon(kategori[k].$2, size: 18),
                  label: Text(kategori[k].$1),
                  showCheckmark: false,
                  selected: jenis == k,
                  onSelected: (_) => set(() => jenis = k),
                ),
            ]),
            const SizedBox(height: 8),
            if (foto != null) Foto(foto!, lebar: 220, tinggi: 140),
            OutlinedButton.icon(
              icon: const Icon(Icons.add_photo_alternate),
              label: Text(foto == null ? 'Tambah foto impian' : 'Ganti foto'),
              onPressed: () async {
                final f = await pilihFoto();
                if (f != null && c.mounted) set(() => foto = f);
              },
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
                      kategori: jenis,
                      foto: foto,
                      trx: lama?.trx));
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    ),
  );
}
