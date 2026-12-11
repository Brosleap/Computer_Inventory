import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sqflite/sqflite.dart';

import '../data/models/app_user.dart';
import '../data/repositories/auth_repository.dart';
import 'auth_provider.dart';
import 'permissions_provider.dart';
import 'repository_providers.dart';

/// គ្រប់គ្រងអ្នកប្រើ (សម្រាប់ Admin ប៉ុណ្ណោះ)
/// Methods return null when successful, or an error message for the user.
class UsersNotifier extends AsyncNotifier<List<AppUser>> {
  static const _denied = 'អ្នកមិនមានសិទ្ធិធ្វើសកម្មភាពនេះទេ';

  AuthRepository get _repo => ref.read(authRepositoryProvider);
  bool get _allowed => ref.read(permissionsProvider).canManageUsers;
  int? get _meId => ref.read(authProvider).value?.user?.id;

  @override
  Future<List<AppUser>> build() => _repo.getAll();

  Future<void> _reload() async {
    state = await AsyncValue.guard(_repo.getAll);
  }

  Future<String?> add(String username, String password, UserRole role) async {
    if (!_allowed) return _denied;
    try {
      await _repo.create(username.trim(), password, role: role);
      await _reload();
      return null;
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) return 'ឈ្មោះអ្នកប្រើនេះមានរួចហើយ';
      return 'មានបញ្ហាក្នុងការបង្កើតគណនី';
    }
  }

  Future<String?> resetPassword(AppUser u, String newPassword) async {
    if (!_allowed) return _denied;
    try {
      await _repo.updatePassword(u.id, newPassword);
      return null;
    } on DatabaseException {
      return 'មានបញ្ហាក្នុងការប្តូរពាក្យសម្ងាត់';
    }
  }

  Future<String?> changeRole(AppUser u, UserRole role) async {
    if (!_allowed) return _denied;
    if (u.id == _meId) return 'មិនអាចប្តូរតួនាទីរបស់ខ្លួនឯងបានទេ';
    if (u.role == UserRole.admin &&
        role != UserRole.admin &&
        u.isActive &&
        await _repo.activeAdminCount() <= 1) {
      return 'ត្រូវតែមាន Admin យ៉ាងតិចម្នាក់';
    }
    try {
      await _repo.setRole(u.id, role);
      await _reload();
      return null;
    } on DatabaseException {
      return 'មានបញ្ហាក្នុងការប្តូរតួនាទី';
    }
  }

  Future<String?> setActive(AppUser u, bool active) async {
    if (!_allowed) return _denied;
    if (!active) {
      if (u.id == _meId) return 'មិនអាចបិទគណនីរបស់ខ្លួនឯងបានទេ';
      if (u.role == UserRole.admin &&
          u.isActive &&
          await _repo.activeAdminCount() <= 1) {
        return 'ត្រូវតែមាន Admin យ៉ាងតិចម្នាក់';
      }
    }
    try {
      await _repo.setActive(u.id, active);
      await _reload();
      return null;
    } on DatabaseException {
      return 'មានបញ្ហាក្នុងការប្តូរស្ថានភាពគណនី';
    }
  }
}

final usersProvider =
    AsyncNotifierProvider<UsersNotifier, List<AppUser>>(UsersNotifier.new);
