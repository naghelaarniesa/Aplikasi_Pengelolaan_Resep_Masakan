import 'package:flutter_test/flutter_test.dart';

import 'package:aplikasi_pengelolaan_resep_masakan/models/favorite.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/models/resep.dart';

void main() {
  const detail = 'ALAT\nWajan\n\nBAHAN\nNasi\nTelur\n\nLANGKAH\n1. Tumis\n2. Aduk';

  final waktu = DateTime(2026, 12, 13, 10);

  group('Resep', () {
    test('toMap lalu fromMap mempertahankan semua field termasuk gambar', () {
      final resep = Resep(
        id: 3,
        judul: 'Nasi Goreng',
        deskripsi: 'enak',
        detail: detail,
        createdAt: waktu,
        gambar: '/gambar/resep_3.jpg',
      );

      expect(Resep.fromMap(resep.toMap()), resep);
    });

    test('gambar null tetap null setelah toMap dan fromMap', () {
      final resep = Resep(
        judul: 'Nasi Goreng',
        deskripsi: 'enak',
        detail: detail,
        createdAt: waktu,
      );

      final hasil = Resep.fromMap(resep.toMap());

      expect(hasil.id, isNull);
      expect(hasil.gambar, isNull);
    });

    test('copyWith mempertahankan gambar jika tidak diganti', () {
      final resep = Resep(
        judul: 'Nasi Goreng',
        deskripsi: 'enak',
        detail: detail,
        createdAt: waktu,
        gambar: '/gambar/resep_1.jpg',
      );

      expect(resep.copyWith(id: 5).gambar, '/gambar/resep_1.jpg');
    });

    test('dua Resep dengan gambar berbeda tidak sama', () {
      final a = Resep(
        judul: 'A',
        deskripsi: 'x',
        detail: detail,
        createdAt: waktu,
        gambar: '/a.jpg',
      );

      expect(a.copyWith(gambar: '/b.jpg'), isNot(a));
    });

    test('copyWith hapusGambar mengosongkan gambar', () {
      final resep = Resep(
        judul: 'A',
        deskripsi: 'x',
        detail: detail,
        createdAt: waktu,
        gambar: '/a.jpg',
      );

      expect(resep.copyWith(hapusGambar: true).gambar, isNull);
    });

    test('detail disimpan sebagai satu String di toMap', () {
      final resep = Resep(
        judul: 'A',
        deskripsi: 'x',
        detail: detail,
        createdAt: waktu,
      );

      expect(resep.toMap()['detail'], detail);
    });
  });

  group('Favorite', () {
    test('toMap lalu fromMap menghasilkan objek yang sama', () {
      const favorite = Favorite(idFavorite: 1, idResep: 7);

      expect(Favorite.fromMap(favorite.toMap()), favorite);
    });

    test('idFavorite boleh null', () {
      final hasil = Favorite.fromMap({'idFavorite': null, 'idResep': 7});

      expect(hasil.idFavorite, isNull);
      expect(hasil.idResep, 7);
    });
  });
}
