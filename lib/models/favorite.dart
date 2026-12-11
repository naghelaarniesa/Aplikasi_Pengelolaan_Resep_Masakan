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

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Favorite &&
            idFavorite == other.idFavorite &&
            idResep == other.idResep;
  }

  @override
  int get hashCode => Object.hash(idFavorite, idResep);
}