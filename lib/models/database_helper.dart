import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/amalan.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'amalan_database.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE amalan(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT,
        isCompleted INTEGER,
        catatan TEXT,
        kategori TEXT,
        tanggal TEXT
      )
    ''');
  }

  Future<int> insertAmalan(Amalan amalan) async {
    final db = await database;
    return await db.insert('amalan', amalan.toMap());
  }

  Future<List<Amalan>> getAmalanHariIni() async {
    final db = await database;
    final DateTime now = DateTime.now();
    // Use date prefix (YYYY-MM-DD) so records for the whole day are matched
    final String datePrefix = '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';

    final List<Map<String, dynamic>> maps = await db.query(
      'amalan',
      where: 'tanggal LIKE ?',
      whereArgs: ['$datePrefix%'],
    );

    return List.generate(maps.length, (i) => Amalan.fromMap(maps[i]));
  }

  /// Get amalan entries for a specific date (matches YYYY-MM-DD prefix)
  Future<List<Amalan>> getAmalanForDate(DateTime date) async {
    final db = await database;
    final String datePrefix = '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';

    final List<Map<String, dynamic>> maps = await db.query(
      'amalan',
      where: 'tanggal LIKE ?',
      whereArgs: ['$datePrefix%'],
    );

    return List.generate(maps.length, (i) => Amalan.fromMap(maps[i]));
  }

  Future<int> updateAmalan(Amalan amalan) async {
    final db = await database;
    return await db.update(
      'amalan',
      amalan.toMap(),
      where: 'id = ?',
      whereArgs: [amalan.id],
    );
  }

  Future<int> deleteAmalan(int id) async {
    final db = await database;
    return await db.delete(
      'amalan',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
