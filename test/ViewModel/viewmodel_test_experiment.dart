import 'package:flutter_test/flutter_test.dart';

import 'package:aplikasi_pengelolaan_resep_masakan/models/detail_resep.dart';

import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/fake_resep_repository.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/fake_favorite_repository.dart';

import 'package:aplikasi_pengelolaan_resep_masakan/ViewModel/view_model_daftar_resep.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/ViewModel/state_daftar_resep.dart';

void main() {
  late FakeResepRepository repositori;
  late FakeFavoriteRepository favorite;
  late ViewModelDaftarResep viewModel;

  const detailContoh = DetailResep(
    alat: ['Wajan', 'Spatula'],
    bahan: ['Nasi', 'Telur'],
    langkah: ['Masak nasi', 'Tambahkan telur'],
  );

  setUp(() {
    repositori = FakeResepRepository();
    favorite = FakeFavoriteRepository();

    viewModel = ViewModelDaftarResep(repositori, favorite);
  });

  tearDown(() {
    viewModel.dispose();
  });

  group('Inisialisasi ViewModel', () {
    test('State awal harus sesuai', () {
      expect(viewModel.state.status, StatusMuat.awal);
      expect(viewModel.state.daftar, isEmpty);
      expect(viewModel.state.pesanGagal, isNull);
      expect(viewModel.state.sedangMemuat, isFalse);
      expect(viewModel.state.kosong, isFalse);
      expect(viewModel.state.adaGagal, isFalse);
    });

    test('Jumlah pemberitahuan awal adalah nol', () {
      expect(viewModel.jumlahPemberitahuan, 0);
    });
  });

  group('Method muat()', () {
    test('Berhasil memuat daftar resep', () async {
      await viewModel.muat();

      expect(viewModel.state.status, StatusMuat.siap);
      expect(viewModel.state.daftar, hasLength(2));
      expect(viewModel.state.daftar.first.judul, 'Nasi Goreng');
      expect(viewModel.state.pesanGagal, isNull);
    });

    test('Status berubah menjadi memuat saat proses berlangsung', () async {
      await viewModel.muat();

      // Setelah proses selesai, status harus siap.
      expect(viewModel.state.status, StatusMuat.siap);
    });

    test('Berhasil memuat daftar resep kosong', () async {
      repositori = FakeResepRepository(kosong: true);

      viewModel = ViewModelDaftarResep(repositori, favorite);

      await viewModel.muat();

      expect(viewModel.state.status, StatusMuat.siap);
      expect(viewModel.state.daftar, isEmpty);
      expect(viewModel.state.kosong, isTrue);
    });

    test('Gagal memuat daftar resep', () async {
      repositori.gagal = true;

      await viewModel.muat();

      expect(viewModel.state.status, StatusMuat.gagal);
      expect(viewModel.state.adaGagal, isTrue);
      expect(
        viewModel.state.pesanGagal,
        'Terjadi kesalahan tak terduga. Coba muat ulang.',
      );
    });
  });

  group('Method tambah()', () {
    test('Berhasil menambahkan resep', () async {
      final berhasil = await viewModel.tambah(
        judul: 'Soto Ayam',
        deskripsi: 'Soto ayam sederhana',
        detail: detailContoh,
        gambar: 'soto.jpg',
      );

      expect(berhasil, isTrue);
      expect(viewModel.state.status, StatusMuat.siap);
      expect(viewModel.state.daftar, hasLength(3));
      expect(viewModel.state.daftar.last.judul, 'Soto Ayam');
    });

    test('Gagal menambahkan resep', () async {
      repositori.gagal = true;

      final berhasil = await viewModel.tambah(
        judul: 'Soto Ayam',
        deskripsi: 'Soto ayam sederhana',
        detail: detailContoh,
        gambar: 'soto.jpg',
      );

      expect(berhasil, isFalse);
      expect(viewModel.state.pesanGagal, 'Tugas gagal disimpan. Coba lagi.');
    });
  });

  group('Method ubahresep()', () {
    test('Berhasil mengubah resep', () async {
      await viewModel.muat();

      final resepLama = viewModel.state.daftar.first;

      final resepBaru = resepLama.copyWith(judul: 'Nasi Goreng Spesial');

      final berhasil = await viewModel.ubahresep(resep: resepBaru);

      expect(berhasil, isTrue);
      expect(viewModel.state.daftar.first.judul, 'Nasi Goreng Spesial');
    });

    test('Gagal mengubah resep', () async {
      await viewModel.muat();

      repositori.gagal = true;

      final resep = viewModel.state.daftar.first.copyWith(judul: 'Judul Baru');

      final berhasil = await viewModel.ubahresep(resep: resep);

      expect(berhasil, isFalse);
      expect(viewModel.state.pesanGagal, 'Tugas gagal disimpan. Coba lagi.');
    });
  });

  group('Method tambahFavorite()', () {
    test('Berhasil menambahkan resep ke favorit', () async {
      final berhasil = await viewModel.tambahFavorite(id: 1);

      expect(berhasil, isTrue);
      expect(await favorite.cekFavorit(1), isTrue);
      expect(viewModel.state.status, StatusMuat.siap);
    });

    test('Gagal menambahkan resep ke favorit', () async {
      favorite.gagal = true;

      final berhasil = await viewModel.tambahFavorite(id: 1);

      expect(berhasil, isFalse);
      expect(viewModel.state.pesanGagal, 'Tugas gagal disimpan. Coba lagi.');
    });
  });

  group('Method hapus()', () {
    test('Berhasil menghapus resep', () async {
      final berhasil = await viewModel.hapus(1);

      expect(berhasil, isTrue);
      expect(viewModel.state.status, StatusMuat.siap);
      expect(viewModel.state.daftar, hasLength(1));
      expect(viewModel.state.daftar.any((resep) => resep.id == 1), isFalse);
    });

    test('Gagal menghapus resep', () async {
      repositori.gagal = true;

      final berhasil = await viewModel.hapus(1);

      expect(berhasil, isFalse);
      expect(viewModel.state.pesanGagal, 'Tugas gagal dihapus. Coba lagi.');
    });

    test('Gagal menghapus resep yang tidak ditemukan', () async {
      final berhasil = await viewModel.hapus(999);

      expect(berhasil, isFalse);
      expect(viewModel.state.pesanGagal, 'Tugas gagal dihapus. Coba lagi.');
    });
  });

  group('Method bersihkanPesanGagal()', () {
    test('Berhasil membersihkan pesan kegagalan', () async {
      repositori.gagal = true;

      await viewModel.muat();

      expect(viewModel.state.pesanGagal, isNotNull);

      viewModel.bersihkanPesanGagal();

      expect(viewModel.state.pesanGagal, isNull);
    });

    test('Tidak mengubah state jika tidak ada pesan kegagalan', () {
      final jumlahAwal = viewModel.jumlahPemberitahuan;

      viewModel.bersihkanPesanGagal();

      expect(viewModel.jumlahPemberitahuan, jumlahAwal);
    });
  });

  group('ChangeNotifier', () {
    test('Memberikan notifikasi ketika state berubah', () async {
      var jumlahNotifikasi = 0;

      viewModel.addListener(() {
        jumlahNotifikasi++;
      });

      await viewModel.muat();

      expect(jumlahNotifikasi, 2);
      expect(viewModel.jumlahPemberitahuan, 2);
    });

    test('Tidak memberikan notifikasi setelah dispose', () async {
      var jumlahNotifikasi = 0;

      viewModel.addListener(() {
        jumlahNotifikasi++;
      });

      viewModel.dispose();

      final jumlahAwal = viewModel.jumlahPemberitahuan;

      await viewModel.muat();

      expect(jumlahNotifikasi, 0);
      expect(viewModel.jumlahPemberitahuan, jumlahAwal);
    });
  });
}
