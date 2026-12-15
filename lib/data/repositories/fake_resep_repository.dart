import '../../models/resep.dart';
import '../../models/detail_resep.dart';
import 'resep_repository.dart';
import 'resep_exceptions.dart';


class FakeResepRepository implements ResepRepository {
  FakeResepRepository({
    bool kosong = false,
    this.gagal = false,
    DateTime Function()? sekarang,
  }) : _sekarang = sekarang ?? DateTime.now {
    if (!kosong) {
      _daftarResep.addAll(_dataAwal());
    }
    // id berikutnya = id terbesar + 1
    _idBerikutnya = _daftarResep.fold<int>(
      0,
      (maks, r) => (r.id ?? 0) > maks ? r.id! : maks,
    ) + 1;
  }

  bool gagal;

  final DateTime Function() _sekarang;

  // list penyimpanan sementara
  final List<Resep> _daftarResep = [];

  // id otomatis untuk resep berikutnya
  late int _idBerikutnya;

  void _periksaGagal() {
    if (gagal) throw StateError('FakeResepRepository: simulasi gagal');
  }

  @override
  Future<List<Resep>> muatSemua() async {
    _periksaGagal();
    return List.unmodifiable(_daftarResep);
  }

  @override
  Future<Resep> tambah({
    required String judul,
    required String deskripsi,
    required DetailResep detail,
    String? gambar,
  }) async {
    _periksaGagal();
    final resep = Resep(
      id: _idBerikutnya++,
      judul: judul,
      deskripsi: deskripsi,
      detail: detail,
      createdAt: _sekarang(),
      gambar: gambar,
    );

    _daftarResep.add(resep);

    return resep;
  }

  @override
  Future<void> ubah(Resep resep) async {
    _periksaGagal();
    if (resep.id == null) {
      throw ArgumentError('ID resep tidak boleh kosong.');
    }

    final index = _daftarResep.indexWhere((item) => item.id == resep.id);

    if (index == -1) {
      throw BarisTidakAda(resep.id!);
    }

    _daftarResep[index] = resep;
  }

  @override
  Future<void> hapus(int id) async {
    _periksaGagal();
    final index = _daftarResep.indexWhere((item) => item.id == id);

    if (index == -1) {
      throw BarisTidakAda(id);
    }

    _daftarResep.removeAt(index);
  }

  // data dummy
  static List<Resep> _dataAwal() => [
        Resep(
          id: 1,
          judul: 'Nasi Goreng',
          deskripsi: 'Nasi goreng sederhana untuk sarapan.',
          detail: const DetailResep(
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
          detail: const DetailResep(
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
      ];
}