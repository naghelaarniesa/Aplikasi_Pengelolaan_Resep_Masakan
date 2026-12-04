import 'package:flutter/foundation.dart';

import 'kegagalan.dart';
import 'repositori_resep.dart';
import 'resep.dart';
import 'state.dart';

class ViewModelDaftarTugas extends ChangeNotifier {
  ViewModelDaftarTugas(this.repositori);

  final RepositoriResep repositori;

  StateDaftarResep _state = const StateDaftarResep();

  StateDaftarResep get state => _state;

  int jumlahPemberitahuan = 0;

  bool _dibuang = false;

  @override
  void dispose() {
    _dibuang = true;
    super.dispose();
  }

  void _ubah(StateDaftarResep baru) {
    // Operasi async dapat selesai setelah pemilik membuang ViewModel.
    if (_dibuang) return;
    _state = baru;
    jumlahPemberitahuan++;
    notifyListeners();
  }

  Future<void> muat() async {
    _ubah(const StateDaftarResep(status: StatusMuat.memuat));
    try {
      final List<Resep> daftar = await repositori.muatSemua();
      _ubah(StateDaftarResep(status: StatusMuat.siap, daftar: daftar));
    } on Kegagalan catch (k) {
      _ubah(StateDaftarResep(status: StatusMuat.gagal, pesanGagal: k.pesan));
    } catch (e) {
      debugPrint('Kegagalan tak terduga saat memuat: $e');
      _ubah(
        const StateDaftarResep(
          status: StatusMuat.gagal,
          pesanGagal: 'Terjadi kesalahan tak terduga. Coba muat ulang.',
        ),
      );
    }
  }

  Future<bool> tambah({
    required String judul,
    required String deskripsi,
    required String kategori,
    required List<String> alat,
    required List<String> bahan,
    required List<String> langkah,
  }) async {
    try {
      await repositori.tambah(
        judul: judul,
        deskripsi: deskripsi,
        kategori: kategori,
        alat: alat,
        bahan: bahan,
        langkah: langkah,
      );
      await muat();
      return true;
    } on Kegagalan catch (k) {
      _ubah(_state.salinDengan(pesanGagal: k.pesan));
      return false;
    } catch (e) {
      debugPrint('Kegagalan tak terduga saat menambah: $e');
      _ubah(_state.salinDengan(pesanGagal: 'Tugas gagal disimpan. Coba lagi.'));
      return false;
    }
  }

  Future<bool> ubahStatus(Resep tugas) async {
    try {
      await repositori.ubahStatus(tugas);
      await muat();
      return true;
    } on Kegagalan catch (k) {
      _ubah(_state.salinDengan(pesanGagal: k.pesan));
      return false;
    } catch (e) {
      debugPrint('Kegagalan tak terduga saat mengubah status: $e');
      _ubah(
        _state.salinDengan(pesanGagal: 'Status tugas gagal diubah. Coba lagi.'),
      );
      return false;
    }
  }

  Future<bool> hapus(String id) async {
    try {
      await repositori.hapus(id);
      await muat();
      return true;
    } on Kegagalan catch (k) {
      _ubah(_state.salinDengan(pesanGagal: k.pesan));
      return false;
    } catch (e) {
      debugPrint('Kegagalan tak terduga saat menghapus: $e');
      _ubah(_state.salinDengan(pesanGagal: 'Tugas gagal dihapus. Coba lagi.'));
      return false;
    }
  }

  void bersihkanPesanGagal() {
    if (_state.pesanGagal == null) return;
    _ubah(_state.salinDengan(hapusPesanGagal: true));
  }
}
