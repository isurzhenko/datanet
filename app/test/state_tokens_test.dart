import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:datanet/tokens.dart';

void main() {
  group('InteractionStateTokens', () {
    test('parses from design tokens JSON', () async {
      final tokens = await DesignTokens.load();
      final interaction = InteractionStateTokens.from(tokens);
      expect(interaction.hoverOpacity, inInclusiveRange(0, 1));
      expect(interaction.focusOpacity, inInclusiveRange(0, 1));
      expect(interaction.pressedOpacity, inInclusiveRange(0, 1));
      expect(interaction.disabledOpacity, inInclusiveRange(0, 1));
      expect(interaction.focusColorLight, isA<Color>());
      expect(interaction.focusColorDark, isA<Color>());
    });

    test('default fallback values (manual)', () {
      final interaction = InteractionStateTokens(
        hoverOpacity: 0.04,
        focusOpacity: 0.06,
        pressedOpacity: 0.10,
        disabledOpacity: 0.40,
        focusColorLight: const Color(0xFF000000),
        focusColorDark: const Color(0xFFFFFFFF),
      );
      expect(interaction.hoverOpacity, 0.04);
      expect(interaction.focusOpacity, 0.06);
      expect(interaction.pressedOpacity, 0.10);
      expect(interaction.disabledOpacity, 0.40);
      expect(interaction.focusColorLight, equals(const Color(0xFF000000)));
      expect(interaction.focusColorDark, equals(const Color(0xFFFFFFFF)));
    });
  });
}
