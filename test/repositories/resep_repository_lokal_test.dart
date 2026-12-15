import 'package:flutter_test/flutter_test.dart';

import 'package:aplikasi_pengelolaan_resep_masakan/data/datasources/memory_resep_data_source.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/resep_exceptions.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/resep_repository_lokal.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/models/detail_resep.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/models/resep.dart';

void main() {
  final waktuTetap = DateTime(2026, 12, 13, 10);
  const detail = DetailResep(
    alat: ['Wajan'],
    bahan: ['Nasi', 'Telur'],
    langkah: ['1. Tumis', '2. Aduk'],
  );

  late MemoryResepDataSource sumber;
  late ResepRepositoryLokal repo;

  setUp(() {
    sumber = MemoryResepDataSource();
    repo = ResepRepositoryLokal(sumber, sekarang: () => waktuTetap);
  });

  Future<Resep> tambahContoh([String judul = 'Nasi Goreng']) =>
      repo.tambah(judul: judul, deskripsi: 'enak', detail: detail);

  group('muatSemua', () {
    test('mengembalikan list kosong jika belum ada data', () async {
      expect(await repo.muatSemua(), isEmpty);
    });

    test('memetakan Map dari sumber menjadi Resep lengkap dengan detail',
        () async {
      await tambahContoh();

      final hasil = await repo.muatSemua();

      expect(hasil, hasLength(1));
      expect(hasil.first.judul, 'Nasi Goreng');
      expect(hasil.first.detail, detail);
      expect(hasil.first.createdAt, waktuTetap);
    });

    test('meneruskan error dari sumber data', () async {
      sumber.gagalSaatMuat = true;

      expect(() => repo.muatSemua(), throwsStateError);
    });
  });

  group('tambah', () {
    test('mengisi id otomatis dan createdAt dari jam yang diberikan',
        () async {
      final resep = await tambahContoh();

      expect(resep.id, isNotNull);
      expect(resep.createdAt, waktuTetap);
    });

    test('dua resep mendapat id berbeda', () async {
      final a = await tambahContoh('A');
      final b = await tambahContoh('B');

      expect(a.id, isNot(b.id));
    });

    test('data tersimpan dan bisa dimuat kembali', () async {
      final resep = await tambahContoh();

      expect(await repo.muatSemua(), [resep]);
    });

    test('meneruskan error dari sumber saat menulis', () async {
      sumber.gagalSaatTulis = true;

      expect(() => tambahContoh(), throwsStateError);
    });
  });

  group('ubah', () {
    test('mengganti isi resep dengan id yang sama', () async {
      final resep = await tambahContoh();

      await repo.ubah(resep.copyWith(judul: 'Nasi Goreng Spesial'));

      final hasil = await repo.muatSemua();
      expect(hasil, hasLength(1));
      expect(hasil.first.judul, 'Nasi Goreng Spesial');
    });

    test('melempar BarisTidakAda jika id tidak ada', () async {
      final resep = await tambahContoh();

      expect(
        () => repo.ubah(resep.copyWith(id: 999)),
        throwsA(isA<BarisTidakAda>()),
      );
    });

    test('melempar ArgumentError jika id null', () async {
      final tanpaId = Resep(
        judul: 'X',
        deskripsi: 'Y',
        detail: detail,
        createdAt: waktuTetap,
      );

      expect(() => repo.ubah(tanpaId), throwsArgumentError);
    });

    test('meneruskan error jika sumber gagal menulis', () async {
      final resep = await tambahContoh();

      sumber.gagalSaatTulis = true;

      expect(
        () => repo.ubah(
          resep.copyWith(judul: 'Nasi Goreng Spesial'),
        ),
        throwsStateError,
      );
    });
  });

  group('gambar', () {
    test('tambah dengan gambar mengembalikan dan menyimpan path gambar',
        () async {
      final resep = await repo.tambah(
        judul: 'Nasi Goreng',
        deskripsi: 'enak',
        detail: detail,
        gambar: '/gambar/resep_1.jpg',
      );

      expect(resep.gambar, '/gambar/resep_1.jpg');

      final hasil = await repo.muatSemua();
      expect(hasil.first.gambar, '/gambar/resep_1.jpg');
    });

    test('tambah tanpa gambar menghasilkan gambar null', () async {
      final resep = await tambahContoh();

      expect(resep.gambar, isNull);
      expect((await repo.muatSemua()).first.gambar, isNull);
    });

    test('ubah judul tidak menghilangkan gambar', () async {
      final resep = await repo.tambah(
        judul: 'Nasi Goreng',
        deskripsi: 'enak',
        detail: detail,
        gambar: '/gambar/resep_1.jpg',
      );

      await repo.ubah(resep.copyWith(judul: 'Nasi Goreng Spesial'));

      final hasil = await repo.muatSemua();
      expect(hasil.first.judul, 'Nasi Goreng Spesial');
      expect(hasil.first.gambar, '/gambar/resep_1.jpg');
    });

    test('ubah dapat mengganti gambar', () async {
      final resep = await repo.tambah(
        judul: 'Nasi Goreng',
        deskripsi: 'enak',
        detail: detail,
        gambar: '/gambar/lama.jpg',
      );

      await repo.ubah(resep.copyWith(gambar: '/gambar/baru.jpg'));

      expect((await repo.muatSemua()).first.gambar, '/gambar/baru.jpg');
    });
  });

  group('hapus', () {
    test('menghapus resep sesuai id', () async {
      final a = await tambahContoh('A');
      final b = await tambahContoh('B');

      await repo.hapus(a.id!);

      expect(await repo.muatSemua(), [b]);
    });

    test('melempar BarisTidakAda jika id tidak ada', () async {
      expect(() => repo.hapus(42), throwsA(isA<BarisTidakAda>()));
    });

    test('meneruskan error jika sumber gagal menulis', () async {
      final resep = await tambahContoh();

      sumber.gagalSaatTulis = true;

      expect(
        () => repo.hapus(resep.id!),
        throwsStateError,
      );
    });
  });
}