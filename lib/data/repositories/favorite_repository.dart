import '../../models/favorite.dart';

abstract interface class FavoriteRepository {
  // mengembalikan semua resep favorit
  // jika tidak ada resep favorit, maka akan mengembalikan list kosong
  Future<List<Favorite>> muatSemua();

  // memfavoritkan resep id idResep
  // jika sudah difavoritkan, maka akan mengembalikan data favorit yang lama
  Future<Favorite> tambah(int idResep);

  // menghapus resep favorit dengan idResep
  // jika tidak ada resep favorit dengan idResep, maka akan dilemparkan FavoriteTidakAda
  Future<void> hapus(int idResep);

  // mengembalikan true jika resep dengan idResep sudah difavoritkan, false jika belum
  Future<bool> cekFavorit(int idResep);
}