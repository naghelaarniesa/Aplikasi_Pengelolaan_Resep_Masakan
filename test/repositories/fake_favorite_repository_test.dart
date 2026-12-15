import 'package:flutter_test/flutter_test.dart';

import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/fake_favorite_repository.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/resep_exceptions.dart';

void main() {
  group('data awal', () {
    test('muatSemua mengembalikan list kosong secara default', () async {
      final repo = FakeFavoriteRepository();

      expect(await repo.muatSemua(), isEmpty);
    });

    test('idResepAwal menjadi favorit dengan idFavorite berurutan', () async {
      final repo = FakeFavoriteRepository(idResepAwal: [10, 20]);

      final hasil = await repo.muatSemua();

      expect(hasil.map((f) => f.idResep), [10, 20]);
      expect(hasil.map((f) => f.idFavorite), [1, 2]);
    });

    test('muatSemua mengembalikan list yang tidak bisa diubah dari luar',
        () async {
      final repo = FakeFavoriteRepository(idResepAwal: [10]);

      final hasil = await repo.muatSemua();

      expect(() => hasil.clear(), throwsUnsupportedError);
    });
  });

  group('tambah', () {
    test('menyimpan favorit baru dan cekFavorit menjadi true', () async {
      final repo = FakeFavoriteRepository();

      final fav = await repo.tambah(7);

      expect(fav.idResep, 7);
      expect(fav.idFavorite, isNotNull);
      expect(await repo.cekFavorit(7), isTrue);
    });

    test('resep berbeda mendapat idFavorite berbeda', () async {
      final repo = FakeFavoriteRepository();

      final a = await repo.tambah(1);
      final b = await repo.tambah(2);

      expect(a.idFavorite, isNot(b.idFavorite));
    });

    test('resep yang sudah favorit mengembalikan data lama tanpa duplikat',
        () async {
      final repo = FakeFavoriteRepository(idResepAwal: [7]);

      final lama = (await repo.muatSemua()).single;
      final hasil = await repo.tambah(7);

      expect(hasil, lama);
      expect(await repo.muatSemua(), hasLength(1));
    });
  });

  group('hapus', () {
    test('menghapus favorit sesuai idResep dan tidak menyentuh yang lain',
        () async {
      final repo = FakeFavoriteRepository(idResepAwal: [1, 2, 3]);

      await repo.hapus(2);

      expect(await repo.cekFavorit(2), isFalse);
      expect(await repo.cekFavorit(1), isTrue);
      expect(await repo.cekFavorit(3), isTrue);
      expect(await repo.muatSemua(), hasLength(2));
    });

    test('melempar FavoriteTidakAda jika resep belum favorit', () async {
      final repo = FakeFavoriteRepository();

      expect(() => repo.hapus(7), throwsA(isA<FavoriteTidakAda>()));
    });
  });

  group('cekFavorit', () {
    test('false untuk resep yang belum difavoritkan', () async {
      final repo = FakeFavoriteRepository(idResepAwal: [1]);

      expect(await repo.cekFavorit(2), isFalse);
    });
  });

  group('simulasi gagal', () {
    test('semua method melempar StateError jika gagal = true', () async {
      final repo = FakeFavoriteRepository(idResepAwal: [1], gagal: true);

      expect(() => repo.muatSemua(), throwsStateError);
      expect(() => repo.tambah(2), throwsStateError);
      expect(() => repo.hapus(1), throwsStateError);
      expect(() => repo.cekFavorit(1), throwsStateError);
    });

    test('gagal bisa dinyalakan setelah repository dipakai', () async {
      final repo = FakeFavoriteRepository();
      await repo.tambah(1);

      repo.gagal = true;

      expect(() => repo.muatSemua(), throwsStateError);
    });
  });
}