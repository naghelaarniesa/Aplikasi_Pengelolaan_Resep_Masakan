import 'dart:convert';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class SqliteDatabase {
  SqliteDatabase._internal();

  // satu instance database yang digunakan bersama
  static final SqliteDatabase instance = SqliteDatabase._internal();

  static const String _namaDatabase = 'buku_rasa.db';
  static const int _versiDatabase = 3;

  // yang disimpan adalah futurenya, bukan databasenya
  Future<Database>? _bukaDatabase;

  Future<Database> get database => _bukaDatabase ??= _buka();

  Future<Database> _buka() async {
    final lokasiDatabase = join(await getDatabasesPath(), _namaDatabase);

    return openDatabase(
      lokasiDatabase,
      version: _versiDatabase,

      // mengaktifkan foreign key
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },

      // membuat tabel ketika database pertama kali dibuat
      onCreate: (db, version) async {
        await _buatTabelResep(db);
        await _buatTabelFavorite(db);
      },

      onUpgrade: (db, versiLama, versiBaru) async {
        if (versiLama < 2) {
          await db.execute('ALTER TABLE resep ADD COLUMN gambar TEXT');
        }
        if (versiLama < 3) {
          await _migrasiKeKolomDetail(db);
        }
      },
    );
  }

  static Future<void> _buatTabelResep(Database db) async {
    await db.execute('''
      CREATE TABLE resep (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        judul TEXT NOT NULL,
        deskripsi TEXT NOT NULL,
        detail TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        gambar TEXT
      )
    ''');
  }

  static Future<void> _buatTabelFavorite(Database db) async {
    await db.execute('''
      CREATE TABLE favorite (
        idFavorite INTEGER PRIMARY KEY AUTOINCREMENT,
        idResep INTEGER NOT NULL UNIQUE,
        FOREIGN KEY (idResep)
          REFERENCES resep (id)
          ON DELETE CASCADE
      )
    ''');
  }

  // Versi 3: kolom alat, bahan, dan langkah digabung menjadi satu kolom detail.
  // Data lama dibaca dulu, tabel dibuat ulang, lalu data dimasukkan kembali
  // dengan id yang sama supaya data favorite tidak hilang.
  static Future<void> _migrasiKeKolomDetail(Database db) async {
    final resepLama = await db.query('resep');
    final favoriteLama = await db.query('favorite');

    // favorite harus dihapus lebih dulu karena merujuk ke resep
    await db.execute('DROP TABLE favorite');
    await db.execute('DROP TABLE resep');

    await _buatTabelResep(db);
    await _buatTabelFavorite(db);

    for (final baris in resepLama) {
      await db.insert('resep', {
        'id': baris['id'],
        'judul': baris['judul'],
        'deskripsi': baris['deskripsi'],
        'detail': _gabungDetailLama(baris),
        'createdAt': baris['createdAt'],
        'gambar': baris['gambar'],
      });
    }

    for (final baris in favoriteLama) {
      await db.insert('favorite', {
        'idFavorite': baris['idFavorite'],
        'idResep': baris['idResep'],
      });
    }
  }

  static String _gabungDetailLama(Map<String, Object?> baris) {
    String bagian(String judul, Object? json) {
      final daftar = json is String
          ? List<String>.from(jsonDecode(json) as List)
          : <String>[];
      return '$judul\n${daftar.join('\n')}';
    }

    return [
      bagian('ALAT', baris['alat']),
      bagian('BAHAN', baris['bahan']),
      bagian('LANGKAH', baris['langkah']),
    ].join('\n\n');
  }

  // menutup koneksi database
  Future<void> close() async {
    final db = await _bukaDatabase;
    _bukaDatabase = null;
    await db?.close();
  }
}
