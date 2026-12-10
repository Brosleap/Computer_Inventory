import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/computer.dart';
import '../../providers/computer_provider.dart';
import '../../providers/department_provider.dart';
import '../../providers/filter_provider.dart';
import '../../providers/nav_provider.dart';
import '../computers/computer_photo.dart' show iconForType;
import '../computers/computers_screen.dart' show statusColor;

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  /// កំណត់ filter ហើយប្តូរទៅ tab កុំព្យូទ័រ
  void _show(
    WidgetRef ref, {
    int? departmentId,
    ComputerStatus? status,
    ComputerType? type,
  }) {
    ref.read(computerFilterProvider.notifier).showOnly(
          departmentId: departmentId,
          status: status,
          type: type,
        );
    ref.read(navIndexProvider.notifier).set(1);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final computers = ref.watch(computerProvider);
    final departments = ref.watch(departmentProvider).value ?? [];
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('ទំព័រដើម')),
      body: computers.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('មានបញ្ហា: $e')),
        data: (list) {
          int byStatus(ComputerStatus s) =>
              list.where((c) => c.status == s).length;
          int byType(ComputerType t) => list.where((c) => c.type == t).length;
          final maxDept = departments.fold<int>(
              0, (m, s) => s.computerCount > m ? s.computerCount : m);

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
                children: [
                  _StatCard(
                    icon: Icons.computer,
                    color: Theme.of(context).colorScheme.primary,
                    label: 'សរុប',
                    value: list.length,
                    onTap: () => _show(ref),
                  ),
                  for (final s in ComputerStatus.values)
                    _StatCard(
                      icon: Icons.circle,
                      color: statusColor(s),
                      label: s.label,
                      value: byStatus(s),
                      onTap: () => _show(ref, status: s),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text('តាមប្រភេទ', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final t in ComputerType.values)
                    ActionChip(
                      avatar: Icon(iconForType(t), size: 18),
                      label: Text('${t.label}: ${byType(t)}'),
                      onPressed: () => _show(ref, type: t),
                    ),
                ],
              ),
              const SizedBox(height: 24),
              Text('តាមនាយកដ្ឋាន', style: textTheme.titleMedium),
              const SizedBox(height: 8),
              if (departments.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('មិនទាន់មាននាយកដ្ឋានទេ'),
                )
              else
                Card(
                  margin: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final s in departments)
                        ListTile(
                          title: Text(s.department.name),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: LinearProgressIndicator(
                              value: maxDept == 0
                                  ? 0
                                  : s.computerCount / maxDept,
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          trailing: Text('${s.computerCount}',
                              style: textTheme.titleMedium),
                          onTap: () =>
                              _show(ref, departmentId: s.department.id),
                        ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final int value;
  final VoidCallback onTap;

  const _StatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color),
              Text('$value', style: textTheme.headlineMedium),
              Text(label, style: textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
