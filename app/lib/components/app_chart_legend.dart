import 'package:flutter/material.dart';
import 'package:datanet/tokens.dart';
import 'package:datanet/chart_theme.dart';

class AppChartLegendItem {
  final String label;
  final Color color;
  final bool visible;
  AppChartLegendItem({required this.label, required this.color, this.visible = true});
}

class AppChartLegend extends StatelessWidget {
  final List<AppChartLegendItem> items;
  final ValueChanged<int>? onToggleVisibility;
  const AppChartLegend({super.key, required this.items, this.onToggleVisibility});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<SpacingTokens>()!;
    final chartTheme = theme.extension<ChartTheme>() ?? ChartTheme.from(theme);
    return Wrap(
      spacing: spacing.sm,
      runSpacing: spacing.xs,
      children: List.generate(items.length, (i) {
        final item = items[i];
        final borderColor = theme.colorScheme.outlineVariant.withOpacity(0.6);
        final labelStyle = chartTheme.legendLabelStyle;
        return Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onToggleVisibility == null ? null : () => onToggleVisibility!(i),
            child: AnimatedOpacity(
              opacity: item.visible ? 1.0 : 0.5,
              duration: const Duration(milliseconds: 160),
              child: Container(
                padding: chartTheme.legendPadding,
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: borderColor, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Color swatch
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: item.color,
                        borderRadius: BorderRadius.circular(3),
                        border: Border.all(color: theme.colorScheme.onSurface.withOpacity(0.06), width: 1),
                      ),
                    ),
                    SizedBox(width: spacing.xs),
                    Text(
                      item.label,
                      style: item.visible
                          ? labelStyle
                          : labelStyle.copyWith(decoration: TextDecoration.lineThrough),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}
