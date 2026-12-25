import 'dart:io';

import 'package:test/test.dart';

void main() {
  test('[REQ-ARCH-001] product tests name a SPEC requirement', () {
    final root = _repoRoot();
    final spec = File('${root.path}/docs/core/SPEC.md').readAsStringSync();
    final missing = <String>[];
    final files = _testFiles(root);
    assert(files.isNotEmpty, 'pre: found test files');
    for (final file in files) {
      if (_isParkedDesignTest(root, file)) {
        continue;
      }
      final source = file.readAsStringSync();
      final names = _testNames(source);
      for (final name in names) {
        final tag = _reqTag(name);
        if (tag == null || !spec.contains(tag)) {
          missing.add('${_relative(root, file)} :: $name');
        }
      }
    }
    expect(missing, isEmpty, reason: missing.take(20).join('\n'));
  });
}

Directory _repoRoot() {
  var dir = Directory.current;
  for (var i = 0; i < 6; i++) {
    if (File('${dir.path}/docs/core/SPEC.md').existsSync()) {
      return dir;
    }
    dir = dir.parent;
  }
  fail('could not find repo root from ${Directory.current.path}');
}

List<File> _testFiles(Directory root) {
  final out = <File>[];
  const skip = {'.dart_tool', 'build', '.git'};
  void walk(Directory dir, int depth) {
    if (depth > 12) return;
    for (final entity in dir.listSync()) {
      final name = entity.path.split(Platform.pathSeparator).last;
      if (entity is Directory) {
        if (skip.contains(name)) continue;
        walk(entity, depth + 1);
      } else if (entity is File && name.endsWith('_test.dart')) {
        out.add(entity);
      }
    }
  }

  walk(root, 0);
  return out;
}

bool _isParkedDesignTest(Directory root, File file) {
  final relative = _relative(root, file);
  if (relative.startsWith('apps/mobile/test/design_handoff/')) {
    return true;
  }
  return relative == 'apps/admin/test/design_handoff_png_test.dart';
}

List<String> _testNames(String source) {
  final pattern = RegExp(
    r'''(?:^|\s)(?:test|testWidgets)\(\s*(['"])(.*?)\1''',
    dotAll: true,
    multiLine: true,
  );
  return [for (final match in pattern.allMatches(source)) match.group(2)!];
}

String? _reqTag(String name) {
  final match = RegExp(r'\[(REQ-[A-Z]+-[0-9]+)\]').firstMatch(name);
  return match?.group(1);
}

String _relative(Directory root, File file) {
  final prefix = '${root.path}/';
  if (file.path.startsWith(prefix)) {
    return file.path.substring(prefix.length);
  }
  return file.path;
}
