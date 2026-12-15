import 'resep_data_source.dart';

class MemoryResepDataSource implements ResepDataSource {
  // penyimpanan data resep sementara
  final List<BarisResep> _baris = [];

  // ID otomatis untuk resep berikutnya
  int _idBerikutnya = 1;

  // simulasi kegagalan membaca dan menulis data
  bool gagalSaatMuat = false;
  bool gagalSaatTulis = false;

  // mengambil seluruh data resep
  @override
  Future<List<BarisResep>> queryAll() async {
    if (gagalSaatMuat) {
      throw StateError('Penyimpanan sedang tidak bisa diakses.');
    }

    return _baris.map(_salinBaris).toList();
  }

  // mengambil resep berdasarkan ID
  @override
  Future<BarisResep?> queryById(int id) async {
    if (gagalSaatMuat) {
      throw StateError('Penyimpanan sedang tidak bisa diakses.');
    }

    final index = _baris.indexWhere((baris) => baris['id'] == id);

    if (index == -1) return null;

    return _salinBaris(_baris[index]);
  }

  // menambahkan resep baru
  @override
  Future<int> insert(BarisResep map) async {
    if (gagalSaatTulis) {
      throw StateError('Penyimpanan menolak penulisan.');
    }

    final id = _idBerikutnya++;

    _baris.add(_salinBaris({...map, 'id': id}));

    return id;
  }

  // memperbarui resep
  @override
  Future<bool> update(BarisResep map) async {
    if (gagalSaatTulis) {
      throw StateError('Penyimpanan menolak penulisan.');
    }

    final id = map['id'];

    if (id is! int) {
      throw ArgumentError('ID resep harus berupa int.');
    }

    final index = _baris.indexWhere((baris) => baris['id'] == id);

    if (index == -1) return false;

    _baris[index] = _salinBaris(map);

    return true;
  }

  // menghapus resep berdasarkan ID
  @override
  Future<bool> delete(int id) async {
    if (gagalSaatTulis) {
      throw StateError('Penyimpanan menolak penulisan.');
    }

    final index = _baris.indexWhere((baris) => baris['id'] == id);

    if (index == -1) return false;

    _baris.removeAt(index);

    return true;
  }

  // membuat salinan data agar data internal tidak berubah
  // ketika Map atau List dari luar dimodifikasi.
  BarisResep _salinBaris(BarisResep baris) {
    final hasil = Map<String, Object?>.of(baris);

    final detail = baris['detail'];

    if (detail is Map) {
      hasil['detail'] = <String, Object?>{
        'alat': List<String>.from(detail['alat'] as List),
        'bahan': List<String>.from(detail['bahan'] as List),
        'langkah': List<String>.from(detail['langkah'] as List),
      };
    }

    return hasil;
  }
}