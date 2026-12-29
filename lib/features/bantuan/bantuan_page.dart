import 'package:flutter/material.dart';
import '../../shared/widgets/ikon_neon.dart';

const _fitur = [
  (Icons.flag_outlined, 'Buat target', 'Beranda → tombol + Target. Bisa pilih kategori, foto, dan batas waktu.'),
  (Icons.savings_outlined, 'Setor dan tarik', 'Beranda → ketuk target → Setor, Tarik, atau tombol setor cepat.'),
  (Icons.edit_outlined, 'Edit atau hapus', 'Buka target → ikon pensil atau tempat sampah. Ketuk transaksi untuk mengubahnya.'),
  (Icons.group_add_outlined, 'Nabung bareng', 'Buka target → ikon orang di kanan atas. Dicatat di HP ini saja.'),
  (Icons.casino_outlined, 'Roda, amplop, godaan', 'Menu Main → tab Arena.'),
  (Icons.sports_esports_outlined, 'Game dan peliharaan', 'Menu Main → tab Game.'),
  (Icons.bar_chart_rounded, 'Statistik dan riwayat', 'Menu Statistik → grafik dan Riwayat Transaksi.'),
  (Icons.emoji_events_outlined, 'Prestasi dan galeri', 'Menu Prestasi → badge, Galeri Sudah Kebeli, dan story.'),
  (Icons.auto_awesome_outlined, 'Resolusi dan Kilas Balik', 'Menu Prestasi → Resolusi 2027 atau Kilas 2026.'),
  (Icons.person_outline, 'Profil', 'Menu Profil → nama, foto, dan ringkasan tabunganmu.'),
  (Icons.visibility_off_outlined, 'Sembunyikan saldo', 'Beranda → ikon mata di kartu total.'),
  (Icons.fingerprint, 'Kunci sidik jari', 'Ikon gerigi → Kunci sidik jari.'),
  (Icons.backup_outlined, 'Backup data', 'Ikon gerigi → Salin backup atau Pulihkan data. Foto tidak ikut.'),
  (Icons.palette_outlined, 'Tema dan gambar', 'Ikon gerigi → Warna tema dan Gambar beranda.'),
  (Icons.system_update_outlined, 'Update aplikasi', 'Ikon gerigi → Periksa update.'),
];

class BantuanPage extends StatelessWidget {
  const BantuanPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Tentang Aplikasi')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                  'Celengan Target membantu mencatat tabungan untuk barang impianmu. '
                  'Uangnya tetap kamu simpan sendiri; aplikasi ini hanya mencatat, '
                  'bukan bank atau dompet digital. Data tersimpan di HP kamu.'),
            ),
          ),
          for (final (ikon, judul, isi) in _fitur)
            Card(
              child: ListTile(
                  leading: IkonNeon(ikon, 0), title: Text(judul), subtitle: Text(isi)),
            ),
        ]),
      );
}
