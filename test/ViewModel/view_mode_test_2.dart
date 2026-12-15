import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Sesuaikan nama package dan lokasi import
import 'package:nama_project/models/resep.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/models/resep.dart';
import 'package:nama_project/models/detail_resep.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/models/detail_resep.dart';
import 'package:nama_project/data/repositories/resep_repository.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/resep_repository.dart';
import 'package:nama_project/data/repositories/favorite_repository.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/favorite_repository.dart';
import 'package:nama_project/viewmodels/view_model_daftar_resep.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/ViewModel/view_model_daftar_resep.dart';
import 'package:nama_project/viewmodels/state_daftar_resep.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/ViewModel/state_daftar_resep.dart';

// Mock repository
class MockResepRepository extends Mock implements ResepRepository {}

class MockFavoriteRepository extends Mock implements FavoriteRepository {}

void main() {
  late MockResepRepository repositori;
  late MockFavoriteRepository favorite;
  late ViewModelDaftarResep viewModel;

  late Resep resep;
  late DetailResep detail;

  setUp(() {
    repositori = MockResepRepository();
    favorite = MockFavoriteRepository();

    viewModel = ViewModelDaftarResep(repositori, favorite);

    detail = const DetailResep(
      alat: ['Wajan', 'Spatula'],
      bahan: ['Nasi', 'Telur', 'Garam'],
      langkah: ['Panaskan minyak', 'Masukkan telur', 'Masukkan nasi'],
    );

    resep = Resep(
      id: 1,
      judul: 'Nasi Goreng',
      deskripsi: 'Nasi goreng sederhana',
      detail: detail,
      createdAt: DateTime(2026, 1, 1),
      gambar: 'nasi_goreng.jpg',
    );
  });

  tearDown(() {
    viewModel.dispose();
  });

  // =========================================
  // TEST MUAT
  // =========================================

  group('muat()', () {
    test('berhasil memuat semua resep', () async {
      when(() => repositori.muatSemua()).thenAnswer((_) async => [resep]);

      await viewModel.muat();

      expect(viewModel.state.status, StatusMuat.siap);
      expect(viewModel.state.daftar, [resep]);
      expect(viewModel.state.daftar.length, 1);
      expect(viewModel.state.pesanGagal, isNull);

      verify(() => repositori.muatSemua()).called(1);
    });

    test('menghasilkan list kosong jika tidak ada resep', () async {
      when(() => repositori.muatSemua()).thenAnswer((_) async => []);

      await viewModel.muat();

      expect(viewModel.state.status, StatusMuat.siap);
      expect(viewModel.state.daftar, isEmpty);
    });

    test('mengubah status menjadi gagal jika terjadi error', () async {
      when(() => repositori.muatSemua()).thenThrow(Exception('Database error'));

      await viewModel.muat();

      expect(viewModel.state.status, StatusMuat.gagal);
      expect(viewModel.state.pesanGagal, isNotNull);
    });
  });

  // =========================================
  // TEST TAMBAH
  // =========================================

  group('tambah()', () {
    test('berhasil menambahkan resep', () async {
      when(
        () => repositori.tambah(
          judul: resep.judul,
          deskripsi: resep.deskripsi,
          detail: detail,
          gambar: 'nasi_goreng.jpg',
        ),
      ).thenAnswer((_) async => resep);

      when(() => repositori.muatSemua()).thenAnswer((_) async => [resep]);

      final hasil = await viewModel.tambah(
        judul: resep.judul,
        deskripsi: resep.deskripsi,
        detail: detail,
        gambar: 'nasi_goreng.jpg',
      );

      expect(hasil, isTrue);
      expect(viewModel.state.status, StatusMuat.siap);
      expect(viewModel.state.daftar, [resep]);

      verify(
        () => repositori.tambah(
          judul: resep.judul,
          deskripsi: resep.deskripsi,
          detail: detail,
          gambar: 'nasi_goreng.jpg',
        ),
      ).called(1);

      verify(() => repositori.muatSemua()).called(1);
    });

    test('gagal menambahkan resep jika repository error', () async {
      when(
        () => repositori.tambah(
          judul: resep.judul,
          deskripsi: resep.deskripsi,
          detail: detail,
          gambar: 'nasi_goreng.jpg',
        ),
      ).thenThrow(Exception('Gagal menyimpan'));

      final hasil = await viewModel.tambah(
        judul: resep.judul,
        deskripsi: resep.deskripsi,
        detail: detail,
        gambar: 'nasi_goreng.jpg',
      );

      expect(hasil, isFalse);
      expect(viewModel.state.pesanGagal, isNotNull);

      verifyNever(() => repositori.muatSemua());
    });
  });

  // =========================================
  // TEST UBAH RESEP
  // =========================================

  group('ubahResep()', () {
    test('berhasil mengubah resep', () async {
      final resepBaru = resep.copyWith(
        judul: 'Nasi Goreng Spesial',
        deskripsi: 'Nasi goreng dengan telur spesial',
      );

      when(() => repositori.ubah(resepBaru)).thenAnswer((_) async {});

      when(() => repositori.muatSemua()).thenAnswer((_) async => [resepBaru]);

      final hasil = await viewModel.ubahResep(resep: resepBaru);

      expect(hasil, isTrue);
      expect(viewModel.state.status, StatusMuat.siap);
      expect(viewModel.state.daftar, [resepBaru]);
      expect(viewModel.state.daftar.first.judul, 'Nasi Goreng Spesial');

      verify(() => repositori.ubah(resepBaru)).called(1);
      verify(() => repositori.muatSemua()).called(1);
    });

    test('gagal mengubah resep jika repository error', () async {
      when(() => repositori.ubah(resep))
          .thenThrow(Exception('Gagal mengubah resep'));

      final hasil = await viewModel.ubahResep(resep: resep);

      expect(hasil, isFalse);
      expect(viewModel.state.pesanGagal, isNotNull);

      verify(() => repositori.ubah(resep)).called(1);
      verifyNever(() => repositori.muatSemua());
    });
  });

  // =========================================
  // TEST FAVORITE
  // =========================================

  group('tambahFavorite()', () {
    test('berhasil menambahkan resep ke favorite', () async {
      when(() => favorite.tambah(1)).thenAnswer((_) async {});

      when(() => repositori.muatSemua()).thenAnswer((_) async => [resep]);

      final hasil = await viewModel.tambahFavorite(id: 1);

      expect(hasil, isTrue);
      expect(viewModel.state.status, StatusMuat.siap);
      expect(viewModel.state.daftar, [resep]);

      verify(() => favorite.tambah(1)).called(1);
      verify(() => repositori.muatSemua()).called(1);
    });

    test('gagal menambahkan favorite jika terjadi error', () async {
      when(() => favorite.tambah(1))
          .thenThrow(Exception('Gagal menambahkan favorite'));

      final hasil = await viewModel.tambahFavorite(id: 1);

      expect(hasil, isFalse);
      expect(viewModel.state.pesanGagal, isNotNull);

      verifyNever(() => repositori.muatSemua());
    });
  });

  // =========================================
  // TEST HAPUS
  // =========================================

  group('hapus()', () {
    test('berhasil menghapus resep', () async {
      when(() => repositori.hapus(1)).thenAnswer((_) async {});

      when(() => repositori.muatSemua()).thenAnswer((_) async => []);

      final hasil = await viewModel.hapus(1);

      expect(hasil, isTrue);
      expect(viewModel.state.status, StatusMuat.siap);
      expect(viewModel.state.daftar, isEmpty);

      verify(() => repositori.hapus(1)).called(1);
      verify(() => repositori.muatSemua()).called(1);
    });

    test('gagal menghapus resep jika terjadi error', () async {
      when(() => repositori.hapus(1)).thenThrow(Exception('Gagal menghapus'));

      final hasil = await viewModel.hapus(1);

      expect(hasil, isFalse);
      expect(viewModel.state.pesanGagal, isNotNull);

      verify(() => repositori.hapus(1)).called(1);
      verifyNever(() => repositori.muatSemua());
    });
  });

  // =========================================
  // TEST BERSIHKAN PESAN GAGAL
  // =========================================

  group('bersihkanPesanGagal()', () {
    test('tidak mengubah state jika pesan gagal null', () {
      final jumlahAwal = viewModel.jumlahPemberitahuan;

      viewModel.bersihkanPesanGagal();

      expect(viewModel.state.pesanGagal, isNull);
      expect(viewModel.jumlahPemberitahuan, jumlahAwal);
    });
  });

  // =========================================
  // TEST NOTIFY LISTENERS
  // =========================================

  group('notifikasi state', () {
    test('memberikan pemberitahuan ketika state berubah', () async {
      when(() => repositori.muatSemua()).thenAnswer((_) async => [resep]);

      var jumlahNotifikasi = 0;

      viewModel.addListener(() {
        jumlahNotifikasi++;
      });

      await viewModel.muat();

      expect(jumlahNotifikasi, 2);
      expect(viewModel.jumlahPemberitahuan, 2);

      viewModel.removeListener(() {
        jumlahNotifikasi++;
      });
    });
  });
}
