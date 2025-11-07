import 'package:flutter/material.dart';
import 'package:datanet/tokens.dart';

class AppInput extends StatelessWidget {
  final TextEditingController? controller;
  final String? placeholder;
  final String? errorText;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final Widget? leadingIcon;
  final Widget? trailingIcon;
  final TextInputType? keyboardType;

  const AppInput({super.key, this.controller, this.placeholder, this.errorText, this.enabled = true, this.onChanged, this.onSubmitted, this.leadingIcon, this.trailingIcon, this.keyboardType});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<SpacingTokens>()!;
    final focus = theme.extension<FocusRingTokens>();
    final colors = theme.colorScheme;
    final surfaceVariant = theme.dividerColor;

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: surfaceVariant, width: 1),
    );

    final focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: focus?.color ?? colors.primary, width: 2),
    );

    return TextField(
      controller: controller,
      enabled: enabled,
      keyboardType: keyboardType,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: spacing.md, vertical: spacing.sm),
        hintText: placeholder,
        errorText: errorText,
        prefixIcon: leadingIcon,
        suffixIcon: trailingIcon,
        filled: true,
        fillColor: colors.surface,
        border: border,
        enabledBorder: border,
        focusedBorder: focusedBorder,
        errorBorder: border.copyWith(borderSide: BorderSide(color: colors.error, width: 2)),
        disabledBorder: border,
      ),
    );
  }
}
