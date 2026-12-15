import 'package:aplikasi_pengelolaan_resep_masakan/ViewModel/view_model_daftar_resep.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/datasources/memory_favorite_data_source.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/datasources/memory_resep_data_source.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/favorite_repository_lokal.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/resep_repository_lokal.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/models/resep.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/views/screens/halaman_detail.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/views/screens/halaman_tambah.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ViewModelDaftarResep vm;
  late Resep resep;

  setUp(() async {
    vm = ViewModelDaftarResep(
      ResepRepositoryLokal(MemoryResepDataSource()),
      FavoriteRepositoryLokal(MemoryFavoriteDataSource()),
    );
    await vm.tambah(
      judul: 'Nasi Goreng',
      deskripsi: 'Enak dan cepat',
      detail: 'Bahan: nasi, telur',
      gambar: '',
    );
    resep = vm.state.daftar.first;
  });

  Future<void> bukaDetail(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => HalamanDetail(viewModel: vm, resep: resep),
                  ),
                ),
                child: const Text('buka'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('buka'));
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan judul, deskripsi, dan detail resep', (tester) async {
    await bukaDetail(tester);

    expect(find.text('NASI GORENG'), findsOneWidget);
    expect(find.text('Enak dan cepat'), findsOneWidget);
    expect(find.text('Bahan: nasi, telur'), findsOneWidget);
  });

  testWidgets('hapus: setelah dikonfirmasi resep terhapus dan halaman tertutup',
      (tester) async {
    await bukaDetail(tester);

    await tester.tap(find.byTooltip('Hapus resep'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus resep?'), findsOneWidget);

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();

    expect(vm.state.daftar, isEmpty);
    expect(find.byType(HalamanDetail), findsNothing);
  });

  testWidgets('hapus: jika dibatalkan resep tetap ada', (tester) async {
    await bukaDetail(tester);

    await tester.tap(find.byTooltip('Hapus resep'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();

    expect(vm.state.daftar, hasLength(1));
    expect(find.byType(HalamanDetail), findsOneWidget);
  });

  testWidgets('tombol ubah membuka form yang sudah terisi', (tester) async {
    await bukaDetail(tester);

    await tester.tap(find.byTooltip('Ubah resep'));
    await tester.pumpAndSettle();

    expect(find.byType(HalamanTambah), findsOneWidget);
    expect(find.text('SIMPAN PERUBAHAN'), findsOneWidget);
    expect(find.text('Nasi Goreng'), findsWidgets); // judul di field
  });
}