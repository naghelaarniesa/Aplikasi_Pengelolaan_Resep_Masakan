import 'package:aplikasi_pengelolaan_resep_masakan/models/resep.dart';

// Helper
Resep buatResep({int? id = 1, String judul = 'Nasi Goreng'}) {
  return Resep(
    id: id,
    judul: judul,
    deskripsi: 'Deskripsi $judul',
    detail: 'Detail $judul',
    createdAt: DateTime(2024, 1, 1),
  );
}
