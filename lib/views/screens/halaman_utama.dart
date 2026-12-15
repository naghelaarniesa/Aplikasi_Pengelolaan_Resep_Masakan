import 'package:flutter/material.dart';

import '../../ViewModel/view_model_daftar_resep.dart';
import '../widgets/judul_aplikasi.dart';
import '../widgets/kartu_resep.dart';
import '../widgets/navigasi.dart';
import 'halaman_detail.dart';
import 'halaman_favorit.dart';
import 'halaman_tambah.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.viewModel});

  final ViewModelDaftarResep viewModel;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _warnaLatar = Color.fromARGB(255, 250, 195, 111);

  @override
  void initState() {
    super.initState();
    widget.viewModel.muat();
  }

  Future<void> _favorit(int? id) async {
    if (id == null) return;
    final berhasil = await widget.viewModel.tambahFavorite(id: id);
    if (!mounted) return;
    final pesan = berhasil
        ? 'Ditambahkan ke favorit'
        : (widget.viewModel.state.pesanGagal ?? 'Gagal menambah favorit');
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
    if (!berhasil) widget.viewModel.bersihkanPesanGagal();
  }

  Widget _isiDaftar() {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final state = widget.viewModel.state;

        if (state.sedangMemuat) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.adaGagal) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(state.pesanGagal ?? 'Terjadi kesalahan.'),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: widget.viewModel.muat,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          );
        }

        if (state.kosong) {
          return const Center(
            child: Text(
              'Belum ada resep.\nTekan + untuk menambah.',
              textAlign: TextAlign.center,
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          itemCount: state.daftar.length,
          itemBuilder: (context, i) {
            final resep = state.daftar[i];
            return KartuResep(
              resep: resep,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HalamanDetail(
                      viewModel: widget.viewModel,
                      resep: resep,
                    ),
                  ),
                );
              },
              onFavorit: () => _favorit(resep.id),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _warnaLatar,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                const SizedBox(height: 10),
                const JudulAplikasi(),
                const SizedBox(height: 16),
                Expanded(child: _isiDaftar()),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 20,
              child: FloatingNavBar(
                currentIndex: 0,
                onTap: (index) {
                  if (index == 1) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            HalamanTambah(viewModel: widget.viewModel),
                      ),
                    );
                  } else if (index == 2) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            HalamanFavorit(viewModel: widget.viewModel),
                      ),
                    );
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}