import 'package:flutter_test/flutter_test.dart';

import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/fake_resep_repository.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/resep_exceptions.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/models/detail_resep.dart';

void main() {
  const detail = DetailResep(alat: ['Wajan'], bahan: ['Nasi'], langkah: ['1. Tumis']);

  test('tambah di FakeResepRepository menyimpan gambar', () async {
    final repo = FakeResepRepository(kosong: true);

    final resep = await repo.tambah(
      judul: 'A',
      deskripsi: 'x',
      detail: detail,
      gambar: '/gambar/a.jpg',
    );

    expect(resep.gambar, '/gambar/a.jpg');
    expect((await repo.muatSemua()).single.gambar, '/gambar/a.jpg');
  });

  test('hapus id yang tidak ada melempar BarisTidakAda', () async {
    final repo = FakeResepRepository(kosong: true);

    expect(() => repo.hapus(1), throwsA(isA<BarisTidakAda>()));
  });

  test('gagal = true membuat muatSemua melempar StateError', () async {
    final repo = FakeResepRepository(gagal: true);

    expect(() => repo.muatSemua(), throwsStateError);
  });
}
