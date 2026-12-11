import '../database/db_helper.dart';
import '../models/department.dart';

/// នាយកដ្ឋាន + ចំនួន computer ក្នុងនាយកដ្ឋាននោះ
class DepartmentSummary {
  final Department department;
  final int computerCount;

  const DepartmentSummary(this.department, this.computerCount);
}

class DepartmentRepository {
  Future<List<Department>> getAll() async {
    final db = await DbHelper.instance.database;
    final rows = await db.query('departments', orderBy: 'name COLLATE NOCASE');
    return rows.map(Department.fromMap).toList();
  }

  Future<List<DepartmentSummary>> getAllWithCount() async {
    final db = await DbHelper.instance.database;
    final rows = await db.rawQuery('''
      SELECT d.*, u.username AS created_by_name, COUNT(c.id) AS computer_count
      FROM departments d
      LEFT JOIN computers c ON c.department_id = d.id
      LEFT JOIN users u ON u.id = d.created_by
      GROUP BY d.id
      ORDER BY d.name COLLATE NOCASE
    ''');
    return rows
        .map((m) => DepartmentSummary(
              Department.fromMap(m),
              (m['computer_count'] as int?) ?? 0,
            ))
        .toList();
  }

  Future<int> insert(Department d) async {
    final db = await DbHelper.instance.database;
    return db.insert('departments', d.toMap()..remove('id'));
  }

  Future<int> update(Department d) async {
    final db = await DbHelper.instance.database;
    // មិនកែអ្នកបង្កើត និងថ្ងៃបង្កើតដើម
    final map = d.toMap()
      ..remove('created_by')
      ..remove('created_at');
    return db.update('departments', map, where: 'id = ?', whereArgs: [d.id]);
  }

  Future<int> computerCount(int departmentId) async {
    final db = await DbHelper.instance.database;
    final r = await db.rawQuery(
        'SELECT COUNT(*) AS c FROM computers WHERE department_id = ?',
        [departmentId]);
    return (r.first['c'] as int?) ?? 0;
  }

  Future<int> delete(int id) async {
    final db = await DbHelper.instance.database;
    return db.delete('departments', where: 'id = ?', whereArgs: [id]);
  }
}
