import 'package:flutter/foundation.dart';

import 'kegagalan.dart';
import '../data/repositories/resep_repository_lokal.dart';
import '../data/repositories/favorite_repository.dart';
import '../models/resep.dart';
import '../models/detail_resep.dart';
import 'state_daftar_resep.dart';

class ViewModelDaftarResep extends ChangeNotifier {
  ViewModelDaftarResep(this.repositori, this.favorite);

  final ResepRepositoryLokal repositori;
  final FavoriteRepository favorite;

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
    if (_dibuang) return;
    _state = baru;
    jumlahPemberitahuan++;
    notifyListeners();
  }

  // Memuat data resep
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

  // Menambahkan resep baru
  Future<bool> tambah({
    required String judul,
    required String deskripsi,
    required DetailResep detail,
    required String gambar,
  }) async {
    try {
      await repositori.tambah(
        judul: judul,
        deskripsi: deskripsi,
        detail: detail,
        gambar: gambar,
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

  Future<bool> ubahresep({required Resep resep}) async {
    try {
      await repositori.ubah(resep);
      await muat();
      return true;
    } on Kegagalan catch (k) {
      _ubah(_state.salinDengan(pesanGagal: k.pesan));
      return false;
    } catch (e) {
      debugPrint('Kegagalan tak terduga saat menyimpan: $e');
      _ubah(_state.salinDengan(pesanGagal: 'Tugas gagal disimpan. Coba lagi.'));
      return false;
    }
  }

  // Menambahkan resep ke daftar favorite
  Future<bool> tambahFavorite({required int id}) async {
    try {
      await favorite.tambah(id);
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

  // Menghapus resep
  Future<bool> hapus(int id) async {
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
