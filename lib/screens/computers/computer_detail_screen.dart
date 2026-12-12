import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/photo_storage.dart';
import '../../data/models/computer.dart';
import '../../providers/computer_provider.dart';
import '../../providers/department_provider.dart';
import '../../providers/permissions_provider.dart';
import 'computer_form_screen.dart';
import 'computer_photo.dart';
import 'computers_screen.dart' show statusColor;
import 'repair_history_section.dart';

class ComputerDetailScreen extends ConsumerWidget {
  final int computerId;

  const ComputerDetailScreen({super.key, required this.computerId});

  String _fmtDate(DateTime? d) =>
      d == null ? '-' : '${d.day}/${d.month}/${d.year}';

  String _fmtDateTime(DateTime d) =>
      '${_fmtDate(d)} ${d.hour.toString().padLeft(2, '0')}:'
      '${d.minute.toString().padLeft(2, '0')}';

  Future<void> _delete(
      BuildContext context, WidgetRef ref, Computer c) async {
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
    if (!context.mounted) return;
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    } else {
      Navigator.pop(context);
    }
  }

  void _viewPhoto(BuildContext context, String name) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        insetPadding: const EdgeInsets.all(8),
        child: InteractiveViewer(
          child: Image.file(PhotoStorage.fileFor(name)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(computerProvider).value ?? [];
    final c = list.where((e) => e.id == computerId).firstOrNull;
    if (c == null) return const Scaffold();

    final departments = ref.watch(departmentProvider).value ?? [];
    final deptName = departments
            .where((s) => s.department.id == c.departmentId)
            .firstOrNull
            ?.department
            .name ??
        '-';

    final scheme = Theme.of(context).colorScheme;
    final rows = <(String, String)>[
      ('នាយកដ្ឋាន', deptName),
      ('អ្នកប្រើប្រាស់', c.userName),
      ('ប្រភេទ', c.type.label),
      ('Brand', c.brand),
      ('Model', c.model),
      ('CPU', c.cpu),
      ('RAM', c.ram),
      ('Storage', c.storage),
      ('Operating System', c.os),
      ('Serial Number', c.serialNumber),
      ('IP Address', c.ipAddress),
      ('ថ្ងៃទិញ', _fmtDate(c.purchaseDate)),
      ('កំណត់ចំណាំ', c.note),
      ('បានបង្កើត', _fmtDateTime(c.createdAt)),
      ('កែចុងក្រោយ', _fmtDateTime(c.updatedAt)),
      ('បង្កើតដោយ', c.createdByName ?? ''),
      ('កែចុងក្រោយដោយ', c.updatedByName ?? ''),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(c.assetCode),
        actions: [
          IconButton(
            tooltip: 'កែ',
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => ComputerFormScreen(computer: c)),
            ),
          ),
          if (ref.watch(permissionsProvider).canDeleteComputer)
            IconButton(
            tooltip: 'លុប',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context, ref, c),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (c.photoPath != null)
            GestureDetector(
              onTap: () => _viewPhoto(context, c.photoPath!),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  height: 220,
                  width: double.infinity,
                  child: Image.file(
                    PhotoStorage.fileFor(c.photoPath!),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => ComputerPhoto(
                        photoName: null, type: c.type, size: 220),
                  ),
                ),
              ),
            )
          else
            Center(
                child: ComputerPhoto(photoName: null, type: c.type, size: 120)),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(Icons.circle, size: 14, color: statusColor(c.status)),
              const SizedBox(width: 8),
              Text(c.status.label,
                  style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            margin: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: scheme.outlineVariant),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 130,
                          child: Text(rows[i].$1,
                              style: TextStyle(color: scheme.onSurfaceVariant)),
                        ),
                        Expanded(
                          child: Text(
                              rows[i].$2.isEmpty ? '-' : rows[i].$2),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          RepairHistorySection(computer: c),
        ],
      ),
    );
  }
}
