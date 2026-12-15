import '../../models/favorite.dart';
import '../datasources/favorite_data_source.dart';
import 'favorite_repository.dart';
import 'resep_exceptions.dart';

/// Repository asli untuk favorit, memakai [FavoriteDataSource].
class FavoriteRepositoryLokal implements FavoriteRepository {
  FavoriteRepositoryLokal(this._sumber);

  final FavoriteDataSource _sumber;

  @override
  Future<List<Favorite>> muatSemua() async {
    final baris = await _sumber.queryAll();
    return baris.map(Favorite.fromMap).toList();
  }

  @override
  Future<Favorite> tambah(int idResep) async {
    // data sumber meng-handle kasus "sudah ada" dengan mengembalikan yang lama
    final baris = await _sumber.insert({'idResep': idResep});
    return Favorite.fromMap(baris);
  }

  @override
  Future<void> hapus(int idResep) async {
    final berhasil = await _sumber.delete(idResep);

    if (!berhasil) throw FavoriteTidakAda(idResep);
  }

  @override
  Future<bool> cekFavorit(int idResep) => _sumber.exists(idResep);
}