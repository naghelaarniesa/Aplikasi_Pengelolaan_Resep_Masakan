typedef BarisResep = Map<String, Object?>;

abstract interface class ResepDataSource {
  // mengambil seluruh data resep
  Future<List<BarisResep>> queryAll();

  // mengambil resep berdasarkan ID
  Future<BarisResep?> queryById(int id);

  // menambahkan resep baru dan mengembalikan ID
  Future<int> insert(BarisResep map);

  // memperbarui data resep
  // mengembalikan true jika ada baris yang berubah, dan false jika ID tidak ada
  Future<bool> update(BarisResep map);

  // menghapus resep berdasarkan ID
  // mengembalikan true jika ada baris yang dihapus, dan false jika ID tidak ada
  Future<bool> delete(int id);
}