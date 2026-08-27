import 'dart:convert';
import 'dart:io';

const _manifestPath = 'tool/tokens/rythra_tokens.json';
const _dartOutputPath = 'lib/core/presentation/rythra_tokens.g.dart';
const _swiftOutputPath = 'macos/Runner/RythraTokens.generated.swift';

Future<void> main(List<String> arguments) async {
  final checkOnly = arguments.contains('--check');
  final manifest =
      jsonDecode(await File(_manifestPath).readAsString())
          as Map<String, Object?>;
  final colors = (manifest['colors']! as Map<String, Object?>)
      .cast<String, String>();
  final numbers = (manifest['numbers']! as Map<String, Object?>)
      .cast<String, num>();
  final sizes = (manifest['sizes']! as Map<String, Object?>).map(
    (key, value) => MapEntry(key, (value! as List<Object?>).cast<num>()),
  );
  final outputs = <String, String>{
    _dartOutputPath: _dartSource(colors, numbers, sizes),
    _swiftOutputPath: _swiftSource(colors, numbers),
  };
  var differs = false;
  for (final entry in outputs.entries) {
    final file = File(entry.key);
    final existing = await file.exists() ? await file.readAsString() : null;
    if (existing == entry.value) {
      continue;
    }
    differs = true;
    if (!checkOnly) {
      await file.create(recursive: true);
      await file.writeAsString(entry.value);
    }
  }
  if (checkOnly && differs) {
    stderr.writeln(
      'Generated design tokens are stale. Run: dart run tool/generate_tokens.dart',
    );
    exitCode = 1;
  }
}

String _dartSource(
  Map<String, String> colors,
  Map<String, num> numbers,
  Map<String, List<num>> sizes,
) {
  final buffer = StringBuffer()
    ..writeln(
      '// Generated from tool/tokens/rythra_tokens.json. Do not edit by hand.',
    )
    ..writeln("import 'package:flutter/widgets.dart';")
    ..writeln()
    ..writeln('abstract final class RythraTokens {');
  for (final entry in colors.entries) {
    buffer.writeln(
      '  static const Color ${entry.key} = Color(${entry.value});',
    );
  }
  for (final entry in numbers.entries) {
    buffer.writeln('  static const double ${entry.key} = ${entry.value};');
  }
  for (final entry in sizes.entries) {
    buffer.writeln(
      '  static const Size ${entry.key} = Size(${entry.value[0]}, ${entry.value[1]});',
    );
  }
  return (buffer..writeln('}')).toString();
}

String _swiftSource(Map<String, String> colors, Map<String, num> numbers) {
  final buffer = StringBuffer()
    ..writeln(
      '// Generated from tool/tokens/rythra_tokens.json. Do not edit by hand.',
    )
    ..writeln('import AppKit')
    ..writeln()
    ..writeln('enum RythraTokens {');
  for (final entry in colors.entries) {
    final argb = int.parse(entry.value.substring(2), radix: 16);
    final alpha = ((argb >> 24) & 0xff) / 255;
    final red = ((argb >> 16) & 0xff) / 255;
    final green = ((argb >> 8) & 0xff) / 255;
    final blue = (argb & 0xff) / 255;
    buffer.writeln(
      '  static let ${entry.key} = NSColor(srgbRed: ${red.toStringAsFixed(6)}, green: ${green.toStringAsFixed(6)}, blue: ${blue.toStringAsFixed(6)}, alpha: ${alpha.toStringAsFixed(6)})',
    );
  }
  for (final entry in numbers.entries) {
    buffer.writeln('  static let ${entry.key}: CGFloat = ${entry.value}');
  }
  return (buffer..writeln('}')).toString();
}
