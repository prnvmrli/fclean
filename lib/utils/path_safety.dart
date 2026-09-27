import 'dart:io';

import 'package:path/path.dart' as p;

bool isProtectedPath(String rawPath) {
  final absolute = p.normalize(p.absolute(rawPath));
  String resolved;
  try {
    resolved = FileSystemEntity.typeSync(absolute, followLinks: false) !=
            FileSystemEntityType.notFound
        ? (Directory(absolute).existsSync()
            ? Directory(absolute).resolveSymbolicLinksSync()
            : File(absolute).resolveSymbolicLinksSync())
        : absolute;
  } catch (_) {
    resolved = absolute;
  }

  final candidates = {
    absolute.toLowerCase(),
    resolved.toLowerCase(),
  };

  for (final target in candidates) {
    if (_isTargetProtected(target)) return true;
  }
  return false;
}

bool _isTargetProtected(String lowerPath) {
  if (lowerPath == '/' ||
      lowerPath.isEmpty ||
      lowerPath == p.rootPrefix(lowerPath).toLowerCase() ||
      p.split(lowerPath).length <= 1) {
    return true;
  }

  final exactProtectedDirs = <String>[
    '/',
    '/bin',
    '/boot',
    '/dev',
    '/etc',
    '/lib',
    '/lib64',
    '/private',
    '/private/var',
    '/private/etc',
    '/sbin',
    '/sys',
    '/usr',
    '/var',
    '/system',
    '/cores',
    '/opt',
    '/network',
    '/volumes',
    '/tmp',
    '/private/tmp',
    '/var/tmp',
    '/var/folders',
    '/private/var/folders',
    '/library',
    '/applications',
    '/users',
    '/home',
    '/root',
    'c:\\windows',
    'c:\\program files',
    'c:\\program files (x86)',
    'c:\\programdata',
    'c:\\users',
  ];

  for (final dir in exactProtectedDirs) {
    final normDir = p.normalize(dir).toLowerCase();
    if (lowerPath == normDir) return true;
  }

  final recursiveProtectedRoots = <String>[
    '/bin',
    '/boot',
    '/dev',
    '/etc',
    '/lib',
    '/lib64',
    '/sbin',
    '/sys',
    '/usr',
    '/system',
    '/cores',
    '/network',
    '/library',
    '/applications',
    '/private/etc',
    '/var/db',
    '/var/root',
    '/var/run',
    '/var/vm',
    '/private/var/db',
    '/private/var/root',
    '/private/var/run',
    '/private/var/vm',
    'c:\\windows',
    'c:\\program files',
    'c:\\program files (x86)',
  ];

  for (final sys in recursiveProtectedRoots) {
    final normSys = p.normalize(sys).toLowerCase();
    if (lowerPath == normSys || p.isWithin(normSys, lowerPath)) {
      return true;
    }
  }

  final home =
      Platform.environment['HOME'] ?? Platform.environment['USERPROFILE'];
  if (home != null) {
    final normHome = p.normalize(p.absolute(home)).toLowerCase();
    if (lowerPath == normHome) return true;

    final protectedUserExactDirs = [
      p.join(normHome, 'desktop'),
      p.join(normHome, 'documents'),
      p.join(normHome, 'downloads'),
      p.join(normHome, 'pictures'),
      p.join(normHome, 'music'),
      p.join(normHome, 'movies'),
      p.join(normHome, 'library'),
    ];

    for (final dir in protectedUserExactDirs) {
      if (lowerPath == dir) return true;
    }

    final protectedUserRecursiveDirs = [
      p.join(normHome, 'desktop'),
      p.join(normHome, 'documents'),
      p.join(normHome, 'pictures'),
      p.join(normHome, 'music'),
      p.join(normHome, 'movies'),
      p.join(normHome, '.ssh'),
      p.join(normHome, '.gnupg'),
      p.join(normHome, '.aws'),
    ];

    for (final dir in protectedUserRecursiveDirs) {
      if (lowerPath == dir || p.isWithin(dir, lowerPath)) return true;
    }

    final protectedFiles = [
      p.join(normHome, '.zshrc'),
      p.join(normHome, '.bashrc'),
      p.join(normHome, '.bash_profile'),
      p.join(normHome, '.profile'),
      p.join(normHome, '.gitconfig'),
    ];

    if (protectedFiles.contains(lowerPath)) return true;
  }

  return false;
}

bool isInside(String child, String parent) {
  final childPath = p.normalize(p.absolute(child));
  final parentPath = p.normalize(p.absolute(parent));
  return p.equals(childPath, parentPath) || p.isWithin(parentPath, childPath);
}
