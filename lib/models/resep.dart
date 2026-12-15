import 'detail_resep.dart';

class Resep {
  final int? id;      // id bernilai null selama resep belum disimpan
  final String judul;
  final String deskripsi;
  final DetailResep detail;
  final DateTime createdAt;
  final String? gambar; // opsional, bisa null jika belum ada gambar

  const Resep({
    this.id,
    this.gambar,
    required this.judul,
    required this.deskripsi,
    required this.detail,
    required this.createdAt,
  });

  Resep copyWith({
    int? id,
    String? judul,
    String? deskripsi,
    DetailResep? detail,
    DateTime? createdAt,
    String? gambar,
  }) {
    return Resep(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      deskripsi: deskripsi ?? this.deskripsi,
      detail: detail ?? this.detail,
      createdAt: createdAt ?? this.createdAt,
      gambar: gambar ?? this.gambar,
    );
  }

  // mengubah Map menjadi objek Resep
  // detail dibaca sebagai Map bersarang
  factory Resep.fromMap(Map<String, dynamic> map) {
    return Resep(
      id: map['id'] as int?,
      judul: map['judul'] as String,
      deskripsi: map['deskripsi'] as String,
      detail: DetailResep.fromMap(map['detail'] as Map<String, dynamic>),
      createdAt: DateTime.parse(map['createdAt'] as String),
      gambar: map['gambar'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'deskripsi': deskripsi,
      'detail': detail.toMap(),
      'createdAt': createdAt.toIso8601String(),
      'gambar': gambar,
    };
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is Resep &&
            id == other.id &&
            judul == other.judul &&
            deskripsi == other.deskripsi &&
            detail == other.detail &&
            createdAt == other.createdAt &&
            gambar == other.gambar;
  }

  @override
  int get hashCode => Object.hash(id, judul, deskripsi, detail, createdAt, gambar);

}