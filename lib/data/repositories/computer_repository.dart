import '../database/db_helper.dart';
import '../models/computer.dart';

class ComputerRepository {
  Future<List<Computer>> getAll({int? departmentId, String? query}) async {
    final db = await DbHelper.instance.database;
    final where = <String>[];
    final args = <Object?>[];

    if (departmentId != null) {
      where.add('department_id = ?');
      args.add(departmentId);
    }
    if (query != null && query.trim().isNotEmpty) {
      where.add('(asset_code LIKE ? OR brand LIKE ? OR model LIKE ? '
          'OR user_name LIKE ?)');
      final q = '%${query.trim()}%';
      args.addAll([q, q, q, q]);
    }

    final rows = await db.query(
      'computers',
      where: where.isEmpty ? null : where.join(' AND '),
      whereArgs: args,
      orderBy: 'updated_at DESC',
    );
    return rows.map(Computer.fromMap).toList();
  }

  Future<int> insert(Computer c) async {
    final db = await DbHelper.instance.database;
    return db.insert('computers', c.toMap()..remove('id'));
  }

  Future<int> update(Computer c) async {
    final db = await DbHelper.instance.database;
    final map = c.toMap()..['updated_at'] = DateTime.now().toIso8601String();
    return db.update('computers', map, where: 'id = ?', whereArgs: [c.id]);
  }

  Future<int> delete(int id) async {
    final db = await DbHelper.instance.database;
    return db.delete('computers', where: 'id = ?', whereArgs: [id]);
  }

  Future<bool> assetCodeExists(String code, {int? excludeId}) async {
    final db = await DbHelper.instance.database;
    final r = await db.query(
      'computers',
      columns: ['id'],
      where: excludeId == null ? 'asset_code = ?' : 'asset_code = ? AND id != ?',
      whereArgs: excludeId == null ? [code] : [code, excludeId],
      limit: 1,
    );
    return r.isNotEmpty;
  }

  Future<int> count() async {
    final db = await DbHelper.instance.database;
    final r = await db.rawQuery('SELECT COUNT(*) AS c FROM computers');
    return (r.first['c'] as int?) ?? 0;
  }
}
