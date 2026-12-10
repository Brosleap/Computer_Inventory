import 'package:material_ui/material_ui.dart';

const ramPresets = ['2GB', '4GB', '8GB', '12GB', '16GB', '32GB', '64GB'];

const storagePresets = [
  '128GB SSD',
  '256GB SSD',
  '512GB SSD',
  '1TB SSD',
  '500GB HDD',
  '1TB HDD',
  '2TB HDD',
];

const osPresets = [
  'Windows 10',
  'Windows 11',
  'Ubuntu',
  'macOS',
];

/// Dropdown ជម្រើសដែលមានស្រាប់ + ជម្រើស "ផ្សេងៗ" សម្រាប់បញ្ចូលដោយខ្លួនឯង
/// តម្លៃចុងក្រោយត្រូវបានរក្សាទុកក្នុង [controller] ដូចជា TextField ធម្មតា
class PresetField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final List<String> presets;

  const PresetField({
    super.key,
    required this.controller,
    required this.label,
    required this.presets,
  });

  @override
  State<PresetField> createState() => _PresetFieldState();
}

class _PresetFieldState extends State<PresetField> {
  static const _none = '';
  static const _other = '__other__';

  late String _selected;

  @override
  void initState() {
    super.initState();
    final t = widget.controller.text.trim();
    if (t.isEmpty) {
      _selected = _none;
    } else if (widget.presets.contains(t)) {
      _selected = t;
    } else {
      _selected = _other;
    }
  }

  void _onChanged(String? v) {
    final value = v ?? _none;
    setState(() {
      if (value == _other) {
        if (widget.presets.contains(widget.controller.text)) {
          widget.controller.clear();
        }
      } else {
        widget.controller.text = value;
      }
      _selected = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            // ignore: deprecated_member_use
            value: _selected,
            decoration: InputDecoration(labelText: widget.label),
            items: [
              const DropdownMenuItem(value: _none, child: Text('មិនបញ្ជាក់')),
              for (final p in widget.presets)
                DropdownMenuItem(value: p, child: Text(p)),
              const DropdownMenuItem(
                  value: _other, child: Text('ផ្សេងៗ (បញ្ចូលដោយខ្លួនឯង)')),
            ],
            onChanged: _onChanged,
          ),
          if (_selected == _other) ...[
            const SizedBox(height: 8),
            TextFormField(
              controller: widget.controller,
              decoration:
                  InputDecoration(labelText: '${widget.label} (ផ្សេងៗ)'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'សូមបញ្ចូល ${widget.label}'
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}
