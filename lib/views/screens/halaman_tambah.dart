import 'package:aplikasi_pengelolaan_resep_masakan/views/widgets/tombol_tambah_resep.dart';
import 'package:flutter/material.dart';

import '../../ViewModel/view_model_daftar_resep.dart';

class HalamanTambah extends StatefulWidget {
  const HalamanTambah({super.key, this.viewModel});

  final ViewModelDaftarResep? viewModel;

  @override
  State<HalamanTambah> createState() => _HalamanTambahState();
}

class _HalamanTambahState extends State<HalamanTambah> {
  final TextEditingController _judulController = TextEditingController();
  final TextEditingController _DeskripsiController = TextEditingController();
  final TextEditingController _AlatController = TextEditingController();
  final TextEditingController _BahanController = TextEditingController();
  final TextEditingController _LangkahController = TextEditingController();

  
List<String> _pecahPerBaris(String teks) {
    return teks
        .split('\n')
        .map((baris) => baris.trim())
        .where((baris) => baris.isNotEmpty)
        .toList();
  }

  Future<void> _simpanResep() async {
    if (_sedangMenyimpan) return;

    final judul = _judulController.text.trim();
    final deskripsi = _DeskripsiController.text.trim();
    final alat = _pecahPerBaris(_AlatController.text);
    final bahan = _pecahPerBaris(_BahanController.text);
    final langkah = _pecahPerBaris(_LangkahController.text);

    final vm = widget.viewModel;
    if (vm == null) {
      Navigator.pop(context);
      return;
    }

    setState(() => _sedangMenyimpan = true);
    final berhasil = await vm.tambah(
      judul: judul,
      deskripsi: deskripsi,
      alat: alat,
      bahan: bahan,
      langkah: langkah,
    );
    if (!mounted) return;
    setState(() => _sedangMenyimpan = false);

    if (berhasil) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Resep berhasil ditambahkan.')),
      );
      Navigator.pop(context, true);
    } else {
      final pesan = vm.state.pesanGagal ?? 'Gagal menyimpan resep.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(pesan)),
      );
    }
  }


  bool _sedangMenyimpan = false;

  @override
  void dispose() {
    _judulController.dispose();
    _DeskripsiController.dispose();
    _AlatController.dispose();
    _BahanController.dispose();
    _LangkahController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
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
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'JUDUL RESEP',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 60, 40, 33),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _judulController,
                  maxLength: 100,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'DESKRIPSI RESEP',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 60, 40, 33),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _DeskripsiController,
                  minLines: 3,
                  maxLines: 5,
                  maxLength: 500,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'FOTO MASAKAN',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 60, 40, 33),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  height: 120,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Center(
                    child: ElevatedButton(
                      onPressed: () {},
                      child: const Text('Upload File'),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'ALAT',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 60, 40, 33),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _AlatController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: 'Tulis satu ALAT per baris',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'BAHAN',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 60, 40, 33),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _BahanController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: 'Tulis satu bahan per baris',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'LANGKAH MEMASAK',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 60, 40, 33),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _LangkahController,
                  minLines: 4,
                  maxLines: 8,
                  decoration: InputDecoration(
                    hintText: 'Tulis satu langkah per baris',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              TombolTambahResep(teks: 'SIMPAN RESEP', onPressed: _simpanResep),
            ],
          ),
        ),
      ),
    );
  }
}
