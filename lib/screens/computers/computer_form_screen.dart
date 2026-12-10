import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/photo_storage.dart';
import '../../data/models/computer.dart';
import '../../providers/computer_provider.dart';
import '../../providers/department_provider.dart';
import 'preset_field.dart';

class ComputerFormScreen extends ConsumerStatefulWidget {
  final Computer? computer;

  const ComputerFormScreen({super.key, this.computer});

  @override
  ConsumerState<ComputerFormScreen> createState() =>
      _ComputerFormScreenState();
}

class _ComputerFormScreenState extends ConsumerState<ComputerFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final _assetCode = TextEditingController(text: _c?.assetCode);
  late final _brand = TextEditingController(text: _c?.brand);
  late final _model = TextEditingController(text: _c?.model);
  late final _cpu = TextEditingController(text: _c?.cpu);
  late final _ram = TextEditingController(text: _c?.ram);
  late final _storage = TextEditingController(text: _c?.storage);
  late final _os = TextEditingController(text: _c?.os);
  late final _serial = TextEditingController(text: _c?.serialNumber);
  late final _ip = TextEditingController(text: _c?.ipAddress);
  late final _user = TextEditingController(text: _c?.userName);
  late final _note = TextEditingController(text: _c?.note);

  late ComputerType _type = _c?.type ?? ComputerType.desktop;
  late ComputerStatus _status = _c?.status ?? ComputerStatus.working;
  late int? _departmentId = _c?.departmentId;
  late DateTime? _purchaseDate = _c?.purchaseDate;

  String? _newPhotoPath; // រូបថ្មីដែលទើបជ្រើស (path បណ្តោះអាសន្ន)
  bool _removePhoto = false;
  bool _saving = false;
  bool _dirty = false; // មានការកែដែលមិនទាន់រក្សាទុក

  Computer? get _c => widget.computer;
  bool get _isEdit => _c != null;

  @override
  void dispose() {
    for (final c in [
      _assetCode, _brand, _model, _cpu, _ram, _storage, _os, _serial, _ip,
      _user, _note,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _confirmDiscard() async {
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ចាកចេញដោយមិនរក្សាទុក?'),
        content: const Text('ទិន្នន័យដែលអ្នកបានបញ្ចូលនឹងបាត់បង់។'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('បន្តកែ')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('ចាកចេញ')),
        ],
      ),
    );
    if (discard == true && mounted) {
      setState(() => _dirty = false);
      Navigator.pop(context);
    }
  }

  Future<void> _pickPhoto(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1280,
        imageQuality: 80,
      );
      if (file == null) return;
      setState(() {
        _newPhotoPath = file.path;
        _removePhoto = false;
        _dirty = true;
      });
    } catch (_) {
      _toast('មិនអាចបើករូបថតបានទេ');
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _purchaseDate ?? now,
      firstDate: DateTime(1990),
      lastDate: DateTime(now.year + 1),
    );
    if (d != null) {
      setState(() {
        _purchaseDate = d;
        _dirty = true;
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final old = _c;
    String? photo = _removePhoto ? null : old?.photoPath;
    String? newlySaved;

    try {
      if (_newPhotoPath != null) {
        newlySaved = await PhotoStorage.save(_newPhotoPath!);
        photo = newlySaved;
      }

      final computer = Computer(
        id: old?.id,
        assetCode: _assetCode.text.trim(),
        brand: _brand.text.trim(),
        model: _model.text.trim(),
        type: _type,
        cpu: _cpu.text.trim(),
        ram: _ram.text.trim(),
        storage: _storage.text.trim(),
        os: _os.text.trim(),
        serialNumber: _serial.text.trim(),
        ipAddress: _ip.text.trim(),
        userName: _user.text.trim(),
        departmentId: _departmentId!,
        status: _status,
        purchaseDate: _purchaseDate,
        photoPath: photo,
        note: _note.text.trim(),
        createdAt: old?.createdAt,
      );

      final notifier = ref.read(computerProvider.notifier);
      final error = old == null
          ? await notifier.add(computer)
          : await notifier.edit(computer);

      if (error != null) {
        await PhotoStorage.delete(newlySaved);
        if (mounted) {
          setState(() => _saving = false);
          _toast(error);
        }
        return;
      }

      // លុបរូបចាស់ ប្រសិនបើបានប្តូរ ឬលុប
      if (old?.photoPath != null && old!.photoPath != photo) {
        await PhotoStorage.delete(old.photoPath);
      }
      if (mounted) {
        _dirty = false;
        Navigator.pop(context);
      }
    } catch (_) {
      await PhotoStorage.delete(newlySaved);
      if (mounted) {
        setState(() => _saving = false);
        _toast('មានបញ្ហាក្នុងការរក្សាទុក');
      }
    }
  }

  Widget _photoPreview() {
    final scheme = Theme.of(context).colorScheme;
    Widget child;
    if (_newPhotoPath != null) {
      child = Image.file(File(_newPhotoPath!), fit: BoxFit.cover);
    } else if (!_removePhoto && _c?.photoPath != null) {
      child = Image.file(
        PhotoStorage.fileFor(_c!.photoPath!),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => const Icon(Icons.broken_image),
      );
    } else {
      child = Icon(Icons.add_a_photo_outlined,
          size: 48, color: scheme.onSurfaceVariant);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: 200,
        width: double.infinity,
        color: scheme.surfaceContainerHighest,
        child: child,
      ),
    );
  }

  bool get _hasPhoto =>
      _newPhotoPath != null || (!_removePhoto && _c?.photoPath != null);

  Widget _field(
    TextEditingController controller,
    String label, {
    bool required = false,
    TextInputType? keyboard,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        decoration: InputDecoration(labelText: required ? '$label *' : label),
        validator: required
            ? (v) => (v == null || v.trim().isEmpty) ? 'សូមបញ្ចូល $label' : null
            : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final departments = ref.watch(departmentProvider).value ?? [];
    final d = _purchaseDate;

    return PopScope(
      canPop: !_dirty || _saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmDiscard();
      },
      child: Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'កែ computer' : 'បន្ថែម computer'),
      ),
      body: Form(
        key: _formKey,
        onChanged: () {
          if (!_dirty) setState(() => _dirty = true);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _photoPreview(),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _pickPhoto(ImageSource.camera),
                  icon: const Icon(Icons.photo_camera),
                  label: const Text('ថតរូប'),
                ),
                OutlinedButton.icon(
                  onPressed: () => _pickPhoto(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library),
                  label: const Text('ជ្រើសរូប'),
                ),
                if (_hasPhoto)
                  TextButton.icon(
                    onPressed: () => setState(() {
                      _newPhotoPath = null;
                      _removePhoto = true;
                      _dirty = true;
                    }),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('លុបរូប'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _field(_assetCode, 'លេខកូដទ្រព្យសម្បត្តិ', required: true),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DropdownButtonFormField<int>(
                // ignore: deprecated_member_use
                value: departments.any((s) => s.department.id == _departmentId)
                    ? _departmentId
                    : null,
                decoration: const InputDecoration(labelText: 'នាយកដ្ឋាន *'),
                items: [
                  for (final s in departments)
                    DropdownMenuItem(
                        value: s.department.id, child: Text(s.department.name)),
                ],
                onChanged: (v) => setState(() => _departmentId = v),
                validator: (v) => v == null ? 'សូមជ្រើសរើសនាយកដ្ឋាន' : null,
              ),
            ),
            _field(_user, 'អ្នកប្រើប្រាស់'),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DropdownButtonFormField<ComputerType>(
                // ignore: deprecated_member_use
                value: _type,
                decoration: const InputDecoration(labelText: 'ប្រភេទ'),
                items: [
                  for (final t in ComputerType.values)
                    DropdownMenuItem(value: t, child: Text(t.label)),
                ],
                onChanged: (v) => setState(() => _type = v ?? _type),
              ),
            ),
            _field(_brand, 'Brand'),
            _field(_model, 'Model'),
            _field(_cpu, 'CPU'),
            PresetField(controller: _ram, label: 'RAM', presets: ramPresets),
            PresetField(
                controller: _storage, label: 'Storage', presets: storagePresets),
            PresetField(
                controller: _os, label: 'Operating System', presets: osPresets),
            _field(_serial, 'Serial Number'),
            _field(_ip, 'IP Address', keyboard: TextInputType.number),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: DropdownButtonFormField<ComputerStatus>(
                // ignore: deprecated_member_use
                value: _status,
                decoration: const InputDecoration(labelText: 'ស្ថានភាព'),
                items: [
                  for (final s in ComputerStatus.values)
                    DropdownMenuItem(value: s, child: Text(s.label)),
                ],
                onChanged: (v) => setState(() => _status = v ?? _status),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: InkWell(
                onTap: _pickDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'ថ្ងៃទិញ',
                    suffixIcon: d == null
                        ? const Icon(Icons.calendar_today)
                        : IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () => setState(() {
                              _purchaseDate = null;
                              _dirty = true;
                            }),
                          ),
                  ),
                  child: Text(
                    d == null ? '-' : '${d.day}/${d.month}/${d.year}',
                  ),
                ),
              ),
            ),
            _field(_note, 'កំណត់ចំណាំ', maxLines: 3),
            const SizedBox(height: 8),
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
    ));
  }
}
