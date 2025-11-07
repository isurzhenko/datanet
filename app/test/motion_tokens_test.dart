import 'package:flutter_test/flutter_test.dart';
import 'package:datanet/tokens.dart';

void main() {
  test('MotionTokens parses cubic curves', () {
    final tokens = MotionTokens.from(DesignTokens({
      'motion': {
        'durations': {'fast': 80, 'medium': 160, 'slow': 240},
        'easings': {'standard': 'cubic(0.4,0.0,0.2,1.0)'}
      }
    }));
    expect(tokens.fast.inMilliseconds, 80);
    expect(tokens.curveStandard, isNotNull);
  });
}
