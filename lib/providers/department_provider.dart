import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../data/models/department.dart';
import '../data/repositories/department_repository.dart';
import 'repository_providers.dart';

/// Methods return null when successful, or an error message to show the user.
class DepartmentNotifier extends AsyncNotifier<List<DepartmentSummary>> {
  DepartmentRepository get _repo => ref.read(departmentRepositoryProvider);

  @override
  Future<List<DepartmentSummary>> build() => _repo.getAllWithCount();

  Future<void> _reload() async {
    state = await AsyncValue.guard(_repo.getAllWithCount);
  }

  Future<String?> add(String name) async {
    try {
      await _repo.insert(Department(name: name.trim()));
      await _reload();
      return null;
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) return 'ឈ្មោះនាយកដ្ឋាននេះមានរួចហើយ';
      return 'មានបញ្ហាក្នុងការរក្សាទុក';
    }
  }

  Future<String?> rename(Department d, String name) async {
    try {
      await _repo.update(d.copyWith(name: name.trim()));
      await _reload();
      return null;
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) return 'ឈ្មោះនាយកដ្ឋាននេះមានរួចហើយ';
      return 'មានបញ្ហាក្នុងការរក្សាទុក';
    }
  }

  Future<String?> remove(Department d) async {
    final count = await _repo.computerCount(d.id!);
    if (count > 0) {
      return 'មិនអាចលុបបានទេ ព្រោះនៅមាន computer $count គ្រឿងក្នុងនាយកដ្ឋាននេះ';
    }
    try {
      await _repo.delete(d.id!);
      await _reload();
      return null;
    } on DatabaseException {
      return 'មានបញ្ហាក្នុងការលុប';
    }
  }
}

final departmentProvider =
    AsyncNotifierProvider<DepartmentNotifier, List<DepartmentSummary>>(
        DepartmentNotifier.new);
