import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/users_provider.dart';

/// គ្រប់គ្រងអ្នកប្រើប្រាស់ (សម្រាប់ Admin)
class UsersScreen extends ConsumerWidget {
  const UsersScreen({super.key});

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  /// ដំណើរការសកម្មភាព ហើយបង្ហាញសារកំហុស ឬសារជោគជ័យ
  Future<void> _run(
      BuildContext context, Future<String?> action, String successMsg) async {
    final error = await action;
    if (!context.mounted) return;
    _toast(context, error ?? successMsg);
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<_NewUser>(
      context: context,
      builder: (_) => const _UserFormDialog(),
    );
    if (result == null || !context.mounted) return;
    await _run(
      context,
      ref
          .read(usersProvider.notifier)
          .add(result.username, result.password, result.role),
      'បានបង្កើតគណនី "${result.username}"',
    );
  }

  Future<void> _resetPassword(
      BuildContext context, WidgetRef ref, AppUser u) async {
    final password = await showDialog<String>(
      context: context,
      builder: (_) => _PasswordDialog(username: u.username),
    );
    if (password == null || !context.mounted) return;
    await _run(
      context,
      ref.read(usersProvider.notifier).resetPassword(u, password),
      'បានប្តូរពាក្យសម្ងាត់របស់ "${u.username}"',
    );
  }

  Future<void> _toggleActive(
      BuildContext context, WidgetRef ref, AppUser u) async {
    final disabling = u.isActive;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(disabling ? 'បិទគណនី' : 'បើកគណនី'),
        content: Text(disabling
            ? '"${u.username}" នឹងមិនអាចចូលប្រើបានទៀតទេ។ ទិន្នន័យដែលគាត់បានបង្កើតនៅតែមាន។'
            : 'អនុញ្ញាតឱ្យ "${u.username}" ចូលប្រើម្តងទៀត?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('បោះបង់')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(disabling ? 'បិទ' : 'បើក')),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    await _run(
      context,
      ref.read(usersProvider.notifier).setActive(u, !u.isActive),
      disabling ? 'បានបិទគណនី' : 'បានបើកគណនី',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(usersProvider);
    final meId = ref.watch(authProvider).value?.user?.id;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('អ្នកប្រើប្រាស់')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context, ref),
        icon: const Icon(Icons.person_add),
        label: const Text('បន្ថែម'),
      ),
      body: users.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('មានបញ្ហា: $e')),
        data: (items) => ListView.separated(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
          itemBuilder: (context, i) {
            final u = items[i];
            final isMe = u.id == meId;
            return Card(
              margin: EdgeInsets.zero,
              child: ListTile(
                enabled: u.isActive,
                leading: CircleAvatar(
                  backgroundColor: u.role == UserRole.admin
                      ? scheme.primaryContainer
                      : scheme.surfaceContainerHighest,
                  child: Icon(u.role == UserRole.admin
                      ? Icons.admin_panel_settings
                      : Icons.person),
                ),
                title: Text(isMe ? '${u.username} (អ្នក)' : u.username),
                subtitle: Text(
                    u.isActive ? u.role.label : '${u.role.label} • បានបិទ'),
                trailing: PopupMenuButton<String>(
                  onSelected: (v) {
                    switch (v) {
                      case 'password':
                        _resetPassword(context, ref, u);
                      case 'role':
                        _run(
                          context,
                          ref.read(usersProvider.notifier).changeRole(
                              u,
                              u.role == UserRole.admin
                                  ? UserRole.user
                                  : UserRole.admin),
                          'បានប្តូរតួនាទី',
                        );
                      case 'active':
                        _toggleActive(context, ref, u);
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                        value: 'password',
                        child: Text('កំណត់ពាក្យសម្ងាត់ថ្មី')),
                    if (!isMe)
                      PopupMenuItem(
                          value: 'role',
                          child: Text(u.role == UserRole.admin
                              ? 'ប្តូរទៅ User'
                              : 'ប្តូរទៅ Admin')),
                    if (!isMe)
                      PopupMenuItem(
                          value: 'active',
                          child:
                              Text(u.isActive ? 'បិទគណនី' : 'បើកគណនី')),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NewUser {
  final String username;
  final String password;
  final UserRole role;

  const _NewUser(this.username, this.password, this.role);
}

class _UserFormDialog extends StatefulWidget {
  const _UserFormDialog();

  @override
  State<_UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends State<_UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  UserRole _role = UserRole.user;
  bool _obscure = true;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(
          context, _NewUser(_username.text.trim(), _password.text, _role));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('បន្ថែមអ្នកប្រើប្រាស់'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _username,
                autofocus: true,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(labelText: 'ឈ្មោះអ្នកប្រើ'),
                validator: (v) => (v?.trim().length ?? 0) < 3
                    ? 'យ៉ាងតិច ៣ តួអក្សរ'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _password,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'ពាក្យសម្ងាត់',
                  suffixIcon: IconButton(
                    icon: Icon(_obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (v) =>
                    (v?.length ?? 0) < 6 ? 'យ៉ាងតិច ៦ តួអក្សរ' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<UserRole>(
                // ignore: deprecated_member_use
                value: _role,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'តួនាទី'),
                items: [
                  for (final r in UserRole.values)
                    DropdownMenuItem(value: r, child: Text(r.label)),
                ],
                onChanged: (v) => setState(() => _role = v ?? _role),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('បោះបង់')),
        FilledButton(onPressed: _submit, child: const Text('បង្កើត')),
      ],
    );
  }
}

class _PasswordDialog extends StatefulWidget {
  final String username;

  const _PasswordDialog({required this.username});

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, _password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('ពាក្យសម្ងាត់ថ្មីសម្រាប់ ${widget.username}'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _password,
          autofocus: true,
          obscureText: _obscure,
          onFieldSubmitted: (_) => _submit(),
          decoration: InputDecoration(
            labelText: 'ពាក្យសម្ងាត់ថ្មី',
            suffixIcon: IconButton(
              icon: Icon(_obscure
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined),
              onPressed: () => setState(() => _obscure = !_obscure),
            ),
          ),
          validator: (v) =>
              (v?.length ?? 0) < 6 ? 'យ៉ាងតិច ៦ តួអក្សរ' : null,
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('បោះបង់')),
        FilledButton(onPressed: _submit, child: const Text('រក្សាទុក')),
      ],
    );
  }
}
