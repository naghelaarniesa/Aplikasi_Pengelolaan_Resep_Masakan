import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/favorite_repository_lokal.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/resep_repository_lokal.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:aplikasi_pengelolaan_resep_masakan/data/datasources/resep_data_source.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/datasources/favorite_data_source.dart';

import 'package:aplikasi_pengelolaan_resep_masakan/ViewModel/view_model_daftar_resep.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/ViewModel/state_daftar_favorite.dart';

// FAKE RESEP DATA SOURCE
class FakeResepDataSource implements ResepDataSource {
  final List<Map<String, dynamic>> data = [];
  int idBerikutnya = 1;

  @override
  Future<List<Map<String, dynamic>>> queryAll() async {
    return List<Map<String, dynamic>>.from(
      data.map((item) => Map<String, dynamic>.from(item)),
    );
  }

  @override
  Future<Map<String, dynamic>?> queryById(int id) async {
    try {
      return Map<String, dynamic>.from(
        data.firstWhere((item) => item['id'] == id),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<int> insert(Map<String, dynamic> nilai) async {
    final id = idBerikutnya++;

    data.add({...nilai, 'id': id});

    return id;
  }

  @override
  Future<bool> update(Map<String, dynamic> nilai) async {
    final index = data.indexWhere((item) => item['id'] == nilai['id']);

    if (index == -1) return false;

    data[index] = Map<String, dynamic>.from(nilai);
    return true;
  }

  @override
  Future<bool> delete(int id) async {
    final index = data.indexWhere((item) => item['id'] == id);

    if (index == -1) return false;

    data.removeAt(index);
    return true;
  }
}

// FAKE FAVORITE DATA SOURCE
class FakeFavoriteDataSource implements FavoriteDataSource {
  final List<Map<String, dynamic>> data = [];
  int idBerikutnya = 1;

  @override
  Future<List<Map<String, dynamic>>> queryAll() async {
    return List<Map<String, dynamic>>.from(
      data.map((item) => Map<String, dynamic>.from(item)),
    );
  }

  @override
  Future<Map<String, dynamic>?> queryByResepId(int idResep) async {
    try {
      return Map<String, dynamic>.from(
        data.firstWhere((item) => item['idResep'] == idResep),
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Map<String, dynamic>> insert(Map<String, dynamic> nilai) async {
    final sudahAda = data.where((item) => item['idResep'] == nilai['idResep']);

    if (sudahAda.isNotEmpty) {
      return Map<String, dynamic>.from(sudahAda.first);
    }

    final baris = {...nilai, 'idFavorite': idBerikutnya++};

    data.add(baris);
    return Map<String, dynamic>.from(baris);
  }

  @override
  Future<bool> delete(int idResep) async {
    final index = data.indexWhere((item) => item['idResep'] == idResep);

    if (index == -1) return false;

    data.removeAt(index);
    return true;
  }

  @override
  Future<bool> exists(int idResep) async {
    return data.any((item) => item['idResep'] == idResep);
  }
}

// TEST VIEW MODEL DAFTAR RESEP
void main() {
  late FakeResepDataSource sumberResep;
  late FakeFavoriteDataSource sumberFavorite;

  late ResepRepositoryLokal repositori;
  late FavoriteRepositoryLokal favorite;
  late ViewModelDaftarResep viewModel;

  bool sudahDispose = false;

  setUp(() {
    sumberResep = FakeResepDataSource();
    sumberFavorite = FakeFavoriteDataSource();

    repositori = ResepRepositoryLokal(
      sumberResep,
      sekarang: () => DateTime(2026, 1, 1),
    );

    favorite = FavoriteRepositoryLokal(sumberFavorite);

    viewModel = ViewModelDaftarResep(repositori, favorite);

    sudahDispose = false;
  });

  tearDown(() {
    if (!sudahDispose) {
      viewModel.dispose();
      sudahDispose = true;
    }
  });

  // STATE AWAL
  group('State awal', () {
    test('status awal adalah awal dan daftar kosong', () {
      expect(viewModel.state.status, StatusMuat.awal);
      expect(viewModel.state.daftar, isEmpty);
      expect(viewModel.state.pesanGagal, isNull);
    });
  });

  // MEMUAT RESEP
  group('muat()', () {
    test('berhasil memuat daftar resep', () async {
      await repositori.tambah(
        judul: 'Nasi Goreng',
        deskripsi: 'Nasi goreng spesial',
        detail: 'Nasi, telur, kecap',
      );

      await viewModel.muat();

      expect(viewModel.state.status, StatusMuat.siap);
      expect(viewModel.state.daftar.length, 1);
      expect(viewModel.state.daftar.first.judul, 'Nasi Goreng');
    });

    test('daftar kosong jika belum ada resep', () async {
      sumberResep.data.clear();
      await viewModel.muat();

      expect(viewModel.state.status, StatusMuat.siap);
      expect(viewModel.state.kosong, isTrue);
      expect(viewModel.state.daftar, isEmpty);
    });
  });

  // MENAMBAHKAN RESEP
  group('tambah()', () {
    test('berhasil menambahkan resep baru', () async {
      final berhasil = await viewModel.tambah(
        judul: 'Mie Goreng',
        deskripsi: 'Mie goreng sederhana',
        detail: 'Mie, telur, sayuran',
        gambar: 'mie.jpg',
      );

      expect(berhasil, isTrue);
      expect(viewModel.state.daftar.length, 1);
      expect(viewModel.state.daftar.first.judul, 'Mie Goreng');
      expect(viewModel.state.daftar.first.gambar, 'mie.jpg');
    });

    test('resep memiliki ID setelah disimpan', () async {
      await viewModel.tambah(
        judul: 'Soto Ayam',
        deskripsi: 'Soto ayam rumahan',
        detail: 'Ayam, kuah, bumbu',
        gambar: '',
      );

      expect(viewModel.state.daftar.first.id, isNotNull);
    });
  });

  // MENGUBAH RESEP
  group('ubahresep()', () {
    test('berhasil mengubah resep', () async {
      await viewModel.tambah(
        judul: 'Nasi Goreng',
        deskripsi: 'Deskripsi lama',
        detail: 'Detail lama',
        gambar: '',
      );

      final resepLama = viewModel.state.daftar.first;

      final resepBaru = resepLama.copyWith(
        judul: 'Nasi Goreng Spesial',
        deskripsi: 'Deskripsi baru',
      );

      final berhasil = await viewModel.ubahresep(resep: resepBaru);

      expect(berhasil, isTrue);
      expect(viewModel.state.daftar.first.judul, 'Nasi Goreng Spesial');
      expect(viewModel.state.daftar.first.deskripsi, 'Deskripsi baru');
    });
  });

  // ========================================
  // FAVORITE
  // ========================================

  group('tambahFavorite()', () {
    test('berhasil menambahkan resep ke favorite', () async {
      await viewModel.tambah(
        judul: 'Rendang',
        deskripsi: 'Rendang sapi',
        detail: 'Daging dan santan',
        gambar: '',
      );

      final id = viewModel.state.daftar.first.id!;

      final berhasil = await viewModel.tambahFavorite(id: id);

      expect(berhasil, isTrue);
      expect(await favorite.cekFavorit(id), isTrue);
    });

    test('tidak membuat favorite duplikat', () async {
      await viewModel.tambah(
        judul: 'Bakso',
        deskripsi: 'Bakso sapi',
        detail: 'Daging dan tepung',
        gambar: '',
      );

      final id = viewModel.state.daftar.first.id!;

      await viewModel.tambahFavorite(id: id);
      await viewModel.tambahFavorite(id: id);

      expect(sumberFavorite.data.length, 1);
    });
  });

  // ========================================
  // MENGHAPUS RESEP
  // ========================================

  group('hapus()', () {
    test('berhasil menghapus resep', () async {
      await viewModel.tambah(
        judul: 'Sate Ayam',
        deskripsi: 'Sate ayam bumbu kacang',
        detail: 'Ayam dan bumbu kacang',
        gambar: '',
      );

      final id = viewModel.state.daftar.first.id!;

      final berhasil = await viewModel.hapus(id);

      expect(berhasil, isTrue);
      expect(viewModel.state.daftar, isEmpty);
    });
  });

  // ========================================
  // PESAN GAGAL
  // ========================================

  group('bersihkanPesanGagal()', () {
    test('tidak mengubah state jika tidak ada pesan gagal', () {
      final jumlahAwal = viewModel.jumlahPemberitahuan;

      viewModel.bersihkanPesanGagal();

      expect(viewModel.state.pesanGagal, isNull);
      expect(viewModel.jumlahPemberitahuan, jumlahAwal);
    });
  });

  // ========================================
  // NOTIFICATION
  // ========================================

  group('ChangeNotifier', () {
    test('memberikan pemberitahuan saat state berubah', () async {
      var jumlahListener = 0;

      viewModel.addListener(() {
        jumlahListener++;
      });

      await viewModel.muat();

      expect(jumlahListener, greaterThan(0));
    });

    test('tidak memberikan pemberitahuan setelah dispose', () {
      var jumlahListener = 0;

      viewModel.addListener(() {
        jumlahListener++;
      });

      viewModel.dispose();
      sudahDispose = true;

      viewModel.bersihkanPesanGagal();

      expect(jumlahListener, 0);
    });
  });
}
