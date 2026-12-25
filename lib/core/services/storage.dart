import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/target_model.dart';

class Storage {
  static const _baru = 'data_v2';
  static const _lama = 'data';

  static Future<List<Target>> muat() async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString(_baru);
    if (s != null) {
      return (jsonDecode(s) as List).map((e) => Target.fromJson(e)).toList();
    }
    // Migrasi data aplikasi lama. Key lama sengaja tidak dihapus.
    final lama = p.getString(_lama);
    if (lama == null) return [];
    final d = jsonDecode(lama);
    if ((d['target'] as int) <= 0) return [];
    final list = [
      Target(
        nama: d['nama'],
        nominal: d['target'],
        trx: [
          for (final j in List<int>.from(d['setoran']))
            Trx(j, DateTime.now(), 'Data lama')
        ],
      )
    ];
    await simpan(list);
    return list;
  }

  static Future<void> simpan(List<Target> list) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_baru, jsonEncode(list.map((t) => t.toJson()).toList()));
  }
}
