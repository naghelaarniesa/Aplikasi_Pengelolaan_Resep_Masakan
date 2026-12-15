import 'package:aplikasi_pengelolaan_resep_masakan/ViewModel/state_daftar_resep.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/ViewModel/view_model_daftar_resep.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/datasources/memory_favorite_data_source.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/datasources/memory_resep_data_source.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/favorite_repository_lokal.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/data/repositories/resep_repository_lokal.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/views/screens/halaman_tambah.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late MemoryResepDataSource sumber;
  late ViewModelDaftarResep vm;

  setUp(() {
    sumber = MemoryResepDataSource();
    vm = ViewModelDaftarResep(
      ResepRepositoryLokal(sumber),
      FavoriteRepositoryLokal(MemoryFavoriteDataSource()),
    );
  });

  // membuka halaman lewat tombol 'buka' agar Navigator.pop bisa diuji
  Future<void> bukaHalaman(
    WidgetTester tester,
    Widget Function() halaman,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => halaman()),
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

  Future<void> isiForm(
    WidgetTester tester, {
    String judul = '',
    String detail = '',
  }) async {
    // urutan TextField: 0 = judul, 1 = deskripsi, 2 = detail
    await tester.enterText(find.byType(TextField).at(0), judul);
    await tester.enterText(find.byType(TextField).at(2), detail);
  }

  Future<void> tekan(WidgetTester tester, String teks) async {
    final tombol = find.text(teks);
    await tester.ensureVisible(tombol);
    await tester.pumpAndSettle();
    await tester.tap(tombol);
    await tester.pumpAndSettle();
  }

  testWidgets('judul dan detail kosong menampilkan pesan error', (tester) async {
    await bukaHalaman(tester, () => HalamanTambah(viewModel: vm));

    await tekan(tester, 'SIMPAN RESEP');

    expect(find.text('Judul tidak boleh kosong'), findsOneWidget);
    expect(find.text('Detail resep tidak boleh kosong'), findsOneWidget);
    // ViewModel tidak boleh dipanggil kalau input tidak valid
    expect(vm.state.status, StatusMuat.awal);
    expect(find.byType(HalamanTambah), findsOneWidget);
  });

  testWidgets('simpan berhasil: data tersimpan dan halaman tertutup',
      (tester) async {
    await bukaHalaman(tester, () => HalamanTambah(viewModel: vm));

    await isiForm(tester, judul: 'Nasi Goreng', detail: 'Bahan: nasi, telur');
    await tekan(tester, 'SIMPAN RESEP');

    expect(vm.state.daftar, hasLength(1));
    expect(vm.state.daftar.first.judul, 'Nasi Goreng');
    expect(vm.state.daftar.first.detail, 'Bahan: nasi, telur');
    expect(find.byType(HalamanTambah), findsNothing);
  });

  testWidgets('simpan gagal: SnackBar muncul dan halaman tetap terbuka',
      (tester) async {
    sumber.gagalSaatTulis = true;
    await bukaHalaman(tester, () => HalamanTambah(viewModel: vm));

    await isiForm(tester, judul: 'Nasi Goreng', detail: 'Bahan: nasi');
    await tekan(tester, 'SIMPAN RESEP');

    expect(find.text('Tugas gagal disimpan. Coba lagi.'), findsOneWidget);
    expect(find.byType(HalamanTambah), findsOneWidget);
    expect(vm.state.daftar, isEmpty);
  });

  testWidgets('mode ubah: field terisi dan perubahan tersimpan', (tester) async {
    await vm.tambah(
      judul: 'Nasi Goreng',
      deskripsi: 'Enak',
      detail: 'Bahan: nasi',
      gambar: '',
    );
    final resep = vm.state.daftar.first;

    await bukaHalaman(
      tester,
      () => HalamanTambah(viewModel: vm, resep: resep),
    );

    expect(find.text('Nasi Goreng'), findsOneWidget); // field judul terisi

    await tester.enterText(find.byType(TextField).at(0), 'Nasi Goreng Spesial');
    await tekan(tester, 'SIMPAN PERUBAHAN');

    expect(vm.state.daftar, hasLength(1));
    expect(vm.state.daftar.first.judul, 'Nasi Goreng Spesial');
    expect(vm.state.daftar.first.id, resep.id);
    expect(find.byType(HalamanTambah), findsNothing);
  });
}