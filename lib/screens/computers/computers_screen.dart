import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/computer.dart';
import '../../providers/computer_provider.dart';
import '../../providers/department_provider.dart';
import '../../providers/filter_provider.dart';
import '../../providers/permissions_provider.dart';
import 'computer_detail_screen.dart';
import 'computer_form_screen.dart';
import 'computer_photo.dart';

Color statusColor(ComputerStatus s) => switch (s) {
      ComputerStatus.working => Colors.green,
      ComputerStatus.broken => Colors.red,
      ComputerStatus.repairing => Colors.orange,
    };

class ComputersScreen extends ConsumerStatefulWidget {
  const ComputersScreen({super.key});

  @override
  ConsumerState<ComputersScreen> createState() => _ComputersScreenState();
}

class _ComputersScreenState extends ConsumerState<ComputersScreen> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  void _openForm({Computer? computer}) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ComputerFormScreen(computer: computer)),
    );
  }

  void _openDetail(Computer c) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ComputerDetailScreen(computerId: c.id!)),
    );
  }

  void _add() {
    final departments = ref.read(departmentProvider).value ?? [];
    if (departments.isEmpty) {
      _toast('សូមបន្ថែមផ្នែកជាមុនសិន');
      return;
    }
    _openForm();
  }

  Future<void> _delete(Computer c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('លុប computer'),
        content: Text('តើអ្នកចង់លុប "${c.assetCode}" មែនទេ?'),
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
    final error = await ref.read(computerProvider.notifier).remove(c);
    if (mounted && error != null) _toast(error);
  }

  /// Chip ដែលចុចហើយបើក menu ជ្រើសរើសតម្លៃ filter
  Widget _menuChip<T>({
    required String label,
    required T? selected,
    required List<(T, String)> options,
    required void Function(T?) onChanged,
  }) {
    final scheme = Theme.of(context).colorScheme;
    String? selectedLabel;
    for (final o in options) {
      if (o.$1 == selected) selectedLabel = o.$2;
    }

    return PopupMenuButton<int>(
      onSelected: (i) => onChanged(i < 0 ? null : options[i].$1),
      itemBuilder: (_) => [
        const PopupMenuItem(value: -1, child: Text('ទាំងអស់')),
        for (var i = 0; i < options.length; i++)
          PopupMenuItem(value: i, child: Text(options[i].$2)),
      ],
      child: Chip(
        backgroundColor: selectedLabel != null ? scheme.secondaryContainer : null,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(selectedLabel ?? label),
            const Icon(Icons.arrow_drop_down, size: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(computerFilterProvider);
    final filterNotifier = ref.read(computerFilterProvider.notifier);
    final filtered = ref.watch(filteredComputersProvider);
    final total = ref.watch(computerProvider).value?.length ?? 0;
    final canDelete = ref.watch(permissionsProvider).canDeleteComputer;
    final departments = ref.watch(departmentProvider).value ?? [];
    final deptNames = {
      for (final s in departments) s.department.id!: s.department.name,
    };

    // ធ្វើឱ្យប្រអប់ស្វែងរកដូចនឹង filter (ឧ. ពេលលុប filter ពី Dashboard)
    ref.listen<ComputerFilter>(computerFilterProvider, (_, next) {
      if (_search.text != next.query) _search.text = next.query;
    });

    return Scaffold(
      appBar: AppBar(title: const Text('កុំព្យូទ័រ')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: const Text('បន្ថែម'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: TextField(
              controller: _search,
              onChanged: filterNotifier.setQuery,
              decoration: InputDecoration(
                hintText: 'ស្វែងរក លេខកូដ, brand, model, អ្នកប្រើ...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: filter.query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => filterNotifier.setQuery(''),
                      ),
                isDense: true,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                _menuChip<int>(
                  label: 'ផ្នែក',
                  selected: filter.departmentId,
                  options: [
                    for (final s in departments)
                      (s.department.id!, s.department.name),
                  ],
                  onChanged: filterNotifier.setDepartment,
                ),
                const SizedBox(width: 8),
                _menuChip<ComputerStatus>(
                  label: 'ស្ថានភាព',
                  selected: filter.status,
                  options: [for (final s in ComputerStatus.values) (s, s.label)],
                  onChanged: filterNotifier.setStatus,
                ),
                const SizedBox(width: 8),
                _menuChip<ComputerType>(
                  label: 'ប្រភេទ',
                  selected: filter.type,
                  options: [for (final t in ComputerType.values) (t, t.label)],
                  onChanged: filterNotifier.setType,
                ),
                if (filter.isActive) ...[
                  const SizedBox(width: 8),
                  ActionChip(
                    avatar: const Icon(Icons.filter_alt_off, size: 18),
                    label: const Text('សម្អាត'),
                    onPressed: filterNotifier.clear,
                  ),
                ],
              ],
            ),
          ),
          Expanded(
            child: filtered.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('មានបញ្ហា: $e')),
              data: (items) {
                if (total == 0) {
                  return const Center(
                    child: Text(
                        'មិនទាន់មាន computer ទេ\nចុច "បន្ថែម" ដើម្បីចាប់ផ្តើម',
                        textAlign: TextAlign.center),
                  );
                }
                if (items.isEmpty) {
                  return const Center(
                      child: Text('រកមិនឃើញ computer ដែលត្រូវនឹងលក្ខខណ្ឌទេ'));
                }
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          filter.isActive
                              ? 'បង្ហាញ ${items.length} / $total'
                              : 'សរុប $total គ្រឿង',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final c = items[i];
                          final title = [c.brand, c.model]
                              .where((e) => e.isNotEmpty)
                              .join(' ');
                          final sub = [
                            deptNames[c.departmentId] ?? '-',
                            if (c.userName.isNotEmpty) c.userName,
                          ].join(' • ');
                          return Card(
                            margin: EdgeInsets.zero,
                            child: ListTile(
                              leading: ComputerPhoto(
                                  photoName: c.photoPath, type: c.type),
                              title: Text(c.assetCode,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              subtitle: Text(
                                  [if (title.isNotEmpty) title, sub].join('\n')),
                              isThreeLine: title.isNotEmpty,
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.circle,
                                      size: 12, color: statusColor(c.status)),
                                  PopupMenuButton<String>(
                                    onSelected: (v) {
                                      if (v == 'edit') _openForm(computer: c);
                                      if (v == 'delete') _delete(c);
                                    },
                                    itemBuilder: (_) => [
                                      const PopupMenuItem(
                                          value: 'edit', child: Text('កែ')),
                                      if (canDelete)
                                        const PopupMenuItem(
                                            value: 'delete',
                                            child: Text('លុប')),
                                    ],
                                  ),
                                ],
                              ),
                              onTap: () => _openDetail(c),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
