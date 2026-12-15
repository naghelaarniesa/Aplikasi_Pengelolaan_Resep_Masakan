import 'package:aplikasi_pengelolaan_resep_masakan/views/widgets/judul_favorit.dart';
import 'package:flutter/material.dart';

class HalamanFavorit extends StatelessWidget {
  const HalamanFavorit({super.key});

  static const Color _warnaLatar = Color.fromARGB(255, 250, 195, 111);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _warnaLatar,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 10),
            Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.arrow_back,
                      size: 32,
                      color: Color.fromARGB(255, 60, 40, 33),
                    ),
                  ),
                ),
                JudulFavorit(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
