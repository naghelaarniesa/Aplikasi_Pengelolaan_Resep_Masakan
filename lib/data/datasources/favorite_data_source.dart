typedef BarisFavorite = Map<String, Object?>;

abstract interface class FavoriteDataSource {
  // mengambil seluruh data favorite
  Future<List<BarisFavorite>> queryAll();

  // mengambil data favorite berdasarkan ID resep
  Future<BarisFavorite?> queryByResepId(int idResep);

  // menambahkan data favorite
  Future<BarisFavorite> insert(BarisFavorite map);

  // menghapus data favorite berdasarkan ID resep
  Future<bool> delete(int idResep);

  // memeriksa apakah resep sudah difavoritkan
  Future<bool> exists(int idResep);
}