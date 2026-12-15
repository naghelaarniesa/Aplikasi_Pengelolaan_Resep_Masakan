import 'package:aplikasi_pengelolaan_resep_masakan/ViewModel/view_model_daftar_resep.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/models/resep.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/models/detail_resep.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/models/favorite.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/resep_repository.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/fake_resep_repository.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/fake_favorite_repository.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/favorite_repository.dart';

import 'package:test/test.dart';

void main() {
  group('test class ViewMode', () {
    test('memuat', () {
      // Arrage

      FakeResepRepository fakereseprepo = FakeResepRepository();
      FakeFavoriteRepository fakefavrepo = FakeFavoriteRepository();

      ViewModelDaftarResep viewmodel = ViewModelDaftarResep(
        fakereseprepo,
        fakefavrepo,
      );

      // Act
      final memuat = viewmodel.muat();
      // Assert
      expect(memuat, isA<FakeResepRepository>);
    });
  });
}
