/// Architecture acceptance checks for Cimientos (REQ-ARCH-001).
/// Exit 0 when anchors + ADR are filled; non-zero lists gaps.
import 'dart:io';

void main() {
  final gaps = <String>[];
  final root = Directory.current.path;

  final adrDir = Directory('$root/docs/core/ADRs');
  final adrFiles = adrDir.existsSync()
      ? adrDir
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.md') && !f.path.contains('TEMPLATE'))
          .toList()
      : <File>[];

  if (adrFiles.isEmpty) {
    gaps.add('Missing ADR for stack O5=A / C1–C8 (no non-template ADR under docs/core/ADRs/)');
  } else {
    final adrText = adrFiles.map((f) => f.readAsStringSync()).join('\n');
    for (final needle in [
      'Dart Frog',
      'Drift',
      'PostgreSQL',
      'LWW',
      'monorepo',
      'Participante',
      'magic link',
    ]) {
      if (!adrText.toLowerCase().contains(needle.toLowerCase())) {
        gaps.add('ADR missing required topic: $needle');
      }
    }
  }

  final arch = File('$root/docs/core/SYSTEM_ARCHITECTURE.md');
  if (!arch.existsSync()) {
    gaps.add('SYSTEM_ARCHITECTURE.md missing');
  } else {
    final t = arch.readAsStringSync();
    if (t.contains('[e.g.') || t.contains('[Forbidden Tech')) {
      gaps.add('SYSTEM_ARCHITECTURE.md still has template placeholders');
    }
    for (final needle in [
      'Flutter',
      'Dart Frog',
      'Drift',
      'PostgreSQL',
      'JavaScript',
    ]) {
      if (!t.contains(needle)) {
        gaps.add('SYSTEM_ARCHITECTURE.md missing: $needle');
      }
    }
  }

  final flow = File('$root/docs/core/DATA_FLOW_MAP.md');
  if (!flow.existsSync()) {
    gaps.add('DATA_FLOW_MAP.md missing');
  } else {
    final t = flow.readAsStringSync();
    if (t.contains('[Describe') || t.contains('TODO') && t.length < 400) {
      gaps.add('DATA_FLOW_MAP.md appears unfilled');
    }
    if (!t.toLowerCase().contains('sync') || !t.toLowerCase().contains('lww')) {
      gaps.add('DATA_FLOW_MAP.md missing sync/LWW path');
    }
  }

  final spec = File('$root/docs/core/SPEC.md');
  if (!spec.existsSync()) {
    gaps.add('SPEC.md missing');
  } else {
    final t = spec.readAsStringSync();
    if (t.contains('[A high-level summary') || t.contains('Entity A')) {
      gaps.add('SPEC.md still has template placeholders');
    }
    for (final req in [
      'REQ-HOG-001',
      'REQ-USR-001',
      'REQ-PAR-001',
      'REQ-INV-001',
      'REQ-PLAN-001',
    ]) {
      if (!t.contains(req)) {
        gaps.add('SPEC.md missing $req');
      }
    }
  }

  if (gaps.isEmpty) {
    stdout.writeln('Architecture acceptance: PASS');
    exit(0);
  }

  stderr.writeln('Architecture acceptance: FAIL (${gaps.length} gaps)');
  for (final g in gaps) {
    stderr.writeln('- $g');
  }
  exit(1);
}
