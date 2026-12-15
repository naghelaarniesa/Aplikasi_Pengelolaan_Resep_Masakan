import 'package:aplikasi_pengelolaan_resep_masakan/views/screens/halaman%20tambah.dart';
import 'package:aplikasi_pengelolaan_resep_masakan/views/screens/halaman_favorit.dart';
import 'package:flutter/material.dart';

import '../widgets/judul_aplikasi.dart';
import '../widgets/navigasi.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
                        builder: (context) => const HalamanTambah(),
                      ),
                    );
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
