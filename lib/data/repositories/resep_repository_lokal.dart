import '../../models/detail_resep.dart';
import '../../models/resep.dart';
import '../datasources/resep_data_source.dart';
import 'resep_exceptions.dart';
import 'resep_repository.dart';

/// Repository asli: memakai [ResepDataSource] (SQLite atau memori) dan
/// bertugas memetakan Map mentah <-> [Resep] serta menerjemahkan
/// "baris tidak ditemukan" menjadi [BarisTidakAda].
class ResepRepositoryLokal implements ResepRepository {
  ResepRepositoryLokal(
    this._sumber, {
    DateTime Function()? sekarang,
  }) : _sekarang = sekarang ?? DateTime.now;

  final ResepDataSource _sumber;
  final DateTime Function() _sekarang;

  @override
  Future<List<Resep>> muatSemua() async {
    final baris = await _sumber.queryAll();
    return baris.map(Resep.fromMap).toList();
  }

  @override
  Future<Resep> tambah({
    required String judul,
    required String deskripsi,
    required DetailResep detail,
    String? gambar,
  }) async {
    final resep = Resep(
      judul: judul,
      deskripsi: deskripsi,
      detail: detail,
      createdAt: _sekarang(),
      gambar: gambar,
    );

    final id = await _sumber.insert(resep.toMap());

    return resep.copyWith(id: id);
  }

  @override
  Future<void> ubah(Resep resep) async {
    final id = resep.id;

    if (id == null) {
      throw ArgumentError('ID resep tidak boleh kosong.');
    }

    final berhasil = await _sumber.update(resep.toMap());

    if (!berhasil) throw BarisTidakAda(id);
  }

  @override
  Future<void> hapus(int id) async {
    final berhasil = await _sumber.delete(id);

    if (!berhasil) throw BarisTidakAda(id);
  }
}
