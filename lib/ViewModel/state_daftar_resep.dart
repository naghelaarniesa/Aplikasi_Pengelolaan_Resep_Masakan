import '../models/resep.dart';

enum StatusMuat { awal, memuat, siap, gagal }

class StateDaftarResep {
  const StateDaftarResep({
    this.status = StatusMuat.awal,
    this.daftar = const <Resep>[],
    this.pesanGagal,
  });

  final StatusMuat status;

  final List<Resep> daftar;

  final String? pesanGagal;

  bool get sedangMemuat => status == StatusMuat.memuat;

  bool get kosong => status == StatusMuat.siap && daftar.isEmpty;

  bool get adaGagal => status == StatusMuat.gagal;

  StateDaftarResep salinDengan({
    StatusMuat? status,
    List<Resep>? daftar,
    String? pesanGagal,
    bool hapusPesanGagal = false,
  }) {
    return StateDaftarResep(
      status: status ?? this.status,
      daftar: daftar ?? this.daftar,
      pesanGagal: hapusPesanGagal ? null : (pesanGagal ?? this.pesanGagal),
    );
  }

  @override
  String toString() =>
      'StateDaftarTugas(${status.name}, ${daftar.length} item, pesanGagal: $pesanGagal)';
}
