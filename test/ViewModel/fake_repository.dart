import 'dart:async';

import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/resep_exceptions.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/resep_repository_lokal.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/favorite_repository_lokal.dart';

import 'package:aplikasi_pengelolaan_resep_masakan/models/resep.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/models/favorite.dart';

// Fake repository (tanpa mockito/mocktail).
// `implements` kelas konkret sehingga tidak perlu data source asli.
class FakeResepRepository implements ResepRepositoryLokal {
  List<Resep> data = <Resep>[];

  /// Jika diisi, method terkait akan melempar objek ini.
  Object? errorMuat;
  Object? errorTambah;
  Object? errorUbah;
  Object? errorHapus;

  /// Jika diisi, muatSemua() menunggu completer ini selesai.
  Completer<List<Resep>>? penahanMuat;

  int jumlahMuat = 0;
  int jumlahTambah = 0;
  int jumlahUbah = 0;
  int jumlahHapus = 0;

  Map<String, String?>? argumenTambahTerakhir;
  Resep? resepUbahTerakhir;
  int? idHapusTerakhir;

  int _idBerikut = 100;

  @override
  Future<List<Resep>> muatSemua() async {
    jumlahMuat++;
    if (penahanMuat != null) return penahanMuat!.future;
    if (errorMuat != null) throw errorMuat!;
    return List<Resep>.of(data);
  }

  @override
  Future<Resep> tambah({
    required String judul,
    required String deskripsi,
    required String detail,
    String? gambar,
  }) async {
    jumlahTambah++;
    argumenTambahTerakhir = {
      'judul': judul,
      'deskripsi': deskripsi,
      'detail': detail,
      'gambar': gambar,
    };
    if (errorTambah != null) throw errorTambah!;
    final baru = Resep(
      id: _idBerikut++,
      judul: judul,
      deskripsi: deskripsi,
      detail: detail,
      createdAt: DateTime(2024, 1, 1),
      gambar: gambar,
    );
    data.add(baru);
    return baru;
  }

  @override
  Future<void> ubah(Resep resep) async {
    jumlahUbah++;
    resepUbahTerakhir = resep;
    if (errorUbah != null) throw errorUbah!;
    final index = data.indexWhere((r) => r.id == resep.id);
    if (index == -1) throw BarisTidakAda(resep.id ?? -1);
    data[index] = resep;
  }

  @override
  Future<void> hapus(int id) async {
    jumlahHapus++;
    idHapusTerakhir = id;
    if (errorHapus != null) throw errorHapus!;
    final sebelum = data.length;
    data.removeWhere((r) => r.id == id);
    if (data.length == sebelum) throw BarisTidakAda(id);
  }
}

class FakeFavoriteRepository implements FavoriteRepositoryLokal {
  List<Favorite> data = <Favorite>[];

  Object? errorMuat;
  Object? errorTambah;
  Object? errorHapus;

  Completer<List<Favorite>>? penahanMuat;

  int jumlahMuat = 0;
  int jumlahTambah = 0;
  int jumlahHapus = 0;

  int? idTambahTerakhir;
  int? idHapusTerakhir;

  int _idBerikut = 1;

  @override
  Future<List<Favorite>> muatSemua() async {
    jumlahMuat++;
    if (penahanMuat != null) return penahanMuat!.future;
    if (errorMuat != null) throw errorMuat!;
    return List<Favorite>.of(data);
  }

  @override
  Future<Favorite> tambah(int idResep) async {
    jumlahTambah++;
    idTambahTerakhir = idResep;
    if (errorTambah != null) throw errorTambah!;
    final ada = data.where((f) => f.idResep == idResep);
    if (ada.isNotEmpty) return ada.first;
    final baru = Favorite(idFavorite: _idBerikut++, idResep: idResep);
    data.add(baru);
    return baru;
  }

  @override
  Future<void> hapus(int idResep) async {
    jumlahHapus++;
    idHapusTerakhir = idResep;
    if (errorHapus != null) throw errorHapus!;
    final sebelum = data.length;
    data.removeWhere((f) => f.idResep == idResep);
    if (data.length == sebelum) throw FavoriteTidakAda(idResep);
  }

  @override
  Future<bool> cekFavorit(int idResep) async =>
      data.any((f) => f.idResep == idResep);
}
