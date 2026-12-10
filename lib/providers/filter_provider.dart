import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/computer.dart';
import 'computer_provider.dart';

class ComputerFilter {
  final String query;
  final int? departmentId;
  final ComputerStatus? status;
  final ComputerType? type;

  const ComputerFilter({
    this.query = '',
    this.departmentId,
    this.status,
    this.type,
  });

  bool get isActive =>
      query.trim().isNotEmpty ||
      departmentId != null ||
      status != null ||
      type != null;

  bool matches(Computer c) {
    if (departmentId != null && c.departmentId != departmentId) return false;
    if (status != null && c.status != status) return false;
    if (type != null && c.type != type) return false;

    final q = query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return [
      c.assetCode,
      c.brand,
      c.model,
      c.userName,
      c.serialNumber,
      c.ipAddress,
      c.cpu,
      c.os,
    ].any((s) => s.toLowerCase().contains(q));
  }
}

class ComputerFilterNotifier extends Notifier<ComputerFilter> {
  @override
  ComputerFilter build() => const ComputerFilter();

  void setQuery(String q) => state = ComputerFilter(
        query: q,
        departmentId: state.departmentId,
        status: state.status,
        type: state.type,
      );

  void setDepartment(int? id) => state = ComputerFilter(
        query: state.query,
        departmentId: id,
        status: state.status,
        type: state.type,
      );

  void setStatus(ComputerStatus? s) => state = ComputerFilter(
        query: state.query,
        departmentId: state.departmentId,
        status: s,
        type: state.type,
      );

  void setType(ComputerType? t) => state = ComputerFilter(
        query: state.query,
        departmentId: state.departmentId,
        status: state.status,
        type: t,
      );

  void clear() => state = const ComputerFilter();

  /// ប្រើពី Dashboard៖ កំណត់ filter ថ្មីមួយដែលលុប filter ចាស់ទាំងអស់
  void showOnly({int? departmentId, ComputerStatus? status, ComputerType? type}) =>
      state = ComputerFilter(
        departmentId: departmentId,
        status: status,
        type: type,
      );
}

final computerFilterProvider =
    NotifierProvider<ComputerFilterNotifier, ComputerFilter>(
        ComputerFilterNotifier.new);

final filteredComputersProvider = Provider<AsyncValue<List<Computer>>>((ref) {
  final filter = ref.watch(computerFilterProvider);
  return ref
      .watch(computerProvider)
      .whenData((list) => list.where(filter.matches).toList());
});
