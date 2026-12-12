import '../models/detail_resep.dart';

enum StatusMuat { awal, memuat, siap, gagal }

class StateDetailResep {
  const StateDetailResep({
    this.status = StatusMuat.awal,
    this.detail = const <DetailResep>[],
    this.pesanGagal,
  });

  final StatusMuat status;

  final List<DetailResep> detail;

  final String? pesanGagal;

  bool get sedangMemuat => status == StatusMuat.memuat;

  bool get kosong => status == StatusMuat.siap && detail.isEmpty;

  bool get adaGagal => status == StatusMuat.gagal;

  StateDetailResep salinDengan({
    StatusMuat? status,
    List<DetailResep>? detail,
    String? pesanGagal,
    bool hapusPesanGagal = false,
  }) {
    return StateDetailResep(
      status: status ?? this.status,
      detail: detail ?? this.detail,
      pesanGagal: hapusPesanGagal ? null : (pesanGagal ?? this.pesanGagal),
    );
  }

  @override
  String toString() =>
      'StateDetailResep(${status.name}, ${detail.length} item, pesanGagal: $pesanGagal)';
}
