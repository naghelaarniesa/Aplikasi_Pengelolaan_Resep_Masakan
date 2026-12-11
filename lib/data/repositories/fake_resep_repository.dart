import '../../models/resep.dart';
import '../../models/detail_resep.dart';
import 'resep_repository.dart';

class BarisTidakAda implements Exception {
  const BarisTidakAda(this.id);

  final int id;

  @override
  String toString() => 'BarisTidakAda($id)';
}

class FakeResepRepository implements ResepRepository {
   // data dummy
  FakeResepRepository() {
    _daftarResep.addAll([
      Resep(
        id: 1,
        judul: 'Nasi Goreng',
        deskripsi: 'Nasi goreng sederhana untuk sarapan.',
        detail: DetailResep(
          alat: ['Wajan', 'Spatula', 'Piring'],
          bahan: ['Nasi putih', 'Telur', 'Bawang merah', 'Kecap'],
          langkah: [
            '1. Haluskan bawang merah.',
            '2. Tumis bumbu hingga harum.',
            '3. Masukkan telur dan nasi.',
            '4. Tambahkan kecap lalu aduk rata.',
          ],
        ),
        createdAt: DateTime(2026, 12, 1),
      ),

      Resep(
        id: 2,
        judul: 'Mie Goreng',
        deskripsi: 'Mie goreng rumahan yang praktis.',
        detail: DetailResep(
          alat: ['Wajan', 'Spatula', 'Piring'],
          bahan: ['Mie telur', 'Telur', 'Sawi', 'Kecap'],
          langkah: [
            '1. Rebus mie hingga matang.',
            '2. Tumis bumbu.',
            '3. Masukkan telur dan sawi.',
            '4. Masukkan mie dan kecap, lalu aduk rata.',
          ],
        ),
        createdAt: DateTime(2026, 12, 2),
      ),
    ]);
  }

  // list penyimpanan sementara
  final List<Resep> _daftarResep = [];

  // id otomatis untuk resep berikutnya
  int _idBerikutnya = 3;

  @override
  Future<List<Resep>> muatSemua() async {
    return List.unmodifiable(_daftarResep);
  }

  @override
  Future<Resep> tambah({
    required String judul,
    required String deskripsi,
    required DetailResep detail,
  }) async {
    final resep = Resep(
      id: _idBerikutnya++,
      judul: judul,
      deskripsi: deskripsi,
      detail: detail,
      createdAt: DateTime.now(),
    );

    _daftarResep.add(resep);

    return resep;
  }

  @override
  Future<void> ubah(Resep resep) async {
    if (resep.id == null) {
      throw ArgumentError('ID resep tidak boleh kosong.');
    }

    final index = _daftarResep.indexWhere(
      (item) => item.id == resep.id,
    );

    if (index == -1) {
      throw BarisTidakAda(resep.id!);
    }

    _daftarResep[index] = resep;
  }

  @override
  Future<void> hapus(int id) async {
    final index = _daftarResep.indexWhere(
      (item) => item.id == id,
    );

    if (index == -1) {
      throw BarisTidakAda(id);
    }

    _daftarResep.removeAt(index);
  }
}
