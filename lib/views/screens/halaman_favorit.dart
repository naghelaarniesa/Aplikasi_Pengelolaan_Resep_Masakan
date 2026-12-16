import 'package:flutter/material.dart';

import '../../ViewModel/view_model_daftar_resep.dart';
import '../widgets/judul_favorit.dart';
import '../widgets/navigasi.dart';
import 'halaman_tambah.dart';
import '../widgets/kartu_resep.dart';
import 'halaman_detail.dart';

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

    Widget _isiDaftar() {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final idFavorit = widget.viewModel.statefav.favorite
            .map((f) => f.idResep)
            .toSet();
        final daftar = widget.viewModel.state.daftar
            .where((resep) => idFavorit.contains(resep.id))
            .toList();

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          itemCount: daftar.length,
          itemBuilder: (context, i) {
            final resep = daftar[i];
            return KartuResep(
              resep: resep,
              favorit: true,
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
              onFavorit: ()  async {
                final id = resep.id;
                if (id == null) return;
                final berhasil =
                    await widget.viewModel.hapusfav(id);
                if (!context.mounted) return;
                final pesan = berhasil
                    ? 'Dihapus dari favorit'
                    : (widget.viewModel.state.pesanGagal ??
                        'Gagal menghapus favorit');
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(pesan)));
                if (!berhasil) widget.viewModel.bersihkanPesanGagal();
              },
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
          fit: StackFit.expand,
          children: [
            Column(
              children: [
                const SizedBox(height: 10),
                const JudulFavorit(),
                const SizedBox(height: 16),
                Expanded(child: _isiDaftar())
                ],
              ),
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
