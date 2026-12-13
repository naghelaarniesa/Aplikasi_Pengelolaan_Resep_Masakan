import 'package:sqflite/sqflite.dart';

import '../database/sqlite_database.dart';
import 'favorite_data_source.dart';

class SqliteFavoriteDataSource implements FavoriteDataSource {
  final SqliteDatabase _database;

  SqliteFavoriteDataSource({
    SqliteDatabase? database,
  }) : _database = database ?? SqliteDatabase.instance;

  static const String _namaTabel = 'favorite';

  @override
  Future<List<BarisFavorite>> queryAll() async {
    final db = await _database.database;

    final hasil = await db.query(_namaTabel);

    return hasil;
  }

  @override
  Future<BarisFavorite?> queryByResepId(int idResep) async {
    final db = await _database.database;

    final hasil = await db.query(
      _namaTabel,
      where: 'idResep = ?',
      whereArgs: [idResep],
      limit: 1,
    );

    if (hasil.isEmpty) return null;

    return hasil.first;
  }

  @override
  Future<BarisFavorite> insert(BarisFavorite map) async {
    final db = await _database.database;

    final idResep = map['idResep'];

    if (idResep is! int) {
      throw ArgumentError('ID resep harus berupa int.');
    }

    // Memeriksa apakah resep sudah difavoritkan.
    final favoriteLama = await queryByResepId(idResep);

    if (favoriteLama != null) {
      return favoriteLama;
    }

    // Menambahkan data favorite baru.
    await db.insert(
      _namaTabel,
      {'idResep': idResep},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    // Mengambil kembali data yang sudah disimpan.
    final favoriteBaru = await queryByResepId(idResep);

    if (favoriteBaru == null) {
      throw StateError('Data favorite gagal disimpan.');
    }

    return favoriteBaru;
  }

  @override
  Future<bool> delete(int idResep) async {
    final db = await _database.database;

    final hasil = await db.delete(
      _namaTabel,
      where: 'idResep = ?',
      whereArgs: [idResep],
    );

    return hasil > 0;
  }

  @override
  Future<bool> exists(int idResep) async {
    final favorite = await queryByResepId(idResep);

    return favorite != null;
  }
}