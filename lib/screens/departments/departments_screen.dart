import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/department.dart';
import '../../providers/department_provider.dart';
import '../../providers/permissions_provider.dart';

class DepartmentsScreen extends ConsumerWidget {
  const DepartmentsScreen({super.key});

  void _toast(BuildContext context, String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => const _NameDialog(title: 'បន្ថែមផ្នែក'),
    );
    if (name == null) return;
    final error = await ref.read(departmentProvider.notifier).add(name);
    if (context.mounted && error != null) _toast(context, error);
  }

  Future<void> _edit(
      BuildContext context, WidgetRef ref, Department d) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) =>
          _NameDialog(title: 'កែឈ្មោះផ្នែក', initialName: d.name),
    );
    if (name == null || name.trim() == d.name) return;
    final error =
        await ref.read(departmentProvider.notifier).rename(d, name);
    if (context.mounted && error != null) _toast(context, error);
  }

  Future<void> _delete(
      BuildContext context, WidgetRef ref, Department d) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('លុបផ្នែក'),
        content: Text('តើអ្នកចង់លុប "${d.name}" មែនទេ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('បោះបង់')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('លុប')),
        ],
      ),
    );
    if (ok != true) return;
    final error = await ref.read(departmentProvider.notifier).remove(d);
    if (context.mounted && error != null) _toast(context, error);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final departments = ref.watch(departmentProvider);
    final canDelete = ref.watch(permissionsProvider).canDeleteDepartment;

    return Scaffold(
      appBar: AppBar(title: const Text('ផ្នែក')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('បន្ថែម'),
      ),
      body: departments.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('មានបញ្ហា: $e')),
        data: (items) {
          if (items.isEmpty) {
            return const Center(
              child: Text('មិនទាន់មានផ្នែកទេ\nចុច "បន្ថែម" ដើម្បីចាប់ផ្តើម',
                  textAlign: TextAlign.center),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final item = items[i];
              final d = item.department;
              return Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.apartment)),
                  title: Text(d.name),
                  subtitle: Text(
                    '${item.computerCount} computer'
                    '${d.createdByName != null ? ' • បង្កើតដោយ ${d.createdByName}' : ''}',
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (v) {
                      if (v == 'edit') _edit(context, ref, d);
                      if (v == 'delete') _delete(context, ref, d);
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(value: 'edit', child: Text('កែ')),
                      if (canDelete)
                        const PopupMenuItem(value: 'delete', child: Text('លុប')),
                    ],
                  ),
                  onTap: () => _edit(context, ref, d),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _NameDialog extends StatefulWidget {
  final String title;
  final String? initialName;

  const _NameDialog({required this.title, this.initialName});

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, _controller.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _controller,
          autofocus: true,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(labelText: 'ឈ្មោះផ្នែក'),
          validator: (v) => (v == null || v.trim().isEmpty)
              ? 'សូមបញ្ចូលឈ្មោះផ្នែក'
              : null,
          onFieldSubmitted: (_) => _submit(),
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
