import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

/// Pilih dari galeri, lalu salin ke folder aplikasi supaya tidak hilang.
Future<String?> pilihFoto() async {
  try {
    final x = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 1000, imageQuality: 80);
    if (x == null) return null;
    final dir = await getApplicationDocumentsDirectory();
    final tujuan = '${dir.path}/foto_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await File(x.path).copy(tujuan);
    return tujuan;
  } catch (_) {
    return null;
  }
}

class Foto extends StatelessWidget {
  const Foto(this.path, {super.key, required this.lebar, required this.tinggi});
  final String path;
  final double lebar, tinggi;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Image.file(File(path),
            width: lebar,
            height: tinggi,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => SizedBox(
                width: lebar, height: tinggi, child: const Icon(Icons.broken_image))),
      );
}
