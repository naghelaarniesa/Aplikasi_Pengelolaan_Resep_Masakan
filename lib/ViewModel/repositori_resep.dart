import 'resep.dart';

abstract interface class RepositoriResep {
  Future<List<Resep>> muatSemua();

  Future<Resep> tambah({
    required String judul,
    required String deskripsi,
    required String kategori,
    required List<String> alat,
    required List<String> bahan,
    required List<String> langkah,
  });

  Future<void> ubahStatus(Resep tugas);

  Future<void> hapus(String id);
}
