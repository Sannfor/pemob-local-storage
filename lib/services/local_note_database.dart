import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/catatan.dart';

/// Akses SQLite untuk catatan. Database bersifat persisten di penyimpanan
/// internal aplikasi dan tetap ada setelah aplikasi ditutup.
class LocalNoteDatabase {
  LocalNoteDatabase({this.lokasiKhusus});

  static final LocalNoteDatabase instance = LocalNoteDatabase();
  static const String namaDatabase = 'localnote.db';
  static const String namaTabel = 'catatan';
  static const int versi = 1;

  final String? lokasiKhusus;
  Database? _database;

  Future<Database> get database async {
    return _database ??= await _buka();
  }

  Future<Database> _buka() async {
    final String lokasi =
        lokasiKhusus ?? p.join(await getDatabasesPath(), namaDatabase);
    return openDatabase(
      lokasi,
      version: versi,
      onConfigure: (Database db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE $namaTabel (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            judul TEXT NOT NULL,
            isi TEXT NOT NULL,
            kategori TEXT NOT NULL,
            dibuat INTEGER NOT NULL,
            diperbarui INTEGER NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> tambah(Catatan catatan) async {
    final Database db = await database;
    final Map<String, Object?> data = catatan.keMap()..remove('id');
    return db.insert(namaTabel, data);
  }

  Future<int> perbarui(Catatan catatan) async {
    final int? id = catatan.id;
    if (id == null) {
      throw ArgumentError('Catatan tanpa id tidak dapat diperbarui.');
    }
    final Database db = await database;
    return db.update(
      namaTabel,
      catatan.keMap()..remove('id'),
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<List<Catatan>> ambilSemua() async {
    final Database db = await database;
    final List<Map<String, Object?>> rows = await db.query(
      namaTabel,
      orderBy: 'diperbarui DESC, id DESC',
    );
    return rows.map(Catatan.dariMap).toList(growable: false);
  }

  Future<int> hapus(int id) async {
    final Database db = await database;
    return db.delete(namaTabel, where: 'id = ?', whereArgs: <Object?>[id]);
  }

  Future<void> tutup() async {
    final Database? db = _database;
    _database = null;
    await db?.close();
  }
}
