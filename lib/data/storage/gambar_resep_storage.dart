import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class GambarResepStorage {
  // Menyalin gambar ke penyimpanan internal aplikasi.
  Future<String> simpan(String sumberPath) async {
    final direktori = await getApplicationDocumentsDirectory();

    final folderGambar = Directory(
      p.join(direktori.path, 'gambar_resep'),
    );

    if (!await folderGambar.exists()) {
      await folderGambar.create(recursive: true);
    }

    final namaFile =
        'resep_${DateTime.now().microsecondsSinceEpoch}'
        '${p.extension(sumberPath)}';

    final tujuan = p.join(folderGambar.path, namaFile);

    final hasil = await File(sumberPath).copy(tujuan);

    return hasil.path;
  }

  // Menghapus gambar dari penyimpanan internal.
  Future<void> hapus(String? gambarPath) async {
    if (gambarPath == null) return;

    final file = File(gambarPath);

    if (await file.exists()) {
      await file.delete();
    }
  }
}