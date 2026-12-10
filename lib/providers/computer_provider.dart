import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../core/photo_storage.dart';
import '../data/models/computer.dart';
import '../data/repositories/computer_repository.dart';
import 'department_provider.dart';
import 'repository_providers.dart';

/// Methods return null when successful, or an error message for the user.
class ComputerNotifier extends AsyncNotifier<List<Computer>> {
  ComputerRepository get _repo => ref.read(computerRepositoryProvider);

  @override
  Future<List<Computer>> build() => _repo.getAll();

  Future<void> _reload() async {
    state = await AsyncValue.guard(_repo.getAll);
    // ធ្វើឱ្យចំនួន computer ក្នុងទំព័រនាយកដ្ឋានត្រូវបានធ្វើបច្ចុប្បន្នភាព
    ref.invalidate(departmentProvider);
  }

  Future<String?> add(Computer c) async {
    try {
      if (await _repo.assetCodeExists(c.assetCode)) {
        return 'លេខកូដទ្រព្យសម្បត្តិនេះមានរួចហើយ';
      }
      await _repo.insert(c);
      await _reload();
      return null;
    } on DatabaseException {
      return 'មានបញ្ហាក្នុងការរក្សាទុក';
    }
  }

  Future<String?> edit(Computer c) async {
    try {
      if (await _repo.assetCodeExists(c.assetCode, excludeId: c.id)) {
        return 'លេខកូដទ្រព្យសម្បត្តិនេះមានរួចហើយ';
      }
      await _repo.update(c);
      await _reload();
      return null;
    } on DatabaseException {
      return 'មានបញ្ហាក្នុងការរក្សាទុក';
    }
  }

  Future<String?> remove(Computer c) async {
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
