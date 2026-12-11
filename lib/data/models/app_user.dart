enum UserRole {
  admin('Admin (អ្នកគ្រប់គ្រង)'),
  user('User (អ្នកប្រើប្រាស់)');

  final String label;
  const UserRole(this.label);

  static UserRole fromName(String? name) => UserRole.values
      .firstWhere((e) => e.name == name, orElse: () => UserRole.user);
}

class AppUser {
  final int id;
  final String username;
  final UserRole role;
  final bool isActive;

  const AppUser({
    required this.id,
    required this.username,
    this.role = UserRole.user,
    this.isActive = true,
  });

  factory AppUser.fromMap(Map<String, dynamic> map) => AppUser(
        id: map['id'] as int,
        username: map['username'] as String,
        role: UserRole.fromName(map['role'] as String?),
        isActive: (map['is_active'] ?? 1) == 1,
      );
}
