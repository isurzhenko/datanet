import 'package:flutter/material.dart';
import 'package:datanet/tokens.dart';

enum AppButtonVariant { primary, secondary, destructive }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;

  const AppButton({super.key, required this.label, this.onPressed, this.variant = AppButtonVariant.primary, this.icon});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mq = MediaQuery.maybeOf(context);
    final reduceMotion = mq?.disableAnimations == true || mq?.accessibleNavigation == true;
    final isEnabled = onPressed != null;
    final colors = theme.colorScheme;
    final spacing = theme.extension<SpacingTokens>()!;
    final focus = theme.extension<FocusRingTokens>();
    final motion = theme.extension<MotionTokens>();

    Color bg;
    Color fg;
    switch (variant) {
      case AppButtonVariant.primary:
        bg = colors.primary;
        fg = colors.onPrimary;
        break;
      case AppButtonVariant.secondary:
        bg = colors.secondaryContainer;
        fg = colors.onSecondaryContainer;
        break;
      case AppButtonVariant.destructive:
        bg = colors.error;
        fg = colors.onError;
        break;
    }

    final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(8));

    final stateTokens = theme.extension<InteractionStateTokens>();
    final button = ElevatedButton(
      style: ButtonStyle(
        shape: MaterialStatePropertyAll(shape),
        backgroundColor: MaterialStateProperty.resolveWith((states) {
          if (!isEnabled) return bg.withOpacity(stateTokens?.disabledOpacity ?? 0.5);
          if (states.contains(MaterialState.pressed)) return bg.withOpacity(1 - (stateTokens?.pressedOpacity ?? 0.1));
          if (states.contains(MaterialState.hovered)) return bg.withOpacity(1 - (stateTokens?.hoverOpacity ?? 0.04));
          if (states.contains(MaterialState.focused)) return bg.withOpacity(1 - (stateTokens?.focusOpacity ?? 0.06));
          return bg;
        }),
        foregroundColor: MaterialStatePropertyAll(fg),
        padding: MaterialStatePropertyAll(EdgeInsets.symmetric(horizontal: spacing.md, vertical: spacing.sm)),
        elevation: MaterialStatePropertyAll(theme.extension<ElevationTokens>()?.medium ?? 3.0),
      ),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18),
            SizedBox(width: spacing.xs),
          ],
          Text(label),
        ],
      ),
    );

    return Focus(
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          button,
          if (focus != null)
            Positioned.fill(
              child: IgnorePointer(
                child: AnimatedContainer(
                  duration: reduceMotion ? Duration.zero : (motion?.fast ?? const Duration(milliseconds: 100)),
                  curve: motion?.curveStandard ?? Curves.linear,
                  decoration: ShapeDecoration(shape: shape),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
