import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../data/models/repair.dart';
import '../data/repositories/repair_repository.dart';
import 'auth_provider.dart';
import 'permissions_provider.dart';
import 'repository_providers.dart';

/// ប្រវត្តិជួសជុលរបស់ computer មួយគ្រឿង (តាម computerId)
final repairsProvider = FutureProvider.family<List<Repair>, int>(
  (ref, computerId) =>
      ref.read(repairRepositoryProvider).getByComputer(computerId),
);

/// Methods return null when successful, or an error message for the user.
class RepairActions {
  final Ref ref;

  RepairActions(this.ref);

  RepairRepository get _repo => ref.read(repairRepositoryProvider);
  int? get _meId => ref.read(authProvider).value?.user?.id;

  Future<String?> add(Repair r) async {
    if (!ref.read(permissionsProvider).canAddRepair) {
      return 'អ្នកមិនមានសិទ្ធិកត់ត្រាការជួសជុលទេ';
    }
    try {
      await _repo.insert(r, createdBy: _meId);
      ref.invalidate(repairsProvider(r.computerId));
      return null;
    } on DatabaseException {
      return 'មានបញ្ហាក្នុងការរក្សាទុក';
    }
  }

  Future<String?> edit(Repair r) async {
    if (!ref.read(permissionsProvider).canEditRepair) {
      return 'អ្នកមិនមានសិទ្ធិកែការជួសជុលទេ';
    }
    try {
      await _repo.update(r);
      ref.invalidate(repairsProvider(r.computerId));
      return null;
    } on DatabaseException {
      return 'មានបញ្ហាក្នុងការរក្សាទុក';
    }
  }

  Future<String?> remove(Repair r) async {
    if (!ref.read(permissionsProvider).canDeleteRepair) {
      return 'មានតែ Admin ទេដែលអាចលុបប្រវត្តិជួសជុលបាន';
    }
    try {
      await _repo.delete(r.id!);
      ref.invalidate(repairsProvider(r.computerId));
      return null;
    } on DatabaseException {
      return 'មានបញ្ហាក្នុងការលុប';
    }
  }
}

final repairActionsProvider =
    Provider<RepairActions>((ref) => RepairActions(ref));
