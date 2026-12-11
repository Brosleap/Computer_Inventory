import 'package:sqflite/sqflite.dart';

import '../../core/password_hasher.dart';
import '../database/db_helper.dart';
import '../models/app_user.dart';

class AuthRepository {
  Future<int> userCount() async {
    final db = await DbHelper.instance.database;
    return Sqflite.firstIntValue(
            await db.rawQuery('SELECT COUNT(*) FROM users')) ??
        0;
  }

  Future<int> activeAdminCount() async {
    final db = await DbHelper.instance.database;
    return Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM users WHERE role = 'admin' AND is_active = 1")) ??
        0;
  }

  Future<List<AppUser>> getAll() async {
    final db = await DbHelper.instance.database;
    final rows = await db.query('users', orderBy: 'username COLLATE NOCASE');
    return rows.map(AppUser.fromMap).toList();
  }

  Future<AppUser?> getById(int id) async {
    final db = await DbHelper.instance.database;
    final rows =
        await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  /// បង្កើតអ្នកប្រើថ្មី (throw DatabaseException ប្រសិនបើឈ្មោះស្ទួន)
  Future<AppUser> create(
    String username,
    String password, {
    UserRole role = UserRole.user,
  }) async {
    final db = await DbHelper.instance.database;
    final salt = PasswordHasher.generateSalt();
    final id = await db.insert('users', {
      'username': username,
      'password_hash': PasswordHasher.hash(password, salt),
      'salt': salt,
      'role': role.name,
      'is_active': 1,
      'created_at': DateTime.now().toIso8601String(),
    });
    return AppUser(id: id, username: username, role: role);
  }

  /// ពិនិត្យឈ្មោះ និងពាក្យសម្ងាត់ ត្រឡប់ null បើមិនត្រឹមត្រូវ
  /// (អ្នកហៅត្រូវពិនិត្យ isActive ដោយខ្លួនឯង)
  Future<AppUser?> verify(String username, String password) async {
    final db = await DbHelper.instance.database;
    final rows = await db.query('users',
        where: 'username = ?', whereArgs: [username], limit: 1);
    if (rows.isEmpty) return null;

    final row = rows.first;
    final expected = row['password_hash'] as String;
    final actual = PasswordHasher.hash(password, row['salt'] as String);
    return expected == actual ? AppUser.fromMap(row) : null;
  }

  Future<void> updatePassword(int id, String newPassword) async {
    final db = await DbHelper.instance.database;
    final salt = PasswordHasher.generateSalt();
    await db.update(
      'users',
      {
        'password_hash': PasswordHasher.hash(newPassword, salt),
        'salt': salt,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> setRole(int id, UserRole role) async {
    final db = await DbHelper.instance.database;
    await db.update('users', {'role': role.name},
        where: 'id = ?', whereArgs: [id]);
  }

  Future<void> setActive(int id, bool active) async {
    final db = await DbHelper.instance.database;
    await db.update('users', {'is_active': active ? 1 : 0},
        where: 'id = ?', whereArgs: [id]);
  }
}
