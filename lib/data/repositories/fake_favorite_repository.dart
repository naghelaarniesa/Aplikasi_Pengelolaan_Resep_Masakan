import '../../models/favorite.dart';
import 'favorite_repository.dart';
import 'resep_exceptions.dart';

class FakeFavoriteRepository implements FavoriteRepository {
  FakeFavoriteRepository({
    List<int> idResepAwal = const [],
    this.gagal = false,
  }) {
    for (final idResep in idResepAwal) {
      _daftarFavorite.add(
        Favorite(idFavorite: _idFavoriteBerikutnya++, idResep: idResep),
      );
    }
  }

  /// Jika true, semua method melempar [StateError].
  bool gagal;

  // list penyimpanan sementara
  final List<Favorite> _daftarFavorite = [];

  // ID otomatis untuk data favorite
  int _idFavoriteBerikutnya = 1;

  void _periksaGagal() {
    if (gagal) throw StateError('FakeFavoriteRepository: simulasi gagal');
  }

  @override
  Future<List<Favorite>> muatSemua() async {
    _periksaGagal();
    return List.unmodifiable(_daftarFavorite);
  }

  @override
  Future<Favorite> tambah(int idResep) async {
    _periksaGagal();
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
    _periksaGagal();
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
    _periksaGagal();
    return _daftarFavorite.any((item) => item.idResep == idResep);
  }
}