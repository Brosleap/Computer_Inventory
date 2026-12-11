import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/permissions.dart';
import 'auth_provider.dart';

final permissionsProvider = Provider<Permissions>(
    (ref) => Permissions(ref.watch(authProvider).value?.user));
