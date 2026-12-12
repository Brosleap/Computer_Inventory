import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/computer.dart';
import '../../data/models/repair.dart';
import '../../providers/permissions_provider.dart';
import '../../providers/repair_provider.dart';
import 'repair_form_screen.dart';

String _fmtDate(DateTime d) => '${d.day}/${d.month}/${d.year}';

/// ផ្នែក "ប្រវត្តិជួសជុល" ក្នុងទំព័រលម្អិតរបស់ computer
class RepairHistorySection extends ConsumerWidget {
  final Computer computer;

  const RepairHistorySection({super.key, required this.computer});

  void _openForm(BuildContext context, {Repair? repair}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RepairFormScreen(computer: computer, repair: repair),
      ),
    );
  }

  Future<void> _delete(
      BuildContext context, WidgetRef ref, Repair r) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('លុបប្រវត្តិជួសជុល'),
        content: Text('តើអ្នកចង់លុបកំណត់ត្រាថ្ងៃ ${_fmtDate(r.repairDate)} មែនទេ?'),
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
    final error = await ref.read(repairActionsProvider).remove(r);
    if (context.mounted && error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repairs = ref.watch(repairsProvider(computer.id!));
    final perms = ref.watch(permissionsProvider);
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
                child: Text('ប្រវត្តិជួសជុល', style: textTheme.titleMedium)),
            if (perms.canAddRepair)
              FilledButton.tonalIcon(
                onPressed: () => _openForm(context),
                icon: const Icon(Icons.build),
                label: const Text('កត់ត្រា'),
              ),
          ],
        ),
        const SizedBox(height: 8),
        repairs.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Text('មានបញ្ហា: $e'),
          data: (items) {
            if (items.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text('មិនទាន់មានប្រវត្តិជួសជុលទេ',
                    style: TextStyle(color: scheme.onSurfaceVariant)),
              );
            }
            final total =
                items.fold<double>(0, (sum, r) => sum + (r.cost ?? 0));
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${items.length} ដង'
                  '${total > 0 ? ' • សរុប \$${total.toStringAsFixed(2)}' : ''}',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                for (final r in items)
                  Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      isThreeLine: true,
                      title: Text(r.problem),
                      subtitle: Text([
                        [
                          _fmtDate(r.repairDate),
                          if (r.technician.isNotEmpty) r.technician,
                          if (r.cost != null)
                            '\$${r.cost!.toStringAsFixed(2)}',
                        ].join(' • '),
                        if (r.solution.isNotEmpty) 'ជួសជុល៖ ${r.solution}',
                        if (r.createdByName != null)
                          'កត់ត្រាដោយ ${r.createdByName}',
                      ].join('\n')),
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'edit') _openForm(context, repair: r);
                          if (v == 'delete') _delete(context, ref, r);
                        },
                        itemBuilder: (_) => [
                          if (perms.canEditRepair)
                            const PopupMenuItem(
                                value: 'edit', child: Text('កែ')),
                          if (perms.canDeleteRepair)
                            const PopupMenuItem(
                                value: 'delete', child: Text('លុប')),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
