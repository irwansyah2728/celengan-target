class Trx {
  Trx(this.jumlah, this.waktu, [this.catatan = '']);
  final int jumlah; // positif = setor, negatif = tarik
  final DateTime waktu;
  final String catatan;

  Map<String, dynamic> toJson() =>
      {'jumlah': jumlah, 'waktu': waktu.toIso8601String(), 'catatan': catatan};

  factory Trx.fromJson(Map<String, dynamic> j) =>
      Trx(j['jumlah'], DateTime.parse(j['waktu']), j['catatan'] ?? '');
}

class Target {
  Target({required this.nama, required this.nominal, this.deadline, this.kategori = 0, this.foto, List<Trx>? trx})
      : trx = trx ?? [];
  String nama;
  int nominal;
  DateTime? deadline;
  int kategori;
  String? foto;
  final List<Trx> trx;

  int get saldo => trx.fold(0, (a, t) => a + t.jumlah);
  int get sisa => saldo >= nominal ? 0 : nominal - saldo;
  double get persen => nominal <= 0 ? 0 : (saldo / nominal).clamp(0.0, 1.0);

  int? get perHari {
    final d = deadline;
    if (d == null || sisa == 0) return null;
    final now = DateTime.now();
    final hari = DateTime.utc(d.year, d.month, d.day)
        .difference(DateTime.utc(now.year, now.month, now.day))
        .inDays;
    return hari <= 0 ? sisa : (sisa / hari).ceil();
  }

  Map<String, dynamic> toJson() => {
        'nama': nama,
        'kategori': kategori,
        'foto': foto,
        'nominal': nominal,
        'deadline': deadline?.toIso8601String(),
        'trx': trx.map((t) => t.toJson()).toList(),
      };

  factory Target.fromJson(Map<String, dynamic> j) => Target(
        nama: j['nama'],
        kategori: j['kategori'] ?? 0,
        foto: j['foto'],
        nominal: j['nominal'],
        deadline: j['deadline'] == null ? null : DateTime.parse(j['deadline']),
        trx: (j['trx'] as List).map((t) => Trx.fromJson(t)).toList(),
      );
}
