import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('contrast audit script passes', () async {
    final result = await Process.run('dart', ['run', 'tool/contrast_audit.dart'], workingDirectory: 'app');
    expect(result.exitCode, 0, reason: 'Contrast audit failed: ${result.stderr}\n${result.stdout}');
  });
}
