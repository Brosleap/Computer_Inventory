import '../database/db_helper.dart';
import '../models/repair.dart';

class RepairRepository {
  Future<List<Repair>> getByComputer(int computerId) async {
    final db = await DbHelper.instance.database;
    final rows = await db.rawQuery('''
      SELECT r.*, u.username AS created_by_name
      FROM repairs r
      LEFT JOIN users u ON u.id = r.created_by
      WHERE r.computer_id = ?
      ORDER BY r.repair_date DESC, r.id DESC
    ''', [computerId]);
    return rows.map(Repair.fromMap).toList();
  }

  Future<int> insert(Repair r, {int? createdBy}) async {
    final db = await DbHelper.instance.database;
    final map = r.toMap()
      ..remove('id')
      ..['created_by'] = createdBy;
    return db.insert('repairs', map);
  }

  Future<int> update(Repair r) async {
    final db = await DbHelper.instance.database;
    // មិនកែអ្នកកត់ត្រា និងថ្ងៃកត់ត្រាដើម
    final map = r.toMap()
      ..remove('created_by')
      ..remove('created_at');
    return db.update('repairs', map, where: 'id = ?', whereArgs: [r.id]);
  }

  Future<int> delete(int id) async {
    final db = await DbHelper.instance.database;
    return db.delete('repairs', where: 'id = ?', whereArgs: [id]);
  }
}
