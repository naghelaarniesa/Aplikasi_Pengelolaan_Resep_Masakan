import 'package:flutter_test/flutter_test.dart';

import 'package:aplikasi_pengelolaan_resep_masakan/data/datasources/memory_favorite_data_source.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/favorite_repository_lokal.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/resep_exceptions.dart';

void main() {
  late MemoryFavoriteDataSource sumber;
  late FavoriteRepositoryLokal repo;

  setUp(() {
    sumber = MemoryFavoriteDataSource();
    repo = FavoriteRepositoryLokal(sumber);
  });

  test('muatSemua mengembalikan list kosong jika belum ada favorit', () async {
    expect(await repo.muatSemua(), isEmpty);
  });

  test('tambah menyimpan favorit dan cekFavorit menjadi true', () async {
    final fav = await repo.tambah(7);

    expect(fav.idResep, 7);
    expect(fav.idFavorite, isNotNull);
    expect(await repo.cekFavorit(7), isTrue);
    expect(await repo.cekFavorit(8), isFalse);
  });

  test('tambah resep yang sudah favorit mengembalikan data lama', () async {
    final pertama = await repo.tambah(7);
    final kedua = await repo.tambah(7);

    expect(kedua, pertama);
    expect(await repo.muatSemua(), hasLength(1));
  });

  test('hapus menghilangkan favorit', () async {
    await repo.tambah(7);

    await repo.hapus(7);

    expect(await repo.cekFavorit(7), isFalse);
    expect(await repo.muatSemua(), isEmpty);
  });

  test('hapus favorit yang tidak ada melempar FavoriteTidakAda', () async {
    expect(() => repo.hapus(7), throwsA(isA<FavoriteTidakAda>()));
  });

  test('hapus satu favorit tidak menghapus favorit lainnya', () async {
    await repo.tambah(1);
    await repo.tambah(2);
    await repo.tambah(3);

    await repo.hapus(2);

    final hasil = await repo.muatSemua();

    expect(hasil, hasLength(2));
    expect(
      hasil.map((item) => item.idResep),
      containsAll([1, 3]),
    );

    expect(await repo.cekFavorit(2), isFalse);
    expect(await repo.cekFavorit(1), isTrue);
    expect(await repo.cekFavorit(3), isTrue);
  });

  test('meneruskan error dari sumber data', () async {
    sumber.gagalSaatMuat = true;

    expect(() => repo.muatSemua(), throwsStateError);
  });

  test('cekFavorit meneruskan error jika sumber gagal memuat', () async {
    sumber.gagalSaatMuat = true;

    expect(
      () => repo.cekFavorit(7),
      throwsStateError,
    );
  });

  test('tambah meneruskan error jika sumber gagal menulis', () async {
    sumber.gagalSaatTulis = true;

    expect(
      () => repo.tambah(7),
      throwsStateError,
    );
  });

  test('hapus meneruskan error jika sumber gagal menulis', () async {
    await repo.tambah(7);

    sumber.gagalSaatTulis = true;

    expect(
      () => repo.hapus(7),
      throwsStateError,
    );
  });
}