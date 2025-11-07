import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/material.dart';

class DesignTokens {
  final Map<String, dynamic> raw;
  DesignTokens(this.raw);

  static Future<DesignTokens> load() async {
    try {
      final jsonStr = await rootBundle.loadString('assets/tokens.json');
      return DesignTokens(json.decode(jsonStr) as Map<String, dynamic>);
    } catch (_) {
      return DesignTokens({});
    }
  }

  Color color(String key, Brightness brightness, {Color? fallback}) {
    final colors = raw['colors'] as Map<String, dynamic>?; 
    final entry = colors?[key] as Map<String, dynamic>?;
    final hex = entry?[brightness == Brightness.dark ? 'dark' : 'light'] as String?;
    return _parseHex(hex) ?? fallback ?? Colors.blueGrey;
  }

  double spacing(String token) {
    final spacing = raw['spacing'] as Map<String, dynamic>?;
    return (spacing?[token] as num?)?.toDouble() ?? 8.0;
  }

  static Color? _parseHex(String? hex) {
    if (hex == null) return null;
    final buffer = StringBuffer();
    if (hex.length == 7 && hex.startsWith('#')) {
      buffer.write('ff');
      buffer.write(hex.substring(1));
      return Color(int.parse(buffer.toString(), radix: 16));
    }
    return null;
  }
}

class SpacingTokens extends ThemeExtension<SpacingTokens> {
  final double xs, sm, md, lg, xl, xxl;
  const SpacingTokens({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.xxl,
  });

  @override
  SpacingTokens copyWith({double? xs, double? sm, double? md, double? lg, double? xl, double? xxl}) => SpacingTokens(
        xs: xs ?? this.xs,
        sm: sm ?? this.sm,
        md: md ?? this.md,
        lg: lg ?? this.lg,
        xl: xl ?? this.xl,
        xxl: xxl ?? this.xxl,
      );

  @override
  ThemeExtension<SpacingTokens> lerp(ThemeExtension<SpacingTokens>? other, double t) => this;
}

class TypographyTokens extends ThemeExtension<TypographyTokens> {
  final TextStyle h1;
  final TextStyle body;
  const TypographyTokens({required this.h1, required this.body});

  @override
  TypographyTokens copyWith({TextStyle? h1, TextStyle? body}) => TypographyTokens(h1: h1 ?? this.h1, body: body ?? this.body);

  @override
  ThemeExtension<TypographyTokens> lerp(ThemeExtension<TypographyTokens>? other, double t) => this;
}

class ChartTokens extends ThemeExtension<ChartTokens> {
  final List<Color> categorical;
  final List<Color> sequential;
  final List<Color> diverging;
  const ChartTokens({required this.categorical, required this.sequential, required this.diverging});

  @override
  ChartTokens copyWith({List<Color>? categorical, List<Color>? sequential, List<Color>? diverging}) => ChartTokens(
        categorical: categorical ?? this.categorical,
        sequential: sequential ?? this.sequential,
        diverging: diverging ?? this.diverging,
      );

  @override
  ThemeExtension<ChartTokens> lerp(ThemeExtension<ChartTokens>? other, double t) => this;
}

class FocusRingTokens extends ThemeExtension<FocusRingTokens> {
  final Color color;
  final double thickness;
  const FocusRingTokens({required this.color, required this.thickness});

  @override
  FocusRingTokens copyWith({Color? color, double? thickness}) => FocusRingTokens(color: color ?? this.color, thickness: thickness ?? this.thickness);

  @override
  ThemeExtension<FocusRingTokens> lerp(ThemeExtension<FocusRingTokens>? other, double t) => this;
}

