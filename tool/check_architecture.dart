import 'dart:io';

final RegExp _importPattern = RegExp("^import '([^']+)';");

Future<void> main() async {
  final violations = <String>[];
  await for (final entity in Directory('lib').list(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) {
      continue;
    }
    final source = entity.path.replaceFirst('lib/', '');
    final lines = await entity.readAsLines();
    for (var index = 0; index < lines.length; index++) {
      final match = _importPattern.firstMatch(lines[index]);
      if (match == null) {
        continue;
      }
      final target = _resolveOwnedImport(source, match.group(1)!);
      if (target == null) {
        continue;
      }
      final violation = _validateImport(source: source, target: target);
      if (violation != null) {
        violations.add('$source:${index + 1}: $violation');
      }
    }
  }
  if (violations.isNotEmpty) {
    stderr.writeln(violations.join('\n'));
    exitCode = 1;
  }
}

String? _resolveOwnedImport(String source, String import) {
  const packagePrefix = 'package:rythra/';
  if (import.startsWith(packagePrefix)) {
    return import.substring(packagePrefix.length);
  }
  if (!import.startsWith('.')) {
    return null;
  }

  final segments = <String>[...source.split('/')..removeLast()];
  for (final segment in import.split('/')) {
    if (segment == '.') {
      continue;
    }
    if (segment == '..') {
      if (segments.isNotEmpty) {
        segments.removeLast();
      }
      continue;
    }
    segments.add(segment);
  }
  return segments.join('/');
}

String? _validateImport({required String source, required String target}) {
  final sourceParts = source.split('/');
  final targetParts = target.split('/');
  final sourceOwner = sourceParts.first;
  final targetOwner = targetParts.first;

  if (sourceOwner == 'core' && targetOwner != 'core') {
    return 'core may only import core';
  }
  if (sourceOwner != 'features') {
    return null;
  }
  if (targetOwner == 'app') {
    return 'features must not import app';
  }
  if (targetOwner != 'features') {
    return null;
  }
  if (sourceParts.length < 3 || targetParts.length < 3) {
    return 'feature imports must name a feature and layer';
  }
  if (sourceParts[1] != targetParts[1]) {
    return 'features must not import another feature';
  }

  final sourceLayer = sourceParts[2];
  final targetLayer = targetParts[2];
  const allowedLayers = <String, Set<String>>{
    'domain': <String>{'domain'},
    'data': <String>{'data', 'domain'},
    'application': <String>{'application', 'data', 'domain'},
    'presentation': <String>{'presentation', 'application', 'domain'},
  };
  final allowed = allowedLayers[sourceLayer];
  if (allowed == null || !allowed.contains(targetLayer)) {
    return '$sourceLayer must not import $targetLayer';
  }
  return null;
}
