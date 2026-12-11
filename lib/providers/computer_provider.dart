import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../core/photo_storage.dart';
import '../data/models/computer.dart';
import '../data/repositories/computer_repository.dart';
import 'auth_provider.dart';
import 'department_provider.dart';
import 'permissions_provider.dart';
import 'repository_providers.dart';

/// Methods return null when successful, or an error message for the user.
class ComputerNotifier extends AsyncNotifier<List<Computer>> {
  ComputerRepository get _repo => ref.read(computerRepositoryProvider);
  int? get _meId => ref.read(authProvider).value?.user?.id;

  @override
  Future<List<Computer>> build() => _repo.getAll();

  Future<void> _reload() async {
    state = await AsyncValue.guard(_repo.getAll);
    // ធ្វើឱ្យចំនួន computer ក្នុងទំព័រនាយកដ្ឋានត្រូវបានធ្វើបច្ចុប្បន្នភាព
    ref.invalidate(departmentProvider);
  }

  Future<String?> add(Computer c) async {
    if (!ref.read(permissionsProvider).canAddComputer) {
      return 'អ្នកមិនមានសិទ្ធិបន្ថែម computer ទេ';
    }
    try {
      if (await _repo.assetCodeExists(c.assetCode)) {
        return 'លេខកូដទ្រព្យសម្បត្តិនេះមានរួចហើយ';
      }
      // កត់ត្រាអ្នកដែលបង្កើត
      await _repo.insert(c.copyWith(createdBy: _meId, updatedBy: _meId));
      await _reload();
      return null;
    } on DatabaseException {
      return 'មានបញ្ហាក្នុងការរក្សាទុក';
    }
  }

  Future<String?> edit(Computer c) async {
    if (!ref.read(permissionsProvider).canEditComputer) {
      return 'អ្នកមិនមានសិទ្ធិកែ computer ទេ';
    }
    try {
      if (await _repo.assetCodeExists(c.assetCode, excludeId: c.id)) {
        return 'លេខកូដទ្រព្យសម្បត្តិនេះមានរួចហើយ';
      }
      // កត់ត្រាអ្នកដែលកែចុងក្រោយ (អ្នកបង្កើតដើមមិនប្តូរ)
      await _repo.update(c.copyWith(updatedBy: _meId));
      await _reload();
      return null;
    } on DatabaseException {
      return 'មានបញ្ហាក្នុងការរក្សាទុក';
    }
  }

  Future<String?> remove(Computer c) async {
    if (!ref.read(permissionsProvider).canDeleteComputer) {
      return 'មានតែ Admin ទេដែលអាចលុប computer បាន';
    }
    try {
      await _repo.delete(c.id!);
      await PhotoStorage.delete(c.photoPath);
      await _reload();
      return null;
    } on DatabaseException {
      return 'មានបញ្ហាក្នុងការលុប';
    }
  }
}

final computerProvider =
    AsyncNotifierProvider<ComputerNotifier, List<Computer>>(
        ComputerNotifier.new);
