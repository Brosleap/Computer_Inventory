import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/auth_repository.dart';
import '../data/repositories/computer_repository.dart';
import '../data/repositories/department_repository.dart';
import '../data/repositories/repair_repository.dart';

final departmentRepositoryProvider =
    Provider<DepartmentRepository>((ref) => DepartmentRepository());

final computerRepositoryProvider =
    Provider<ComputerRepository>((ref) => ComputerRepository());

final authRepositoryProvider =
    Provider<AuthRepository>((ref) => AuthRepository());

final repairRepositoryProvider =
    Provider<RepairRepository>((ref) => RepairRepository());
