import '../data/models/app_user.dart';

/// សិទ្ធិទាំងអស់នៅកន្លែងតែមួយ។ ចង់ប្តូរសិទ្ធិ គ្រាន់តែកែឯកសារនេះ។
///
/// Admin  : ធ្វើបានគ្រប់យ៉ាង (រួមទាំងលុប និងគ្រប់គ្រងអ្នកប្រើ)
/// User   : មើល, បន្ថែម និងកែ នាយកដ្ឋាន/computer ប៉ុន្តែលុបមិនបាន
class Permissions {
  final AppUser? user;

  const Permissions(this.user);

  bool get isLoggedIn => user != null;
  bool get isAdmin => user?.role == UserRole.admin;

  bool get canManageUsers => isAdmin;

  bool get canAddDepartment => isLoggedIn;
  bool get canEditDepartment => isLoggedIn;
  bool get canDeleteDepartment => isAdmin;

  bool get canAddComputer => isLoggedIn;
  bool get canEditComputer => isLoggedIn;
  bool get canDeleteComputer => isAdmin;

  bool get canAddRepair => isLoggedIn;
  bool get canEditRepair => isLoggedIn;
  bool get canDeleteRepair => isAdmin;
}
