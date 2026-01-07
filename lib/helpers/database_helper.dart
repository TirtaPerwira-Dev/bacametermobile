import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/master_model.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get db async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /*Future<Database> _initDatabase() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'dbmeter.db');

    // Copy database dari assets jika belum ada
    final exists = await databaseExists(path);
    if (!exists) {
      print('📦 Copy database from assets...');
      try {
        await Directory(dirname(path)).create(recursive: true);
        // 🔥 Path ini yang benar
        ByteData data = await rootBundle.load('assets/database/dbmeter.db');
        List<int> bytes =
            data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
        await File(path).writeAsBytes(bytes, flush: true);
      } catch (e) {
        print('❌ Error copying database: $e');
      }
    } else {
      print('✅ Database sudah ada di lokal');
    }

    return await openDatabase(
      path,
      version: 1,
      readOnly: false,
    );
  }
*/
Future<Database> _initDatabase() async {
  final databasePath = await getDatabasesPath();
  final path = join(databasePath, 'dbmeter.db');

  return await openDatabase(
    path,
    version: 1,
    onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE master (
          _id INTEGER PRIMARY KEY AUTOINCREMENT,
          nopel TEXT,
          nama TEXT,
          alamat TEXT,
          rayon TEXT,
          kelurahan TEXT,
          lalu DOUBLE,
          status TEXT,
          lati DOUBLE,
          longi DOUBLE,
          alti DOUBLE,
          time TEXT
        );
      ''');

      await db.execute('''
        CREATE TABLE bacaan (
          _id INTEGER PRIMARY KEY,
          tglbaca TEXT, 
          waktu TEXT, 
          nopel TEXT,
          nama TEXT,
          alamat TEXT,
          lalu DOUBLE,
          ini DOUBLE ,
          cater TEXT,
          rayon TEXT, 
           periode text, 
          status INT,
          ket TEXT,
          lati DOUBLE,
          longi DOUBLE,
          alti DOUBLE,
          time TEXT,
          isUploaded INTEGER DEFAULT 0,
          photopath TEXT
        );
      ''');
    },
  );
}

  Future<int> insert(String table, Map<String, dynamic> data) async {
    final dbClient = await db;
    return await dbClient.insert(table, data);
  }

  Future<List<Map<String, dynamic>>> getAll(String table) async {
    final dbClient = await db;
    return await dbClient.query(table);
  }

  Future<int> update(String table, Map<String, dynamic> data, String where, List<dynamic> whereArgs) async {
    final dbClient = await db;
    return await dbClient.update(table, data, where: where, whereArgs: whereArgs);
  }

  Future<int> delete(String table, String where, List<dynamic> whereArgs) async {
    final dbClient = await db;
    return await dbClient.delete(table, where: where, whereArgs: whereArgs);
  }

  Future<int> count(String table) async {
    final dbClient = await db;
    return Sqflite.firstIntValue(await dbClient.rawQuery('SELECT COUNT(*) FROM $table')) ?? 0;
  }

  // Tambahan opsional (kalau kamu pakai model Master)
  Future<List<Master>> getAllPelanggan() async {
    final dbClient = await db;
    final maps = await dbClient.query('master');
    return maps.map((e) => Master.fromMap(e)).toList();
  }
  Future<int> updateUploadedStatus(int id) async {
  final dbClient = await db;

  return await dbClient.update(
    'bacaan',
    {'isUploaded': 1},
    where: '_id = ?',
    whereArgs: [id],
  );
}

}
