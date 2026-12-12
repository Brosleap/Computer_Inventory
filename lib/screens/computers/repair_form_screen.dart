import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/computer.dart';
import '../../data/models/repair.dart';
import '../../providers/computer_provider.dart';
import '../../providers/repair_provider.dart';

class RepairFormScreen extends ConsumerStatefulWidget {
  final Computer computer;
  final Repair? repair;

  const RepairFormScreen({super.key, required this.computer, this.repair});

  @override
  ConsumerState<RepairFormScreen> createState() => _RepairFormScreenState();
}

class _RepairFormScreenState extends ConsumerState<RepairFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final _problem = TextEditingController(text: widget.repair?.problem);
  late final _solution = TextEditingController(text: widget.repair?.solution);
  late final _technician =
      TextEditingController(text: widget.repair?.technician);
  late final _cost = TextEditingController(
      text: widget.repair?.cost == null
          ? ''
          : widget.repair!.cost!.toStringAsFixed(2));

  late DateTime _date = widget.repair?.repairDate ?? DateTime.now();
  late bool _markWorking = widget.repair == null &&
      widget.computer.status != ComputerStatus.working;
  bool _saving = false;

  bool get _isEdit => widget.repair != null;

  @override
  void dispose() {
    _problem.dispose();
    _solution.dispose();
    _technician.dispose();
    _cost.dispose();
    super.dispose();
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1990),
      lastDate: DateTime(now.year + 1),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final costText = _cost.text.trim();
    final old = widget.repair;
    final repair = Repair(
      id: old?.id,
      computerId: widget.computer.id!,
      repairDate: _date,
      problem: _problem.text.trim(),
      solution: _solution.text.trim(),
      cost: costText.isEmpty ? null : double.parse(costText),
      technician: _technician.text.trim(),
      createdAt: old?.createdAt,
    );

    final actions = ref.read(repairActionsProvider);
    final error =
        old == null ? await actions.add(repair) : await actions.edit(repair);

    if (error != null) {
      if (mounted) {
        setState(() => _saving = false);
        _toast(error);
      }
      return;
    }

    // ជួសជុលរួច៖ ប្តូរស្ថានភាព computer ត្រឡប់ទៅ "ប្រើបាន"
    if (_markWorking && widget.computer.status != ComputerStatus.working) {
      await ref.read(computerProvider.notifier).edit(
          widget.computer.copyWith(status: ComputerStatus.working));
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final d = _date;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'កែប្រវត្តិជួសជុល' : 'កត់ត្រាការជួសជុល'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              widget.computer.assetCode,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'ថ្ងៃជួសជុល',
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                child: Text('${d.day}/${d.month}/${d.year}'),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _problem,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'បញ្ហា/ការខូច *'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'សូមបញ្ចូលបញ្ហា/ការខូច'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _solution,
              maxLines: 3,
              decoration:
                  const InputDecoration(labelText: 'ការជួសជុលដែលបានធ្វើ'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _technician,
              decoration:
                  const InputDecoration(labelText: 'អ្នកជួសជុល / ហាង'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _cost,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                  labelText: 'តម្លៃ (\$)', prefixText: '\$ '),
              validator: (v) {
                final t = v?.trim() ?? '';
                if (t.isEmpty) return null;
                final n = double.tryParse(t);
                if (n == null || n < 0) return 'តម្លៃមិនត្រឹមត្រូវ';
                return null;
              },
            ),
            if (!_isEdit &&
                widget.computer.status != ComputerStatus.working) ...[
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('ប្តូរស្ថានភាពទៅ "ប្រើបាន"'),
                subtitle: Text(
                    'ឥឡូវនេះ៖ ${widget.computer.status.label}'),
                value: _markWorking,
                onChanged: (v) => setState(() => _markWorking = v),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save),
              label: const Text('រក្សាទុក'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
