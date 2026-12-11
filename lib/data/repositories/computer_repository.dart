import '../database/db_helper.dart';
import '../models/computer.dart';

class ComputerRepository {
  Future<List<Computer>> getAll({int? departmentId, String? query}) async {
    final db = await DbHelper.instance.database;
    final where = <String>[];
    final args = <Object?>[];

    if (departmentId != null) {
      where.add('c.department_id = ?');
      args.add(departmentId);
    }
    if (query != null && query.trim().isNotEmpty) {
      where.add('(c.asset_code LIKE ? OR c.brand LIKE ? OR c.model LIKE ? '
          'OR c.user_name LIKE ?)');
      final q = '%${query.trim()}%';
      args.addAll([q, q, q, q]);
    }

    final rows = await db.rawQuery('''
      SELECT c.*,
             cu.username AS created_by_name,
             uu.username AS updated_by_name
      FROM computers c
      LEFT JOIN users cu ON cu.id = c.created_by
      LEFT JOIN users uu ON uu.id = c.updated_by
      ${where.isEmpty ? '' : 'WHERE ${where.join(' AND ')}'}
      ORDER BY c.updated_at DESC
    ''', args);
    return rows.map(Computer.fromMap).toList();
  }

  Future<int> insert(Computer c) async {
    final db = await DbHelper.instance.database;
    return db.insert('computers', c.toMap()..remove('id'));
  }

  Future<int> update(Computer c) async {
    final db = await DbHelper.instance.database;
    // មិនកែអ្នកបង្កើត និងថ្ងៃបង្កើតដើម
    final map = c.toMap()
      ..['updated_at'] = DateTime.now().toIso8601String()
      ..remove('created_by')
      ..remove('created_at');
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
