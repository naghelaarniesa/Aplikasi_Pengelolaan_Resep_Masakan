import 'package:aplikasi_pengelolaan_resep_masakan/views/screens/halaman_tambah.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/views/screens/halaman_favorit.dart';
import 'package:flutter/material.dart';

import '../../ViewModel/view_model_daftar_resep.dart';
import '../widgets/judul_aplikasi.dart';
import '../widgets/navigasi.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.viewModel});

  final ViewModelDaftarResep viewModel;

  static const Color _warnaLatar = Color.fromARGB(255, 250, 195, 111);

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
                onTap: (index) {
                  if (index == 1) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HalamanTambah(viewModel: viewModel),
                      ),
                    );
                  } else if (index == 2) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>  HalamanFavorit(viewModel: viewModel),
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
