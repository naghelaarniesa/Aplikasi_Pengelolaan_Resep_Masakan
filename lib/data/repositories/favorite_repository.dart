import '../../models/favorite.dart';

abstract class FavoriteRepository {
  Future<List<Favorite>> muatSemua();

  Future<Favorite> tambah(int idResep);

  Future<void> hapus(int idResep);

  Future<bool> cekFavorit(int idResep);
}