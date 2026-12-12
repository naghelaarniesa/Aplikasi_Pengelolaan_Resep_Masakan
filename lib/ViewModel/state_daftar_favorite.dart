import '../models/favorite.dart';

enum StatusMuat { awal, memuat, siap, gagal }

class StatedaftarFavorite {
  const StatedaftarFavorite({
    this.status = StatusMuat.awal,
    this.favorite = const <Favorite>[],
    this.pesanGagal,
  });

  final StatusMuat status;

  final List<Favorite> favorite;

  final String? pesanGagal;

  bool get sedangMemuat => status == StatusMuat.memuat;

  bool get kosong => status == StatusMuat.siap && favorite.isEmpty;

  bool get adaGagal => status == StatusMuat.gagal;

  StatedaftarFavorite salinDengan({
    StatusMuat? status,
    List<Favorite>? favorite,
    String? pesanGagal,
    bool hapusPesanGagal = false,
  }) {
    return StatedaftarFavorite(
      status: status ?? this.status,
      favorite: favorite ?? this.favorite,
      pesanGagal: hapusPesanGagal ? null : (pesanGagal ?? this.pesanGagal),
    );
  }

  @override
  String toString() =>
      'StateDaftarFavorite(${status.name}, ${favorite.length} item, pesanGagal: $pesanGagal)';
}
