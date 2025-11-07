import 'package:flutter/material.dart';

class ChartTheme extends ThemeExtension<ChartTheme> {
  final TextStyle axisLabelStyle;
  final TextStyle legendLabelStyle;
  final Color gridlineColor;
  final double gridlineWidth;
  final EdgeInsets legendPadding;

  const ChartTheme({
    required this.axisLabelStyle,
    required this.legendLabelStyle,
    required this.gridlineColor,
    required this.gridlineWidth,
    required this.legendPadding,
  });

  factory ChartTheme.from(ThemeData theme) {
    final onSurface = theme.colorScheme.onSurface;
    final grid = onSurface.withOpacity(0.12);
    return ChartTheme(
      axisLabelStyle: TextStyle(fontSize: 12, height: 1.2, color: onSurface.withOpacity(0.9)),
      legendLabelStyle: TextStyle(fontSize: 12, height: 1.2, color: onSurface.withOpacity(0.9)),
      gridlineColor: grid,
      gridlineWidth: 1,
      legendPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    );
  }

  @override
  ChartTheme copyWith({
    TextStyle? axisLabelStyle,
    TextStyle? legendLabelStyle,
    Color? gridlineColor,
    double? gridlineWidth,
    EdgeInsets? legendPadding,
  }) => ChartTheme(
        axisLabelStyle: axisLabelStyle ?? this.axisLabelStyle,
        legendLabelStyle: legendLabelStyle ?? this.legendLabelStyle,
        gridlineColor: gridlineColor ?? this.gridlineColor,
        gridlineWidth: gridlineWidth ?? this.gridlineWidth,
        legendPadding: legendPadding ?? this.legendPadding,
      );

  @override
  ThemeExtension<ChartTheme> lerp(ThemeExtension<ChartTheme>? other, double t) => this;
}
