import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart';

/// Login form។ ពេល [isSetup] = true វាជាទម្រង់បង្កើតគណនី admin ដំបូង។
class LoginScreen extends ConsumerStatefulWidget {
  final bool isSetup;

  const LoginScreen({super.key, this.isSetup = false});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _obscure = true;
  bool _loading = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    final notifier = ref.read(authProvider.notifier);
    final error = widget.isSetup
        ? await notifier.setup(_username.text, _password.text)
        : await notifier.login(_username.text, _password.text);

    // បើជោគជ័យ AuthGate នឹងប្តូរទំព័រដោយខ្លួនឯង
    if (error != null && mounted) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isSetup = widget.isSetup;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.computer, size: 72, color: scheme.primary),
                    const SizedBox(height: 16),
                    Text('Computer Inventory',
                        textAlign: TextAlign.center,
                        style: textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Text(
                      isSetup
                          ? 'បង្កើតគណនី Admin ដំបូង'
                          : 'សូមចូលប្រើដើម្បីបន្ត',
                      textAlign: TextAlign.center,
                      style: textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 32),
                    TextFormField(
                      controller: _username,
                      enabled: !_loading,
                      autofocus: true,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.username],
                      decoration: const InputDecoration(
                        labelText: 'ឈ្មោះអ្នកប្រើ',
                        prefixIcon: Icon(Icons.person_outline),
                      ),
                      validator: (v) {
                        final t = v?.trim() ?? '';
                        if (t.isEmpty) return 'សូមបញ្ចូលឈ្មោះអ្នកប្រើ';
                        if (isSetup && t.length < 3) {
                          return 'យ៉ាងតិច ៣ តួអក្សរ';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _password,
                      enabled: !_loading,
                      obscureText: _obscure,
                      textInputAction:
                          isSetup ? TextInputAction.next : TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      onFieldSubmitted: (_) {
                        if (!isSetup) _submit();
                      },
                      decoration: InputDecoration(
                        labelText: 'ពាក្យសម្ងាត់',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(_obscure
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined),
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                        ),
                      ),
                      validator: (v) {
                        final t = v ?? '';
                        if (t.isEmpty) return 'សូមបញ្ចូលពាក្យសម្ងាត់';
                        if (isSetup && t.length < 6) {
                          return 'យ៉ាងតិច ៦ តួអក្សរ';
                        }
                        return null;
                      },
                    ),
                    if (isSetup) ...[
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _confirm,
                        enabled: !_loading,
                        obscureText: _obscure,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: const InputDecoration(
                          labelText: 'បញ្ជាក់ពាក្យសម្ងាត់',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                        validator: (v) => v != _password.text
                            ? 'ពាក្យសម្ងាត់មិនដូចគ្នា'
                            : null,
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _loading ? null : _submit,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: _loading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2))
                            : Text(isSetup ? 'បង្កើតគណនី' : 'ចូលប្រើ'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
