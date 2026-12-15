import 'dart:io';

import 'package:flutter/material.dart';

import '../../ViewModel/view_model_daftar_resep.dart';
import '../../models/resep.dart';
import 'halaman_tambah.dart';

class HalamanDetail extends StatefulWidget {
  const HalamanDetail({
    super.key,
    required this.viewModel,
    required this.resep,
  });

  final ViewModelDaftarResep viewModel;
  final Resep resep;

  @override
  State<HalamanDetail> createState() => _HalamanDetailState();
}

class _HalamanDetailState extends State<HalamanDetail> {
  static const Color _warnaTeks = Color.fromARGB(255, 60, 40, 33);

  // resep terakhir yang diketahui; dipakai saat daftar sedang dimuat ulang
  late Resep _terakhir = widget.resep;
  bool _menghapus = false;

  // mengambil versi terbaru resep dari ViewModel (berubah setelah diubah)
  Resep _ambilTerbaru() {
    final id = widget.resep.id;
    for (final resep in widget.viewModel.state.daftar) {
      if (resep.id == id) {
        _terakhir = resep;
        break;
      }
    }
    return _terakhir;
  }

  void _ubah() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HalamanTambah(
          viewModel: widget.viewModel,
          resep: _terakhir,
        ),
      ),
    );
  }

  Future<void> _hapus() async {
    final id = _terakhir.id;
    if (id == null || _menghapus) return;

    final yakin = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus resep?'),
        content: Text('Resep "${_terakhir.judul}" akan dihapus permanen.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (yakin != true || !mounted) return;

    setState(() => _menghapus = true);
    final berhasil = await widget.viewModel.hapus(id);
    if (!mounted) return;
    setState(() => _menghapus = false);

    if (berhasil) {
      Navigator.pop(context);
    } else {
      final pesan = widget.viewModel.state.pesanGagal ?? 'Gagal menghapus resep.';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
      widget.viewModel.bersihkanPesanGagal();
    }
  }

  Widget _foto(Resep resep) {
    final path = resep.gambar;
    if (path == null || path.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(path),
          height: 200,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) => const SizedBox.shrink(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: widget.viewModel,
          builder: (context, _) {
            final resep = _ambilTerbaru();
            return Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Kembali',
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, size: 32, color: _warnaTeks),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Ubah resep',
                      onPressed: _ubah,
                      icon: const Icon(Icons.edit, color: _warnaTeks),
                    ),
                    IconButton(
                      tooltip: 'Hapus resep',
                      onPressed: _menghapus ? null : _hapus,
                      icon: const Icon(Icons.delete, color: _warnaTeks),
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      'DETAIL',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: _warnaTeks,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _foto(resep),
                        Text(
                          resep.judul.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _warnaTeks,
                          ),
                        ),
                        if (resep.deskripsi.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(resep.deskripsi,
                              style: const TextStyle(fontSize: 13)),
                        ],
                        const SizedBox(height: 16),
                        Text(
                          resep.detail,
                          style: const TextStyle(fontSize: 13, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}