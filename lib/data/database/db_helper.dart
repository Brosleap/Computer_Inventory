import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();

  static const _version = 4;
  static Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'computer_inventory.db');
    return openDatabase(
      path,
      version: _version,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE departments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        created_at TEXT NOT NULL,
        created_by INTEGER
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
        created_by INTEGER,
        updated_by INTEGER,
        FOREIGN KEY (department_id) REFERENCES departments (id)
      )
    ''');

    await db.execute(
        'CREATE INDEX idx_computers_department ON computers (department_id)');

    await _createUsers(db);
    await _createRepairs(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // v1 -> v2៖ បន្ថែមតារាង users (បង្កើតតាមរចនាសម្ព័ន្ធចុងក្រោយបំផុតតែម្តង)
    if (oldVersion < 2) await _createUsers(db);

    // v2 -> v3៖ តួនាទី + ស្ថានភាពគណនី
    if (oldVersion >= 2 && oldVersion < 3) {
      await db
          .execute("ALTER TABLE users ADD COLUMN role TEXT NOT NULL DEFAULT 'user'");
      await db.execute(
          'ALTER TABLE users ADD COLUMN is_active INTEGER NOT NULL DEFAULT 1');
      // គណនីដែលមានស្រាប់ត្រូវបានបង្កើតពេល setup ដូច្នេះជា Admin
      await db.execute("UPDATE users SET role = 'admin'");
    }

    // ចាប់ពី v3៖ កត់ត្រាអ្នកបង្កើត/កែ
    if (oldVersion < 3) {
      await db.execute('ALTER TABLE departments ADD COLUMN created_by INTEGER');
      await db.execute('ALTER TABLE computers ADD COLUMN created_by INTEGER');
      await db.execute('ALTER TABLE computers ADD COLUMN updated_by INTEGER');
    }

    // v4៖ ប្រវត្តិជួសជុល
    if (oldVersion < 4) await _createRepairs(db);
  }

  Future<void> _createRepairs(Database db) async {
    await db.execute('''
      CREATE TABLE repairs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        computer_id INTEGER NOT NULL,
        repair_date TEXT NOT NULL,
        problem TEXT NOT NULL,
        solution TEXT,
        cost REAL,
        technician TEXT,
        created_by INTEGER,
        created_at TEXT NOT NULL,
        FOREIGN KEY (computer_id) REFERENCES computers (id) ON DELETE CASCADE
      )
    ''');
    await db.execute('CREATE INDEX idx_repairs_computer ON repairs (computer_id)');
  }

  Future<void> _createUsers(Database db) {
    return db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE COLLATE NOCASE,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL,
        role TEXT NOT NULL DEFAULT 'user',
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');
  }
}
