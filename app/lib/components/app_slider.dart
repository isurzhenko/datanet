import 'package:flutter/material.dart';

class AppSlider extends StatelessWidget {
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;
  final ValueChanged<double>? onChangeEnd;
  final String? label;

  const AppSlider({super.key, required this.value, required this.min, required this.max, this.divisions, required this.onChanged, this.onChangeEnd, this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        activeTrackColor: colors.primary,
        inactiveTrackColor: colors.surfaceVariant,
        thumbColor: colors.primary,
        overlayColor: colors.primary.withOpacity(0.12),
        valueIndicatorColor: colors.primary,
        trackHeight: 4,
      ),
      child: Slider(
        value: value,
        min: min,
        max: max,
        divisions: divisions,
        label: label,
        onChanged: onChanged,
        onChangeEnd: onChangeEnd,
      ),
    );
  }
}
