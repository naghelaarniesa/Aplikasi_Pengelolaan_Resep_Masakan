import '../../models/favorite.dart';
import 'favorite_repository.dart';

class FavoriteTidakAda implements Exception {
  const FavoriteTidakAda(this.idResep);

  final int idResep;

  @override
  String toString() => 'FavoriteTidakAda($idResep)';
}

class FakeFavoriteRepository implements FavoriteRepository {
  // list penyimpanan sementara
  final List<Favorite> _daftarFavorite = [];

  // ID otomatis untuk data favorite
  int _idFavoriteBerikutnya = 1;

  @override
  Future<List<Favorite>> muatSemua() async {
    return List.unmodifiable(_daftarFavorite);
  }

  @override
  Future<Favorite> tambah(int idResep) async {
    // memeriksa data favorite
    final index = _daftarFavorite.indexWhere(
      (item) => item.idResep == idResep,
    );

    // jika sudah ada, kembalikan data yang lama
    if (index != -1) {
      return _daftarFavorite[index];
    }

    // buat data favorite baru
    final favorite = Favorite(
      idFavorite: _idFavoriteBerikutnya++,
      idResep: idResep,
    );

    _daftarFavorite.add(favorite);

    return favorite;
  }

  @override
  Future<void> hapus(int idResep) async {
    final index = _daftarFavorite.indexWhere(
      (item) => item.idResep == idResep,
    );

    if (index == -1) {
      throw FavoriteTidakAda(idResep);
    }

    _daftarFavorite.removeAt(index);
  }

  @override
  Future<bool> cekFavorit(int idResep) async {
    return _daftarFavorite.any(
      (item) => item.idResep == idResep,
    );
  }
}
