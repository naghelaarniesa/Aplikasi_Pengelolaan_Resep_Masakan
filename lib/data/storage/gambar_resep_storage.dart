import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class FotoResepStorage {
  // Menyalin foto ke penyimpanan internal aplikasi.
  Future<String> simpan(String sumberPath) async {
    final direktori = await getApplicationDocumentsDirectory();

    final folderFoto = Directory(
      p.join(direktori.path, 'foto_resep'),
    );

    if (!await folderFoto.exists()) {
      await folderFoto.create(recursive: true);
    }

    final namaFile =
        'resep_${DateTime.now().microsecondsSinceEpoch}'
        '${p.extension(sumberPath)}';

    final tujuan = p.join(folderFoto.path, namaFile);

    final hasil = await File(sumberPath).copy(tujuan);

    return hasil.path;
  }

  // Menghapus foto dari penyimpanan internal.
  Future<void> hapus(String? fotoPath) async {
    if (fotoPath == null) return;

    final file = File(fotoPath);

    if (await file.exists()) {
      await file.delete();
    }
  }
}