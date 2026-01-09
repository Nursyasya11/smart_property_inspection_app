import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/inspection.dart';

class DBHelper {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await initDB();
    return _db!;
  }

  Future<Database> initDB() async {
    final path = join(await getDatabasesPath(), 'inspection.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE tbl_inspections (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            property_name TEXT,
            description TEXT,
            rating TEXT,
            latitude REAL,
            longitude REAL,
            date_created TEXT,
            photos TEXT
          )
        ''');
      },
    );
  }

  Future<int> insertInspection(Inspection inspection) async {
    final db = await database;
    return await db.insert('tbl_inspections', inspection.toMap());
  }

  Future<List<Inspection>> getInspections() async {
    final db = await database;
    final result = await db.query('tbl_inspections', orderBy: 'id DESC');
    return result.map((e) => Inspection.fromMap(e)).toList();
  }

  Future<void> deleteInspection(int id) async {
    final db = await database;
    await db.delete('tbl_inspections', where: 'id=?', whereArgs: [id]);
  }
}
