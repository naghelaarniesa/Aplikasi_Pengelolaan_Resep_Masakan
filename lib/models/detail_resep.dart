class DetailResep {
  final List<String> alat;
  final List<String> bahan;
  final List<String> langkah;

  const DetailResep({
    required this.alat,
    required this.bahan,
    required this.langkah,
  });

  factory DetailResep.fromMap(Map<String, dynamic> map) {
    return DetailResep(
      alat: List<String>.from(map['alat']),
      bahan: List<String>.from(map['bahan']),
      langkah: List<String>.from(map['langkah']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'alat': alat,
      'bahan': bahan,
      'langkah': langkah,
    };
  }
}