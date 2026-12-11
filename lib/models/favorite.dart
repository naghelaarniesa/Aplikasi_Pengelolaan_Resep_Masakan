class Favorite {
  final int? idFavorite;
  final int idResep;

  const Favorite({
    this.idFavorite,
    required this.idResep,
  });

  factory Favorite.fromMap(Map<String, dynamic> map) {
    return Favorite(
      idFavorite: map['idFavorite'] as int?,
      idResep: map['idResep'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'idFavorite': idFavorite,
      'idResep': idResep,
    };
  }
}