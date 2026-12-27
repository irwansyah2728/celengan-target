import 'package:flutter/material.dart';
import '../../models/target_model.dart';

/// Semangat atau sindiran halus, tergantung setoran terakhir.
String ucapanOtomatis(List<Target> list) {
  final setoran = list.expand((t) => t.trx).where((x) => x.jumlah > 0);
  if (setoran.isEmpty) return 'Halo! Setoran pertamamu aku tunggu.';
  final terakhir = setoran.map((x) => x.waktu).reduce((a, b) => a.isAfter(b) ? a : b);
  final jeda = DateUtils.dateOnly(DateTime.now())
      .difference(DateUtils.dateOnly(terakhir))
      .inDays;
  if (jeda <= 0) return 'Mantap, hari ini sudah nabung! 🔥';
  if (jeda <= 2) return 'Hari ini belum setor. Sedikit juga boleh.';
  if (jeda <= 7) return 'Sudah $jeda hari... celenganmu kangen.';
  return '$jeda hari nggak nabung. Targetnya masih mau kebeli? 👀';
}
