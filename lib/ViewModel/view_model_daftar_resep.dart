import 'package:flutter/foundation.dart';

import 'kegagalan.dart';
import '../data/repositories/resep_exceptions.dart';
import '../data/repositories/resep_repository_lokal.dart';
import '../data/repositories/favorite_repository_lokal.dart';
import '../models/favorite.dart';
import '../models/resep.dart';
import 'state_daftar_favorite.dart' as state_favori;
import 'state_daftar_resep.dart';

class ViewModelDaftarResep extends ChangeNotifier {
  ViewModelDaftarResep(this.repositori, this.favorite);

  final ResepRepositoryLokal repositori;
  final FavoriteRepositoryLokal favorite;

  StateDaftarResep _state = const StateDaftarResep();
  state_favori.StatedaftarFavorite _statefav =
      const state_favori.StatedaftarFavorite();

  StateDaftarResep get state => _state;
  state_favori.StatedaftarFavorite get statefav => _statefav;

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

  void _ubahfav(state_favori.StatedaftarFavorite favbaru) {
    if (_dibuang) return;
    _statefav = favbaru;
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

  Future<void> muatFavorite() async {
    _ubahfav(
      const state_favori.StatedaftarFavorite(
        status: state_favori.StatusMuat.memuat,
      ),
    );
    try {
      final List<Favorite> daftar = await favorite.muatSemua();
      _ubahfav(
        state_favori.StatedaftarFavorite(
          status: state_favori.StatusMuat.siap,
          favorite: daftar,
        ),
      );
    } on Kegagalan catch (k) {
      _ubahfav(
        state_favori.StatedaftarFavorite(
          status: state_favori.StatusMuat.gagal,
          pesanGagal: k.pesan,
        ),
      );
    } catch (e) {
      debugPrint('Kegagalan tak terduga saat memuat: $e');
      _ubahfav(
        const state_favori.StatedaftarFavorite(
          status: state_favori.StatusMuat.gagal,
          pesanGagal: 'Terjadi kesalahan tak terduga. Coba muat ulang.',
        ),
      );
    }
  }

  // Menambahkan resep baru
  Future<bool> tambah({
    required String judul,
    required String deskripsi,
    required String detail,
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
    } on BarisTidakAda catch (k) {
      _ubah(_state.salinDengan(pesanGagal: k.toString()));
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
      await muatFavorite();
      return true;
    } on BarisTidakAda catch (k) {
      _ubahfav(_statefav.salinDengan(pesanGagal: k.toString()));
      return false;
    } catch (e) {
      debugPrint('Kegagalan tak terduga saat menambah: $e');
      _ubahfav(
        _statefav.salinDengan(pesanGagal: 'Tugas gagal disimpan. Coba lagi.'),
      );
      return false;
    }
  }

  // Menghapus resep
  Future<bool> hapus(int id) async {
    try {
      await repositori.hapus(id);
      await muat();
      return true;
    } on BarisTidakAda catch (k) {
      _ubah(_state.salinDengan(pesanGagal: k.toString()));
      return false;
    } catch (e) {
      debugPrint('Kegagalan tak terduga saat menghapus: $e');
      _ubah(_state.salinDengan(pesanGagal: 'Tugas gagal dihapus. Coba lagi.'));
      return false;
    }
  }

  Future<bool> hapusfav(int id) async {
    try {
      await favorite.hapus(id);
      await muatFavorite();
      return true;
    } on FavoriteTidakAda catch (k) {
      _ubahfav(_statefav.salinDengan(pesanGagal: k.toString()));
      return false;
    } catch (e) {
      debugPrint('Kegagalan tak terduga saat menghapus: $e');
      _ubahfav(
        _statefav.salinDengan(pesanGagal: 'Tugas gagal dihapus. Coba lagi.'),
      );
      return false;
    }
  }

  void bersihkanPesanGagal() {
    if (_state.pesanGagal == null) return;
    _ubah(_state.salinDengan(hapusPesanGagal: true));
  }

  void bersihkanPesanFavoriteGagal() {
    if (_statefav.pesanGagal == null) return;
    _ubahfav(_statefav.salinDengan(hapusPesanGagal: true));
  }
}
