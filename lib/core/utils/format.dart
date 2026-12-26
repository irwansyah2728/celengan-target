import '../services/setelan.dart';

String uang(int n) => Setelan.sembunyi ? 'Rp•••••' : rupiah(n);

String rupiah(int n) =>
    'Rp${n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.')}';

String tanggal(DateTime d) {
  String p(int x) => x.toString().padLeft(2, '0');
  return '${p(d.day)}/${p(d.month)}/${d.year} ${p(d.hour)}:${p(d.minute)}';
}
