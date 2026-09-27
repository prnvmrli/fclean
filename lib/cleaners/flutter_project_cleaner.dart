import 'package:path/path.dart' as p;

import '../models/cleanup_target.dart';
import '../services/file_system_service.dart';
import '../utils/path_safety.dart';
import 'cleaner.dart';

class FlutterProjectCleaner extends Cleaner {
  const FlutterProjectCleaner({
    required this.root,
    required FileSystemService fileSystem,
  }) : _fileSystem = fileSystem;

  final String root;
  final FileSystemService _fileSystem;

  @override
  String get name => 'Flutter project';

  @override
  Future<List<CleanupTarget>> discover() async {
    final normalizedRoot = p.normalize(p.absolute(root));
    if (isProtectedPath(normalizedRoot)) {
      return [];
    }

    final paths = {
      p.join(normalizedRoot, 'build'),
      p.join(normalizedRoot, '.dart_tool'),
      p.join(normalizedRoot, '.symlinks'),
      ...await _fileSystem.findNamedDirectories(
        root: normalizedRoot,
        names: {'build'},
        maxDepth: 5,
      ),
    };

    return paths.map((path) {
      return CleanupTarget(
        id: 'flutter:${p.basename(path)}:$path',
        label: 'Flutter ${p.basename(path)}',
        path: path,
        category: CleanupCategory.flutter,
      );
    }).toList();
  }
}
