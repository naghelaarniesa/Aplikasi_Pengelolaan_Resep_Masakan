import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../ViewModel/view_model_daftar_resep.dart';
import '../../models/resep.dart';
import '../widgets/tombol_tambah_resep.dart';

// Dipakai untuk dua mode:
// - tambah: resep == null
// - ubah:   resep berisi resep yang akan diubah
class HalamanTambah extends StatefulWidget {
  const HalamanTambah({super.key, required this.viewModel, this.resep});

  final ViewModelDaftarResep viewModel;
  final Resep? resep;

  @override
  State<HalamanTambah> createState() => _HalamanTambahState();
}

class _HalamanTambahState extends State<HalamanTambah> {
  static const Color _warnaTeks = Color.fromARGB(255, 60, 40, 33);

  final TextEditingController _judulController = TextEditingController();
  final TextEditingController _deskripsiController = TextEditingController();
  final TextEditingController _detailController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String? _pathGambar;
  bool _menyimpan = false;
  String? _errorJudul;
  String? _errorDetail;

  bool get _modeUbah => widget.resep != null;

  @override
  void initState() {
    super.initState();
    final resep = widget.resep;
    if (resep != null) {
      _judulController.text = resep.judul;
      _deskripsiController.text = resep.deskripsi;
      _detailController.text = resep.detail;
      final gambar = resep.gambar;
      _pathGambar = (gambar == null || gambar.isEmpty) ? null : gambar;
    }
  }

  @override
  void dispose() {
    _judulController.dispose();
    _deskripsiController.dispose();
    _detailController.dispose();
    super.dispose();
  }

  // memilih foto dari galeri; jika dibatalkan, tidak ada yang berubah
  Future<void> _pilihGambar() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file == null) return;
    setState(() => _pathGambar = file.path);
  }

  // judul dan detail wajib; deskripsi dan foto opsional
  bool _validasi() {
    setState(() {
      _errorJudul = _judulController.text.trim().isEmpty
          ? 'Judul tidak boleh kosong'
          : null;
      _errorDetail = _detailController.text.trim().isEmpty
          ? 'Detail resep tidak boleh kosong'
          : null;
    });
    return _errorJudul == null && _errorDetail == null;
  }

  Future<void> _simpan() async {
    if (_menyimpan || !_validasi()) return;

    final judul = _judulController.text.trim();
    final deskripsi = _deskripsiController.text.trim();
    final detail = _detailController.text.trim();
    final resepAwal = widget.resep;

    setState(() => _menyimpan = true);

    final berhasil = resepAwal == null
        ? await widget.viewModel.tambah(
            judul: judul,
            deskripsi: deskripsi,
            detail: detail,
            gambar: _pathGambar ?? '', // ViewModel masih meminta String
          )
        : await widget.viewModel.ubahresep(
            resep: resepAwal.copyWith(
              judul: judul,
              deskripsi: deskripsi,
              detail: detail,
              gambar: _pathGambar,
            ),
          );

    if (!mounted) return;
    setState(() => _menyimpan = false);

    if (berhasil) {
      Navigator.pop(context);
    } else {
      final pesan =
          widget.viewModel.state.pesanGagal ?? 'Gagal menyimpan resep.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(pesan)),
      );
      widget.viewModel.bersihkanPesanGagal();
    }
  }

  Widget _label(String teks) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          teks,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: _warnaTeks,
          ),
        ),
      ),
    );
  }

  Widget _kotakFoto() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: _pathGambar == null ? null : _pilihGambar,
        child: Container(
          height: 120,
          width: double.infinity,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            borderRadius: BorderRadius.circular(4),
          ),
          child: _pathGambar == null
              ? Center(
                  child: ElevatedButton(
                    onPressed: _pilihGambar,
                    child: const Text('Upload File'),
                  ),
                )
              : Image.file(
                  File(_pathGambar!),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) => Center(
                    child: ElevatedButton(
                      onPressed: _pilihGambar,
                      child: const Text('Upload File'),
                    ),
                  ),
                ),
        ),
      ),
    );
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
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.arrow_back, size: 32, color: _warnaTeks),
                ),
              ),
              _label('JUDUL RESEP'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _judulController,
                  maxLength: 100,
                  onChanged: (_) {
                    if (_errorJudul != null) setState(() => _errorJudul = null);
                  },
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    errorText: _errorJudul,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _label('DESKRIPSI RESEP (opsional)'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _deskripsiController,
                  minLines: 3,
                  maxLines: 5,
                  maxLength: 500,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _label('FOTO MASAKAN (opsional)'),
              _kotakFoto(),
              const SizedBox(height: 16),
              _label('DETAIL RESEP & CARA MEMASAK'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _detailController,
                  minLines: 8,
                  maxLines: 16,
                  onChanged: (_) {
                    if (_errorDetail != null) {
                      setState(() => _errorDetail = null);
                    }
                  },
                  decoration: InputDecoration(
                    hintText: 'Tulis alat, bahan, dan langkah memasak di sini',
                    border: const OutlineInputBorder(),
                    errorText: _errorDetail,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              TombolTambahResep(
                teks: _modeUbah ? 'SIMPAN PERUBAHAN' : 'SIMPAN RESEP',
                sedangMemuat: _menyimpan,
                onPressed: _simpan,
              ),
            ],
          ),
        ),
      ),
    );
  }
}