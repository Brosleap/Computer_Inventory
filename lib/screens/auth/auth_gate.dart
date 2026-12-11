import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';
import '../main_shell.dart';
import 'login_screen.dart';

/// ជ្រើសរើសបង្ហាញ៖ បង្កើតគណនីដំបូង / Login / កម្មវិធីសំខាន់
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    return auth.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('មានបញ្ហា: $e'))),
      data: (state) {
        if (state.needsSetup) return const LoginScreen(isSetup: true);
        if (!state.isLoggedIn) return const LoginScreen();
        return const MainShell();
      },
    );
  }
}
