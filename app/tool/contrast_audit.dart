// Dart script to audit contrast ratios between foreground/background semantic pairs.
// Run with: dart run tool/contrast_audit.dart
import 'dart:convert';
import 'dart:io';
import 'dart:math';

void main() async {
  final tokensPath = 'assets/tokens.json';
  final file = File(tokensPath);
  if (!file.existsSync()) {
    stderr.writeln('Tokens file not found at $tokensPath');
    exit(1);
  }
  final tokens = json.decode(await file.readAsString()) as Map<String, dynamic>;
  final colors = tokens['colors'] as Map<String, dynamic>? ?? {};

  // Define semantic pairs to check.
  final pairs = <List<String>>[
    ['on-background', 'background'],
    ['on-surface', 'surface'],
    ['primary/600', 'background'],
    ['accent/600', 'background'],
    ['error/600', 'background'],
    ['focus-ring', 'background'],
    ['border', 'surface'],
  ];

  bool allPass = true;
  for (final brightness in ['light', 'dark']) {
    stdout.writeln('Checking $brightness mode:');
    for (final pair in pairs) {
      final fg = _hex(colors[pair[0]]?[brightness]);
      final bg = _hex(colors[pair[1]]?[brightness]);
      if (fg == null || bg == null) {
        stderr.writeln('Missing colors for ${pair.join(' vs ')} ($brightness)');
        allPass = false;
        continue;
      }
      final ratio = _contrastRatio(fg, bg);
      final passText = ratio >= 4.5 ? 'PASS' : 'FAIL';
      stdout.writeln('  ${pair[0]} on ${pair[1]}: ${ratio.toStringAsFixed(2)} ($passText)');
      if (ratio < 4.5) allPass = false;
    }
    stdout.writeln('');
  }

  if (!allPass) {
    stderr.writeln('Contrast audit failed. Ratios below 4.5 detected.');
    exit(2);
  }
  stdout.writeln('All contrast checks passed (>= 4.5).');
}

List<double>? _hex(String? hex) {
  if (hex == null || !RegExp(r'^#([0-9A-Fa-f]{6})$').hasMatch(hex)) return null;
  final r = int.parse(hex.substring(1, 3), radix: 16) / 255.0;
  final g = int.parse(hex.substring(3, 5), radix: 16) / 255.0;
  final b = int.parse(hex.substring(5, 7), radix: 16) / 255.0;
  // Relative luminance per WCAG
  double _channel(double c) => c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4).toDouble();
  return [_channel(r), _channel(g), _channel(b)];
}

double _contrastRatio(List<double> fg, List<double> bg) {
  final l1 = 0.2126 * fg[0] + 0.7152 * fg[1] + 0.0722 * fg[2];
  final l2 = 0.2126 * bg[0] + 0.7152 * bg[1] + 0.0722 * bg[2];
  final lighter = max(l1, l2);
  final darker = min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}
