import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class SqliteDatabase {
  SqliteDatabase._internal();

  // satu instance database yang digunakan bersama
  static final SqliteDatabase instance = SqliteDatabase._internal();

  static const String _namaDatabase = 'buku_rasa.db';
  static const int _versiDatabase = 1;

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
        await db.execute('''
          CREATE TABLE resep (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            judul TEXT NOT NULL,
            deskripsi TEXT NOT NULL,
            alat TEXT NOT NULL,
            bahan TEXT NOT NULL,
            langkah TEXT NOT NULL,
            createdAt TEXT NOT NULL,
            gambar TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE favorite (
            idFavorite INTEGER PRIMARY KEY AUTOINCREMENT,
            idResep INTEGER NOT NULL UNIQUE,
            FOREIGN KEY (idResep)
              REFERENCES resep (id)
              ON DELETE CASCADE
          )
        ''');
      },

      onUpgrade: (db, versiLama, versiBaru) async {
        if (versiLama < 2) {
          await db.execute(
            'ALTER TABLE resep ADD COLUMN gambar TEXT',
          );
        }
      },
    );
  }

  // menutup koneksi database
  Future<void> close() async {
    final db = await _bukaDatabase;
    _bukaDatabase = null;
    await db?.close();
  }
}