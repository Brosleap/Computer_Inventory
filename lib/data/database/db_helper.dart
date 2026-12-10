import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();

  static Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'computer_inventory.db');
    return openDatabase(
      path,
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE departments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE computers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        asset_code TEXT NOT NULL,
        brand TEXT,
        model TEXT,
        type TEXT NOT NULL,
        cpu TEXT,
        ram TEXT,
        storage TEXT,
        os TEXT,
        serial_number TEXT,
        ip_address TEXT,
        user_name TEXT,
        department_id INTEGER NOT NULL,
        status TEXT NOT NULL,
        purchase_date TEXT,
        photo_path TEXT,
        note TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (department_id) REFERENCES departments (id)
      )
    ''');

    await db.execute(
        'CREATE INDEX idx_computers_department ON computers (department_id)');
  }
}
