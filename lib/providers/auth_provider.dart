import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import '../data/models/app_user.dart';
import '../data/repositories/auth_repository.dart';
import 'filter_provider.dart';
import 'nav_provider.dart';
import 'repository_providers.dart';

class AuthState {
  /// true ពេលមិនទាន់មានគណនីណាមួយ (ត្រូវបង្កើត admin ដំបូង)
  final bool needsSetup;
  final AppUser? user;

  const AuthState({this.needsSetup = false, this.user});

  bool get isLoggedIn => user != null;
}

/// Methods return null when successful, or an error message for the user.
class AuthNotifier extends AsyncNotifier<AuthState> {
  static const _sessionKey = 'session_user_id';

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  @override
  Future<AuthState> build() async {
    if (await _repo.userCount() == 0) {
      return const AuthState(needsSetup: true);
    }
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_sessionKey);
    final user = id == null ? null : await _repo.getById(id);
    // គណនីដែលត្រូវបានបិទ មិនអាចបន្តប្រើ session ចាស់បានទេ
    return AuthState(user: (user != null && user.isActive) ? user : null);
  }

  Future<void> _saveSession(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_sessionKey, userId);
  }

  /// បង្កើតគណនី admin ដំបូង (អនុញ្ញាតតែពេលមិនទាន់មានគណនី)
  Future<String?> setup(String username, String password) async {
    try {
      if (await _repo.userCount() > 0) {
        return 'មានគណនីរួចហើយ សូមចូលប្រើ';
      }
      final user = await _repo.create(username.trim(), password,
          role: UserRole.admin);
      await _saveSession(user.id);
      state = AsyncData(AuthState(user: user));
      return null;
    } on DatabaseException {
      return 'មានបញ្ហាក្នុងការបង្កើតគណនី';
    }
  }

  Future<String?> login(String username, String password) async {
    try {
      final user = await _repo.verify(username.trim(), password);
      if (user == null) return 'ឈ្មោះអ្នកប្រើ ឬពាក្យសម្ងាត់មិនត្រឹមត្រូវ';
      if (!user.isActive) {
        return 'គណនីនេះត្រូវបានបិទ សូមទាក់ទង Admin';
      }
      await _saveSession(user.id);
      state = AsyncData(AuthState(user: user));
      return null;
    } on DatabaseException {
      return 'មានបញ្ហាក្នុងការចូលប្រើ';
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    // ត្រលប់ទៅទំព័រដើម និងសម្អាត filter សម្រាប់ការចូលប្រើលើកក្រោយ
    ref.read(navIndexProvider.notifier).set(0);
    ref.read(computerFilterProvider.notifier).clear();
    state = const AsyncData(AuthState());
  }
}

final authProvider =
    AsyncNotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);
