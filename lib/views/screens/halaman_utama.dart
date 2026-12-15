import 'package:aplikasi_pengelolaan_resep_masakan/views/screens/halaman_tambah.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/views/screens/halaman_favorit.dart';
import 'package:flutter/material.dart';

import '../../ViewModel/view_model_daftar_resep.dart';
import '../widgets/judul_aplikasi.dart';
import '../widgets/navigasi.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.viewModel});

  // Bisa dikirim dari luar (misalnya saat testing) atau dibuat di state
  final ViewModelDaftarResep? viewModel;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _warnaLatar = Color.fromARGB(255, 250, 195, 111);

  late final ViewModelDaftarResep? _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = widget.viewModel;
    _viewModel?.muat();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _warnaLatar,
      body: SafeArea(
        child: Stack(
          children: [
            const Column(
              children: [
                SizedBox(height: 10),
                JudulAplikasi(),
                SizedBox(height: 16),
                Expanded(child: Center(child: Text('Daftar resep di sini'))),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 20,
              child: FloatingNavBar(
                currentIndex: 0,
                onTap: (index) async {
                  if (index == 1) {
                    final berhasil = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HalamanTambah(viewModel: _viewModel),
                      ),
                    );
                    if (berhasil == true) {
                      await _viewModel?.muat();
                    }
                  } else if (index == 2) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HalamanFavorit(),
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