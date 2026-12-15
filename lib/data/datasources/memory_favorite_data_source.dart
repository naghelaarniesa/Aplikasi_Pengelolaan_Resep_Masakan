import 'favorite_data_source.dart';

class MemoryFavoriteDataSource implements FavoriteDataSource {
  // penyimpanan data favorite sementara
  final List<BarisFavorite> _baris = [];

  // ID otomatis untuk data favorite.
  int _idBerikutnya = 1;

  // simulasi kegagalan membaca dan menulis data
  bool gagalSaatMuat = false;
  bool gagalSaatTulis = false;

  @override
  Future<List<BarisFavorite>> queryAll() async {
    if (gagalSaatMuat) {
      throw StateError('Penyimpanan sedang tidak bisa diakses.');
    }

    return _baris.map((baris) => Map<String, Object?>.of(baris)).toList();
  }

  @override
  Future<BarisFavorite?> queryByResepId(int idResep) async {
    if (gagalSaatMuat) {
      throw StateError('Penyimpanan sedang tidak bisa diakses.');
    }

    final index = _baris.indexWhere(
      (baris) => baris['idResep'] == idResep,
    );

    if (index == -1) return null;

    return Map<String, Object?>.of(_baris[index]);
  }

  @override
  Future<BarisFavorite> insert(BarisFavorite map) async {
    if (gagalSaatTulis) {
      throw StateError('Penyimpanan menolak penulisan.');
    }

    final idResep = map['idResep'];

    if (idResep is! int) {
      throw ArgumentError('ID resep harus berupa int.');
    }

    // memeriksa apakah resep sudah difavoritkan
    final index = _baris.indexWhere(
      (baris) => baris['idResep'] == idResep,
    );

    // jika sudah ada, kembalikan data yang lama
    if (index != -1) {
      return Map<String, Object?>.of(_baris[index]);
    }

    // membuat data favorite baru
    final baris = {
      'idFavorite': _idBerikutnya,
      'idResep': idResep,
    };

    _baris.add(baris);
    _idBerikutnya++;

    return Map<String, Object?>.of(baris);
  }

  @override
  Future<bool> delete(int idResep) async {
    if (gagalSaatTulis) {
      throw StateError('Penyimpanan menolak penulisan.');
    }

    final index = _baris.indexWhere(
      (baris) => baris['idResep'] == idResep,
    );

    if (index == -1) return false;

    _baris.removeAt(index);

    return true;
  }

  @override
  Future<bool> exists(int idResep) async {
    if (gagalSaatMuat) {
      throw StateError('Penyimpanan sedang tidak bisa diakses.');
    }

    return _baris.any(
      (baris) => baris['idResep'] == idResep,
    );
  }
}