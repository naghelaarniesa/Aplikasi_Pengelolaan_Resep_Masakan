import 'dart:convert';

import '../database/sqlite_database.dart';
import 'resep_data_source.dart';

class SqliteResepDataSource implements ResepDataSource {
  final SqliteDatabase _database;

  SqliteResepDataSource({
    SqliteDatabase? database,
  }) : _database = database ?? SqliteDatabase.instance;

  static const String _namaTabel = 'resep';

  // mengambil seluruh data resep
  @override
  Future<List<BarisResep>> queryAll() async {
    final db = await _database.database;

    final hasil = await db.query(_namaTabel);

    return hasil.map(_ubahKeBarisResep).toList();
  }

  // mengambil satu resep berdasarkan ID
  @override
  Future<BarisResep?> queryById(int id) async {
    final db = await _database.database;

    final hasil = await db.query(
      _namaTabel,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (hasil.isEmpty) return null;

    return _ubahKeBarisResep(hasil.first);
  }

  // menambahkan resep baru
  @override
  Future<int> insert(BarisResep map) async {
    final db = await _database.database;

    final hasil = await db.insert(
      _namaTabel,
      _ubahKeDataDatabase(map),
    );

    return hasil;
  }

  // mengubah data resep
  @override
  Future<bool> update(BarisResep map) async {
    final db = await _database.database;

    final id = map['id'];

    if (id is! int) {
      throw ArgumentError('ID resep harus berupa int.');
    }

    final hasil = await db.update(
      _namaTabel,
      _ubahKeDataDatabase(map),
      where: 'id = ?',
      whereArgs: [id],
    );

    // false jika tidak ada baris dengan ID tersebut
    return hasil > 0;
  }

  // menghapus resep berdasarkan ID
  @override
  Future<bool> delete(int id) async {
    final db = await _database.database;

    final hasil = await db.delete(
      _namaTabel,
      where: 'id = ?',
      whereArgs: [id],
    );

    // false jika tidak ada baris dengan ID tersebut
    return hasil > 0;
  }

  // mengubah BarisResep menjadi format penyimpanan SQLite
  Map<String, Object?> _ubahKeDataDatabase(BarisResep map) {
    final detail = Map<String, Object?>.from(
      map['detail'] as Map,
    );

    return {
      'judul': map['judul'],
      'deskripsi': map['deskripsi'],
      'alat': jsonEncode(detail['alat']),
      'bahan': jsonEncode(detail['bahan']),
      'langkah': jsonEncode(detail['langkah']),
      'createdAt': map['createdAt'],
      'gambar': map['gambar'],
    };
  }

  // mengubah data SQLite menjadi BarisResep
  BarisResep _ubahKeBarisResep(Map<String, Object?> map) {
    return {
      'id': map['id'],
      'judul': map['judul'],
      'deskripsi': map['deskripsi'],
      'detail': {
        'alat': List<String>.from(
          jsonDecode(map['alat'] as String),
        ),
        'bahan': List<String>.from(
          jsonDecode(map['bahan'] as String),
        ),
        'langkah': List<String>.from(
          jsonDecode(map['langkah'] as String),
        ),
      },
      'createdAt': map['createdAt'],
      'gambar': map['gambar'],
    };
  }
}