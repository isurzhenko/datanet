import 'package:flutter/material.dart';
import 'package:datanet/tokens.dart';

class AppChip extends StatefulWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  const AppChip({super.key, required this.label, this.selected = false, this.onTap});

  @override
  State<AppChip> createState() => _AppChipState();
}

class _AppChipState extends State<AppChip> {
  bool _hovered = false;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<SpacingTokens>()!;
    final colors = theme.colorScheme;
    final focus = theme.extension<FocusRingTokens>();
    final state = theme.extension<InteractionStateTokens>();

    final selected = widget.selected;
    var bg = selected ? colors.secondaryContainer : colors.surfaceVariant;
    final fg = selected ? colors.onSecondaryContainer : colors.onSurfaceVariant;
    if (_hovered) {
      bg = bg.withOpacity(1 - (state?.hoverOpacity ?? 0.04));
    }

    return InkWell(
      onTap: widget.onTap,
      borderRadius: BorderRadius.circular(16),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: EdgeInsets.symmetric(horizontal: spacing.sm, vertical: spacing.xs),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: selected ? (focus?.color ?? colors.secondary) : colors.outlineVariant, width: selected ? 2 : 1),
          ),
          child: Text(widget.label, style: TextStyle(color: fg)),
        ),
      ),
    );
  }
}
