import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// រក្សាទុករូបថតក្នុង storage របស់ app។
/// ក្នុង database រក្សាតែឈ្មោះឯកសារ (មិនមែន path ពេញ) ដើម្បីកុំឱ្យខូច path
/// ពេល app update ។
class PhotoStorage {
  static late Directory _dir;

  /// ហៅមួយដងក្នុង main() មុន runApp
  static Future<void> init() async {
    final docs = await getApplicationDocumentsDirectory();
    _dir = Directory(p.join(docs.path, 'computer_photos'));
    if (!await _dir.exists()) await _dir.create(recursive: true);
  }

  /// ចម្លងរូបពី path បណ្តោះអាសន្ន ចូល storage ហើយបង្ហាញឈ្មោះឯកសារ
  static Future<String> save(String sourcePath) async {
    final ext = p.extension(sourcePath);
    final name = '${DateTime.now().microsecondsSinceEpoch}$ext';
    await File(sourcePath).copy(p.join(_dir.path, name));
    return name;
  }

  static File fileFor(String name) => File(p.join(_dir.path, name));

  static Future<void> delete(String? name) async {
    if (name == null || name.isEmpty) return;
    final f = fileFor(name);
    if (await f.exists()) await f.delete();
  }
}
