// exception yang dipakai bersama oleh repository asli dan fake, sehingga
// ViewModel cukup meng-import file ini dan tidak bergantung pada fake

/// dilempar saat resep dengan id tidak ditemukan (ubah atau hapus)
class BarisTidakAda implements Exception {
  const BarisTidakAda(this.id);

  final int id;

  @override
  String toString() => 'BarisTidakAda($id)';
}

/// dilempar saat resep dengan idResep belum difavoritkan (hapus favorit)
class FavoriteTidakAda implements Exception {
  const FavoriteTidakAda(this.idResep);

  final int idResep;

  @override
  String toString() => 'FavoriteTidakAda($idResep)';
}
