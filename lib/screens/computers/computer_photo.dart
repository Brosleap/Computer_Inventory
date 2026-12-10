import 'package:material_ui/material_ui.dart';

import '../../core/photo_storage.dart';
import '../../data/models/computer.dart';

IconData iconForType(ComputerType t) => switch (t) {
      ComputerType.desktop => Icons.desktop_windows,
      ComputerType.laptop => Icons.laptop,
      ComputerType.allInOne => Icons.computer,
    };

/// រូបតូចរបស់ computer ឬ icon តាមប្រភេទ បើគ្មានរូប
class ComputerPhoto extends StatelessWidget {
  final String? photoName;
  final ComputerType type;
  final double size;

  const ComputerPhoto({
    super.key,
    required this.photoName,
    required this.type,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fallback = Container(
      width: size,
      height: size,
      color: scheme.secondaryContainer,
      child: Icon(iconForType(type),
          color: scheme.onSecondaryContainer, size: size * 0.5),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: photoName == null
          ? fallback
          : Image.file(
              PhotoStorage.fileFor(photoName!),
              width: size,
              height: size,
              fit: BoxFit.cover,
              cacheWidth: (size * 3).round(),
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}
