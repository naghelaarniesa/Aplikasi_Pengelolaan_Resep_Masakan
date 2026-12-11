import 'dart:convert';
import 'detail_resep.dart';

class Resep {
  final int? id;
  final String judul;
  final String deskripsi;
  final DetailResep detail;
  final DateTime createdAt;

  const Resep({
    this.id,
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
  }) {
    return Resep(
      id: id,
      judul: judul ?? this.judul,
      deskripsi: deskripsi ?? this.deskripsi,
      detail: detail ?? this.detail,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // mengubah Map menjadi objek Resep
  factory Resep.fromMap(Map<String, dynamic> json) {
    return Resep(
      id: json['id'] as int?,
      judul: json['judul'] as String,
      deskripsi: json['deskripsi'] as String,
      detail: DetailResep.fromMap(
        jsonDecode(json['detail'] as String)
        as Map<String, dynamic>,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'deskripsi': deskripsi,
      'detail': jsonEncode(detail.toMap()),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}