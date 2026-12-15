import '../../models/resep.dart';
import '../../models/detail_resep.dart';

abstract interface class ResepRepository {
  // mengembalikan semua resep
  // jika tidak ada resep, maka akan mengembalikan list kosong
  // kegagalan pengambilan data akan dilemparkan sebagai error/exception dan ditangani oleh viewModel
  Future<List<Resep>> muatSemua();

  // menyimpan resep baru dengan id dan createdAt otomatis
  Future<Resep> tambah({
    required String judul,
    required String deskripsi,
    required DetailResep detail,
    String? gambar,
  });

  // mengganti resep yang memiliki id yang sama dengan resep yang diberikan
  // jika tidak ada resep dengan id yang sama, maka akan dilemparkan BarisTidakAda
  // jika id resep yang diberikan null, maka akan dilemparkan ArgumentError
  Future<void> ubah(Resep resep);

  // menghapus resep yang memiliki id yang sama dengan id yang diberikan
  // jika tidak ada resep dengan id yang sama, maka akan dilemparkan BarisTidakAda
  Future<void> hapus(int id);
}