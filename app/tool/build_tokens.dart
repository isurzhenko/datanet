// Dart script to validate tokens.json against tokens.schema.json and generate a constants file.
// Run with: dart run tool/build_tokens.dart

import 'dart:convert';
import 'dart:io';

void main() async {
  final schemaPath = '../docs/tokens.schema.json';
  final tokensPath = 'assets/tokens.json';
  final schemaFile = File(schemaPath);
  final tokensFile = File(tokensPath);
  if (!schemaFile.existsSync()) {
    stderr.writeln('Schema not found at $schemaPath');
    exit(1);
  }
  if (!tokensFile.existsSync()) {
    stderr.writeln('Tokens file not found at $tokensPath');
    exit(1);
  }
  final schema = json.decode(await schemaFile.readAsString()) as Map<String, dynamic>;
  final tokens = json.decode(await tokensFile.readAsString()) as Map<String, dynamic>;

  // Basic structural validation (not full JSON Schema evaluation to keep dependencies light).
  for (final req in (schema['required'] as List<dynamic>)) {
    if (!tokens.containsKey(req)) {
      stderr.writeln('Missing required root key: $req');
      exit(2);
    }
  }

  // Validate color hex format.
  final colors = tokens['colors'] as Map<String, dynamic>? ?? {};
  final hexRegex = RegExp(r'^#([0-9A-Fa-f]{6})$');
  for (final entry in colors.entries) {
    final light = entry.value['light'];
    final dark = entry.value['dark'];
    if (light is! String || !hexRegex.hasMatch(light)) {
      stderr.writeln('Invalid light color hex for ${entry.key}: $light');
      exit(3);
    }
    if (dark is! String || !hexRegex.hasMatch(dark)) {
      stderr.writeln('Invalid dark color hex for ${entry.key}: $dark');
      exit(3);
    }
  }

  // Generate tokens.g.dart
  final outDir = Directory('lib/generated');
  if (!outDir.existsSync()) {
    outDir.createSync(recursive: true);
  }
  final buffer = StringBuffer();
  buffer.writeln('// Generated file. Do not edit manually.');
  buffer.writeln('class GeneratedColorTokens {');
  for (final entry in colors.entries) {
    final keySafe = entry.key.replaceAll('/', '_').replaceAll('-', '_');
    buffer.writeln("  static const String ${keySafe}_light = '${entry.value['light']}';");
    buffer.writeln("  static const String ${keySafe}_dark = '${entry.value['dark']}';");
  }
  buffer.writeln('}');

  final outFile = File('lib/generated/tokens.g.dart');
  outFile.writeAsStringSync(buffer.toString());
  stdout.writeln('Generated ${outFile.path} with ${colors.length} color tokens.');
}
