sealed class Kegagalan implements Exception {
  const Kegagalan(this.pesan);

  final String pesan;

  @override
  String toString() => pesan;
}

final class JudulKosong extends Kegagalan {
  const JudulKosong() : super('Judul resep tidak boleh kosong.');
}

final class ResepTidakDitemukan extends Kegagalan {
  const ResepTidakDitemukan(this.id) : super('Resep tidak ditemukan.');

  final String id;
}

final class SumberDataGagal extends Kegagalan {
  const SumberDataGagal([String? keterangan])
    : super(keterangan ?? 'Sumber tidak bisa diakses.');
}

// final class JudulKosong extends Kegagalan {
//   const JudulKosong() : super('Judul resep tidak boleh kosong.');
// }
