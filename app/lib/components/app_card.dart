import 'package:flutter/material.dart';
import 'package:datanet/tokens.dart';

class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool elevated;

  const AppCard({super.key, required this.child, this.padding, this.onTap, this.elevated = true});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<SpacingTokens>()!;
    final elevationTokens = theme.extension<ElevationTokens>();
    final motion = theme.extension<MotionTokens>();
    final mq = MediaQuery.maybeOf(context);
    final reduceMotion = mq?.disableAnimations == true || mq?.accessibleNavigation == true;

    final basePadding = padding ?? EdgeInsets.all(spacing.md);
    final cardElevation = elevated ? (elevationTokens?.low ?? 1.0) : 0.0;

    final card = Material(
      elevation: cardElevation,
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(8),
      child: Padding(padding: basePadding, child: child),
    );

    if (onTap == null) return card;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      splashFactory: InkRipple.splashFactory,
      child: AnimatedContainer(
        duration: reduceMotion ? Duration.zero : (motion?.fast ?? const Duration(milliseconds: 100)),
        curve: motion?.curveStandard ?? Curves.linear,
        child: card,
      ),
    );
  }
}
