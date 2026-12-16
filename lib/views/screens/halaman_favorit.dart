import 'package:flutter/material.dart';

import '../../ViewModel/view_model_daftar_resep.dart';
import '../widgets/judul_favorit.dart';
import '../widgets/navigasi.dart';
import 'halaman_tambah.dart';

class HalamanFavorit extends StatefulWidget {
  const HalamanFavorit({super.key, required this.viewModel});

  final ViewModelDaftarResep viewModel;

  @override
  State<HalamanFavorit> createState() => _HalamanFavoritState();
}

class _HalamanFavoritState extends State<HalamanFavorit> {
  static const Color _warnaLatar = Color.fromARGB(255, 250, 195, 111);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.viewModel.muatFavorite();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _warnaLatar,
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const Column(children: [SizedBox(height: 10), JudulFavorit()]),
            Positioned(
              left: 0,
              right: 0,
              bottom: 20,
              child: FloatingNavBar(
                currentIndex: 2,
                onTap: (index) {
                  if (index == 0) {
                    Navigator.pop(context);
                  } else if (index == 1) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            HalamanTambah(viewModel: widget.viewModel),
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
