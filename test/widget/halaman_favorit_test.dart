import 'package:aplikasi_pengelolaan_resep_masakan/ViewModel/view_model_daftar_resep.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/datasources/memory_favorite_data_source.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/datasources/memory_resep_data_source.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/favorite_repository_lokal.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/resep_repository_lokal.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/views/screens/halaman_favorit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ViewModelDaftarResep vm;

  setUp(() async {
    vm = ViewModelDaftarResep(
      ResepRepositoryLokal(MemoryResepDataSource()),
      FavoriteRepositoryLokal(MemoryFavoriteDataSource()),
    );
    await vm.tambah(
      judul: 'Nasi Goreng',
      deskripsi: 'Enak',
      detail: 'Bahan: nasi',
      gambar: '',
    );
    await vm.tambah(
      judul: 'Soto Ayam',
      deskripsi: 'Hangat',
      detail: 'Bahan: ayam',
      gambar: '',
    );
    await vm.muatFavorite();
  });

  Future<void> tampilkan(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(home: HalamanFavorit(viewModel: vm)),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan pesan kosong saat belum ada favorit', (tester) async {
    await tampilkan(tester);

    expect(find.textContaining('Belum ada resep favorit'), findsOneWidget);
  });

  testWidgets('hanya menampilkan resep yang difavoritkan', (tester) async {
    await vm.ubahFavorite(vm.state.daftar.first.id!); // Nasi Goreng

    await tampilkan(tester);

    expect(find.text('NASI GORENG'), findsOneWidget);
    expect(find.text('SOTO AYAM'), findsNothing);
  });

  testWidgets('ketuk bookmark menghapus resep dari daftar favorit',
      (tester) async {
    await vm.ubahFavorite(vm.state.daftar.first.id!);
    await tampilkan(tester);

    await tester.tap(find.byIcon(Icons.bookmark));
    await tester.pumpAndSettle();

    expect(find.text('NASI GORENG'), findsNothing);
    expect(find.textContaining('Belum ada resep favorit'), findsOneWidget);
    expect(vm.apakahFavorit(vm.state.daftar.first.id), isFalse);
  });
}