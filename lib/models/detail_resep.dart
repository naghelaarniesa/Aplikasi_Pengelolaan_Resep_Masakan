class DetailResep {
  final List<String> alat;
  final List<String> bahan;
  final List<String> langkah;

  const DetailResep({
    required this.alat,
    required this.bahan,
    required this.langkah,
  });

  DetailResep copyWith({
    List<String>? alat,
    List<String>? bahan,
    List<String>? langkah,
  }) {
    return DetailResep(
      alat: alat ?? this.alat,
      bahan: bahan ?? this.bahan,
      langkah: langkah ?? this.langkah,
    );
  }

  // mengubah Map menjadi DetailResep
  factory DetailResep.fromMap(Map<String, dynamic> map) {
    return DetailResep(
      alat: _daftarString(map, 'alat'),
      bahan: _daftarString(map, 'bahan'),
      langkah: _daftarString(map, 'langkah'),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'alat': alat,
      'bahan': bahan,
      'langkah': langkah,
    };
  }

  static List<String> _daftarString(Map<String, dynamic> map, String kunci) {
    final nilai = map[kunci];
    if (nilai is! List || !nilai.every((item) => item is String)) {
      throw FormatException(
        'Kunci "$kunci" pada detail resep harus berupa list <String>, '
        'tetapi ditemukan: $nilai',
      );
    }
    return List<String>.from(nilai);
  }

  // Dua DetailResep dianggap sama jika isi ketiga list-nya sama.
  // Berguna agar expect(hasil, DetailResep(...)) bisa dipakai di unit test.
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is DetailResep &&
            _samaList(alat, other.alat) &&
            _samaList(bahan, other.bahan) &&
            _samaList(langkah, other.langkah);
  }

  @override
  int get hashCode => Object.hash(
        Object.hashAll(alat),
        Object.hashAll(bahan),
        Object.hashAll(langkah),
      );

  static bool _samaList(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}