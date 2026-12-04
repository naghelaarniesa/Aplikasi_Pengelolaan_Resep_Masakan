class Resep {
  final String id;
  final String judul;
  final String deskripsi;
  final List<String> alat;
  final List<String> bahan;
  final List<String> langkah;
  final String kategori;
  final bool isFavorite;

  const Resep({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.alat,
    required this.bahan,
    required this.langkah,
    required this.kategori,
    this.isFavorite = false,
  });

  Resep salinDengan({
    String? judul,
    String? deskripsi,
    List<String>? alat,
    List<String>? bahan,
    List<String>? langkah,
    String? kategori,
    bool? isFavorite,
  }) {
    return Resep(
      id: id,
      judul: judul ?? this.judul,
      deskripsi: deskripsi ?? this.deskripsi,
      alat: alat ?? this.alat,
      bahan: bahan ?? this.bahan,
      langkah: langkah ?? this.langkah,
      kategori: kategori ?? this.kategori,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Resep && other.id == id && other.isFavorite == isFavorite);

  @override
  int get hashCode => Object.hash(id, isFavorite);

  @override
  String toString() => 'Resep($id, "$judul", selesai: $isFavorite)';
}
