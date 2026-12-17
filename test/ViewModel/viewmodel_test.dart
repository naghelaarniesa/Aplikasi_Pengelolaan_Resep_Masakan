import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'fake_repository.dart';
import 'helper.dart';

import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/resep_exceptions.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/ViewModel/kegagalan.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/ViewModel/state_daftar_favorite.dart'
    as state_favori;
import 'package:aplikasi_pengelolaan_resep_masakan/ViewModel/state_daftar_resep.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/ViewModel/view_model_daftar_resep.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/models/resep.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/models/favorite.dart';

const String pesanTakTerduga =
    'Terjadi kesalahan tak terduga. Coba muat ulang.';

void main() {
  late FakeResepRepository repoResep;
  late FakeFavoriteRepository repoFav;
  late ViewModelDaftarResep vm;

  setUp(() {
    repoResep = FakeResepRepository();
    repoFav = FakeFavoriteRepository();
    vm = ViewModelDaftarResep(repoResep, repoFav);
  });

  group('state awal', () {
    test('state resep dan favorite berstatus awal, kosong, tanpa pesan', () {
      expect(vm.state.status, StatusMuat.awal);
      expect(vm.state.daftar, isEmpty);
      expect(vm.state.pesanGagal, isNull);

      expect(vm.statefav.status, state_favori.StatusMuat.awal);
      expect(vm.statefav.favorite, isEmpty);
      expect(vm.statefav.pesanGagal, isNull);

      expect(vm.jumlahPemberitahuan, 0);
    });

    test('flag turunan state awal bernilai false', () {
      expect(vm.state.sedangMemuat, isFalse);
      expect(vm.state.kosong, isFalse);
      expect(vm.state.adaGagal, isFalse);
    });
  });

  group('muat()', () {
    test('sukses: status berubah memuat -> siap dan daftar terisi', () async {
      repoResep.data = [buatResep(id: 1), buatResep(id: 2, judul: 'Soto')];

      final statusDiamati = <StatusMuat>[];
      vm.addListener(() => statusDiamati.add(vm.state.status));

      await vm.muat();

      expect(statusDiamati, [StatusMuat.memuat, StatusMuat.siap]);
      expect(vm.state.daftar, hasLength(2));
      expect(vm.state.daftar.first.judul, 'Nasi Goreng');
      expect(vm.state.pesanGagal, isNull);
      expect(vm.jumlahPemberitahuan, 2);
      expect(repoResep.jumlahMuat, 1);
    });

    test('sukses dengan data kosong: kosong bernilai true', () async {
      await vm.muat();

      expect(vm.state.status, StatusMuat.siap);
      expect(vm.state.kosong, isTrue);
    });

    test('selama proses berjalan sedangMemuat bernilai true', () async {
      final completer = Completer<List<Resep>>();
      repoResep.penahanMuat = completer;

      final future = vm.muat();
      expect(vm.state.sedangMemuat, isTrue);

      completer.complete([buatResep()]);
      await future;

      expect(vm.state.sedangMemuat, isFalse);
      expect(vm.state.status, StatusMuat.siap);
    });

    test('Kegagalan: status gagal dengan pesan dari Kegagalan', () async {
      repoResep.errorMuat = const SumberDataGagal('Database rusak.');

      await vm.muat();

      expect(vm.state.status, StatusMuat.gagal);
      expect(vm.state.adaGagal, isTrue);
      expect(vm.state.pesanGagal, 'Database rusak.');
      expect(vm.state.daftar, isEmpty);
    });

    test('Kegagalan tanpa keterangan memakai pesan bawaan', () async {
      repoResep.errorMuat = const SumberDataGagal();

      await vm.muat();

      expect(vm.state.pesanGagal, 'Sumber tidak bisa diakses.');
    });

    test('exception lain: status gagal dengan pesan tak terduga', () async {
      repoResep.errorMuat = StateError('boom');

      await vm.muat();

      expect(vm.state.status, StatusMuat.gagal);
      expect(vm.state.pesanGagal, pesanTakTerduga);
    });

    test('memuat ulang setelah gagal menghapus pesan gagal', () async {
      repoResep.errorMuat = const SumberDataGagal('Gagal');
      await vm.muat();
      expect(vm.state.adaGagal, isTrue);

      repoResep.errorMuat = null;
      repoResep.data = [buatResep()];
      await vm.muat();

      expect(vm.state.status, StatusMuat.siap);
      expect(vm.state.pesanGagal, isNull);
      expect(vm.state.daftar, hasLength(1));
    });
  });

  group('muatFavorite()', () {
    test('sukses: status memuat -> siap dan favorite terisi', () async {
      repoFav.data = [const Favorite(idFavorite: 1, idResep: 10)];

      final statusDiamati = <state_favori.StatusMuat>[];
      vm.addListener(() => statusDiamati.add(vm.statefav.status));

      await vm.muatFavorite();

      expect(statusDiamati, [
        state_favori.StatusMuat.memuat,
        state_favori.StatusMuat.siap,
      ]);
      expect(vm.statefav.favorite, hasLength(1));
      expect(vm.statefav.favorite.first.idResep, 10);
      expect(vm.jumlahPemberitahuan, 2);
    });

    test('sukses dengan data kosong: kosong bernilai true', () async {
      await vm.muatFavorite();

      expect(vm.statefav.kosong, isTrue);
    });

    test('Kegagalan: status gagal dengan pesan dari Kegagalan', () async {
      repoFav.errorMuat = const SumberDataGagal('Favorit rusak.');

      await vm.muatFavorite();

      expect(vm.statefav.status, state_favori.StatusMuat.gagal);
      expect(vm.statefav.adaGagal, isTrue);
      expect(vm.statefav.pesanGagal, 'Favorit rusak.');
    });

    test('exception lain: status gagal dengan pesan tak terduga', () async {
      repoFav.errorMuat = Exception('boom');

      await vm.muatFavorite();

      expect(vm.statefav.status, state_favori.StatusMuat.gagal);
      expect(vm.statefav.pesanGagal, pesanTakTerduga);
    });

    test('tidak mengubah state resep', () async {
      await vm.muatFavorite();

      expect(vm.state.status, StatusMuat.awal);
    });
  });

  group('tambah()', () {
    test(
      'sukses: mengirim argumen ke repository, memuat ulang, return true',
      () async {
        final hasil = await vm.tambah(
          judul: 'Rendang',
          deskripsi: 'Masakan Padang',
          detail: 'Langkah-langkah',
          gambar: 'rendang.png',
        );

        expect(hasil, isTrue);
        expect(repoResep.jumlahTambah, 1);
        expect(repoResep.argumenTambahTerakhir, {
          'judul': 'Rendang',
          'deskripsi': 'Masakan Padang',
          'detail': 'Langkah-langkah',
          'gambar': 'rendang.png',
        });
        expect(repoResep.jumlahMuat, 1);
        expect(vm.state.status, StatusMuat.siap);
        expect(vm.state.daftar.single.judul, 'Rendang');
      },
    );

    test(
      'gagal dengan Kegagalan: return false, pesan terisi, data tetap',
      () async {
        repoResep.data = [buatResep()];
        await vm.muat();

        repoResep.errorTambah = const JudulKosong();
        final hasil = await vm.tambah(
          judul: '',
          deskripsi: 'd',
          detail: 'x',
          gambar: '',
        );

        expect(hasil, isFalse);
        expect(vm.state.pesanGagal, 'Judul resep tidak boleh kosong.');
        expect(vm.state.status, StatusMuat.siap);
        expect(vm.state.daftar, hasLength(1));
        expect(
          repoResep.jumlahMuat,
          1,
          reason: 'tidak memuat ulang saat gagal',
        );
      },
    );

    test('gagal dengan exception lain: pesan generik', () async {
      repoResep.errorTambah = StateError('boom');

      final hasil = await vm.tambah(
        judul: 'A',
        deskripsi: 'B',
        detail: 'C',
        gambar: 'D',
      );

      expect(hasil, isFalse);
      expect(vm.state.pesanGagal, 'Tugas gagal disimpan. Coba lagi.');
    });
  });

  group('ubahresep()', () {
    test('sukses: memperbarui data, memuat ulang, return true', () async {
      repoResep.data = [buatResep(id: 1)];
      await vm.muat();

      final diubah = vm.state.daftar.first.copyWith(judul: 'Judul Baru');
      final hasil = await vm.ubahresep(resep: diubah);

      expect(hasil, isTrue);
      expect(repoResep.resepUbahTerakhir, diubah);
      expect(vm.state.daftar.single.judul, 'Judul Baru');
      expect(vm.state.pesanGagal, isNull);
    });

    test('BarisTidakAda: return false dan pesan berisi toString', () async {
      final hasil = await vm.ubahresep(resep: buatResep(id: 99));

      expect(hasil, isFalse);
      expect(vm.state.pesanGagal, 'BarisTidakAda(99)');
    });

    test('exception lain: pesan generik', () async {
      repoResep.errorUbah = ArgumentError('ID resep tidak boleh kosong.');

      final hasil = await vm.ubahresep(resep: buatResep(id: null));

      expect(hasil, isFalse);
      expect(vm.state.pesanGagal, 'Tugas gagal disimpan. Coba lagi.');
    });
  });

  group('hapus()', () {
    test('sukses: menghapus dan memuat ulang, return true', () async {
      repoResep.data = [buatResep(id: 1), buatResep(id: 2, judul: 'Soto')];
      await vm.muat();

      final hasil = await vm.hapus(1);

      expect(hasil, isTrue);
      expect(repoResep.idHapusTerakhir, 1);
      expect(vm.state.daftar.map((r) => r.id), [2]);
    });

    test('BarisTidakAda: return false dan pesan berisi toString', () async {
      final hasil = await vm.hapus(42);

      expect(hasil, isFalse);
      expect(vm.state.pesanGagal, 'BarisTidakAda(42)');
    });

    test('exception lain: pesan generik hapus', () async {
      repoResep.errorHapus = StateError('boom');

      final hasil = await vm.hapus(1);

      expect(hasil, isFalse);
      expect(vm.state.pesanGagal, 'Tugas gagal dihapus. Coba lagi.');
    });
  });

  group('tambahFavorite()', () {
    test('sukses: menambah favorit dan memuat ulang daftar favorite', () async {
      final hasil = await vm.tambahFavorite(id: 7);

      expect(hasil, isTrue);
      expect(repoFav.idTambahTerakhir, 7);
      expect(repoFav.jumlahMuat, 1);
      expect(vm.statefav.status, state_favori.StatusMuat.siap);
      expect(vm.statefav.favorite.single.idResep, 7);
    });

    test('menambah resep yang sama dua kali tidak membuat duplikat', () async {
      await vm.tambahFavorite(id: 7);
      await vm.tambahFavorite(id: 7);

      expect(vm.statefav.favorite, hasLength(1));
    });

    test('BarisTidakAda: return false dan pesan di state favorite', () async {
      repoFav.errorTambah = const BarisTidakAda(5);

      final hasil = await vm.tambahFavorite(id: 5);

      expect(hasil, isFalse);
      expect(vm.statefav.pesanGagal, 'BarisTidakAda(5)');
      expect(
        vm.state.pesanGagal,
        isNull,
        reason: 'state resep tidak boleh ikut berubah',
      );
      expect(repoFav.jumlahMuat, 0, reason: 'tidak memuat ulang saat gagal');
    });

    test('exception lain: pesan generik di state favorite', () async {
      repoFav.errorTambah = StateError('boom');

      final hasil = await vm.tambahFavorite(id: 5);

      expect(hasil, isFalse);
      expect(vm.statefav.pesanGagal, 'Tugas gagal disimpan. Coba lagi.');
      expect(vm.state.pesanGagal, isNull);
    });

    test(
      'gagal mempertahankan status dan daftar favorite sebelumnya',
      () async {
        repoFav.data = [const Favorite(idFavorite: 1, idResep: 10)];
        await vm.muatFavorite();

        repoFav.errorTambah = StateError('boom');
        await vm.tambahFavorite(id: 20);

        expect(vm.statefav.status, state_favori.StatusMuat.siap);
        expect(vm.statefav.favorite, hasLength(1));
        expect(vm.statefav.pesanGagal, isNotNull);
      },
    );

    test('gagal memberi tepat satu notifikasi', () async {
      repoFav.errorTambah = StateError('boom');

      await vm.tambahFavorite(id: 5);

      expect(vm.jumlahPemberitahuan, 1);
    });
  });

  group('hapusfav()', () {
    test('sukses: menghapus favorit dan memuat ulang', () async {
      repoFav.data = [
        const Favorite(idFavorite: 1, idResep: 10),
        const Favorite(idFavorite: 2, idResep: 20),
      ];
      await vm.muatFavorite();

      final hasil = await vm.hapusfav(10);

      expect(hasil, isTrue);
      expect(repoFav.idHapusTerakhir, 10);
      expect(vm.statefav.favorite.map((f) => f.idResep), [20]);
    });

    test(
      'FavoriteTidakAda: return false dan pesan di state favorite',
      () async {
        final hasil = await vm.hapusfav(99);

        expect(hasil, isFalse);
        expect(vm.statefav.pesanGagal, 'FavoriteTidakAda(99)');
        expect(
          vm.state.pesanGagal,
          isNull,
          reason: 'state resep tidak boleh ikut berubah',
        );
      },
    );

    test('exception lain: pesan generik hapus di state favorite', () async {
      repoFav.errorHapus = StateError('boom');

      final hasil = await vm.hapusfav(1);

      expect(hasil, isFalse);
      expect(vm.statefav.pesanGagal, 'Tugas gagal dihapus. Coba lagi.');
      expect(vm.state.pesanGagal, isNull);
    });

    test(
      'gagal mempertahankan status dan daftar favorite sebelumnya',
      () async {
        repoFav.data = [const Favorite(idFavorite: 1, idResep: 10)];
        await vm.muatFavorite();

        await vm.hapusfav(999); // FavoriteTidakAda

        expect(vm.statefav.status, state_favori.StatusMuat.siap);
        expect(vm.statefav.favorite, hasLength(1));
        expect(vm.statefav.pesanGagal, 'FavoriteTidakAda(999)');
      },
    );

    test('berhasil setelah gagal: pesan gagal favorite hilang', () async {
      repoFav.data = [const Favorite(idFavorite: 1, idResep: 10)];
      await vm.hapusfav(999); // gagal, pesan terisi
      expect(vm.statefav.pesanGagal, isNotNull);

      final hasil = await vm.hapusfav(10); // sukses -> muatFavorite()

      expect(hasil, isTrue);
      expect(vm.statefav.pesanGagal, isNull);
      expect(vm.statefav.kosong, isTrue);
    });
  });

  group('bersihkanPesanGagal()', () {
    test('menghapus pesan gagal dan memberi notifikasi', () async {
      await vm.hapus(1); // memicu BarisTidakAda -> pesanGagal terisi
      expect(vm.state.pesanGagal, isNotNull);

      final sebelum = vm.jumlahPemberitahuan;
      vm.bersihkanPesanGagal();

      expect(vm.state.pesanGagal, isNull);
      expect(vm.jumlahPemberitahuan, sebelum + 1);
    });

    test('tidak melakukan apa-apa bila pesan sudah null', () {
      var dipanggil = 0;
      vm.addListener(() => dipanggil++);

      vm.bersihkanPesanGagal();

      expect(dipanggil, 0);
      expect(vm.jumlahPemberitahuan, 0);
    });

    test(
      'hanya membersihkan state resep, bukan pesan gagal favorite',
      () async {
        await vm.hapusfav(99); // pesan gagal masuk ke statefav
        expect(vm.statefav.pesanGagal, isNotNull);

        final sebelum = vm.jumlahPemberitahuan;
        // state resep tidak punya pesan -> no-op; pesan favorite dibersihkan
        // lewat bersihkanPesanFavoriteGagal()
        vm.bersihkanPesanGagal();

        expect(vm.statefav.pesanGagal, isNotNull);
        expect(vm.jumlahPemberitahuan, sebelum);
      },
    );

    test('mempertahankan status dan daftar', () async {
      repoResep.data = [buatResep()];
      await vm.muat();
      await vm.hapus(999);

      vm.bersihkanPesanGagal();

      expect(vm.state.status, StatusMuat.siap);
      expect(vm.state.daftar, hasLength(1));
    });
  });

  group('bersihkanPesanFavoriteGagal()', () {
    test('menghapus pesan gagal favorite dan memberi notifikasi', () async {
      await vm.hapusfav(99); // FavoriteTidakAda -> pesanGagal statefav terisi
      expect(vm.statefav.pesanGagal, isNotNull);

      final sebelum = vm.jumlahPemberitahuan;
      var dipanggil = 0;
      vm.addListener(() => dipanggil++);

      vm.bersihkanPesanFavoriteGagal();

      expect(vm.statefav.pesanGagal, isNull);
      expect(dipanggil, 1);
      expect(vm.jumlahPemberitahuan, sebelum + 1);
    });

    test('tidak melakukan apa-apa bila pesan sudah null', () {
      var dipanggil = 0;
      vm.addListener(() => dipanggil++);

      vm.bersihkanPesanFavoriteGagal();

      expect(dipanggil, 0);
      expect(vm.jumlahPemberitahuan, 0);
    });

    test('mempertahankan status dan daftar favorite', () async {
      repoFav.data = [const Favorite(idFavorite: 1, idResep: 10)];
      await vm.muatFavorite();
      await vm.hapusfav(999); // gagal, pesan terisi

      vm.bersihkanPesanFavoriteGagal();

      expect(vm.statefav.status, state_favori.StatusMuat.siap);
      expect(vm.statefav.favorite, hasLength(1));
      expect(vm.statefav.pesanGagal, isNull);
    });

    test('tidak mengubah state resep', () async {
      await vm.hapus(99); // BarisTidakAda -> pesan gagal di state resep
      await vm.hapusfav(99); // pesan gagal di statefav

      vm.bersihkanPesanFavoriteGagal();

      expect(vm.statefav.pesanGagal, isNull);
      expect(vm.state.pesanGagal, 'BarisTidakAda(99)');
    });

    test(
      'setelah dibersihkan, kegagalan berikutnya mengisi pesan lagi',
      () async {
        await vm.hapusfav(99);
        vm.bersihkanPesanFavoriteGagal();

        await vm.tambahFavorite(id: 1); // sukses -> tidak ada pesan
        expect(vm.statefav.pesanGagal, isNull);

        repoFav.errorTambah = StateError('boom');
        await vm.tambahFavorite(id: 2);

        expect(vm.statefav.pesanGagal, 'Tugas gagal disimpan. Coba lagi.');
      },
    );
  });

  group('notifikasi listener', () {
    test('setiap perubahan state memanggil listener', () async {
      var dipanggil = 0;
      vm.addListener(() => dipanggil++);

      await vm.muat(); // memuat + siap
      await vm.muatFavorite(); // memuat + siap

      expect(dipanggil, 4);
      expect(vm.jumlahPemberitahuan, 4);
    });
  });

  group('dispose()', () {
    test(
      'tidak memberi notifikasi / error bila selesai setelah dibuang',
      () async {
        final completer = Completer<List<Resep>>();
        repoResep.penahanMuat = completer;

        final future = vm.muat(); // notifikasi 1 (memuat)
        vm.dispose();

        completer.complete([buatResep()]);
        await future; // tidak boleh melempar error

        expect(vm.jumlahPemberitahuan, 1);
        expect(vm.state.status, StatusMuat.memuat);
      },
    );

    test('muatFavorite setelah dibuang tidak melempar error', () async {
      final completer = Completer<List<Favorite>>();
      repoFav.penahanMuat = completer;

      final future = vm.muatFavorite();
      vm.dispose();

      completer.complete(<Favorite>[]);
      await future;

      expect(vm.jumlahPemberitahuan, 1);
    });
  });
}
