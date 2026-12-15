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
  late FakeResepRepository repositori;
  late FakeFavoriteRepository favorite;
  late ViewModelDaftarResep viewModel;

  setUp(() {
    repositori = FakeResepRepository();
    favorite = FakeFavoriteRepository();

    viewModel = ViewModelDaftarResep(repositori, favorite);
  });

  tearDown(() {
    viewModel.dispose();
  });

  group('Muat()', () {
    test('memuat resep', () async {
      // Arrage
      repositori.muatSemua();
      // Act
      await viewModel.muat();
      // Assert

      expect(viewModel.state.daftar, isNotEmpty);
      expect(viewModel.state.pesanGagal, isNull);
    });
  });
}
