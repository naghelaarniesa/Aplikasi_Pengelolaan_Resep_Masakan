import '../../models/resep.dart';
import '../../models/detail_resep.dart';

abstract class ResepRepository {
  Future<List<Resep>> muatSemua();

  Future<Resep> tambah({
    required String judul,
    required String deskripsi,
    required DetailResep detail,
  });

  Future<void> ubah(Resep resep);

  Future<void> hapus(int id);
}