import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/material.dart';

class DesignTokens {
  final Map<String, dynamic> raw;
  DesignTokens(this.raw);

  static Future<DesignTokens> load() async {
    try {
      final jsonStr = await rootBundle.loadString('assets/tokens.json');
      final map = json.decode(jsonStr) as Map<String, dynamic>;
      return DesignTokens(_mergePluginTokens(map));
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

  // Placeholder: merge plugin token namespaces of form plugin.<name>.colors into core colors without overriding.
  static Map<String, dynamic> _mergePluginTokens(Map<String, dynamic> base) {
    final merged = Map<String, dynamic>.from(base);
    for (final entry in base.entries) {
      if (entry.key.startsWith('plugin.') && entry.value is Map<String, dynamic>) {
        final pluginMap = entry.value as Map<String, dynamic>;
        final pluginColors = pluginMap['colors'] as Map<String, dynamic>?;
        if (pluginColors != null) {
          final colors = (merged['colors'] as Map<String, dynamic>? ?? {});
          pluginColors.forEach((k, v) {
            final namespacedKey = 'plugin:${k}';
            if (!colors.containsKey(namespacedKey)) {
              colors[namespacedKey] = v;
            }
          });
          merged['colors'] = colors;
        }
      }
    }
    return merged;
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

class ElevationTokens extends ThemeExtension<ElevationTokens> {
  final double low;
  final double medium;
  final double high;
  final double overlayAlphaDark;
  const ElevationTokens({
    required this.low,
    required this.medium,
    required this.high,
    required this.overlayAlphaDark,
  });

  factory ElevationTokens.from(DesignTokens? tokens) {
    final map = tokens?.raw['elevation'] as Map<String, dynamic>?;
    return ElevationTokens(
      low: (map?['low'] as num?)?.toDouble() ?? 1.0,
      medium: (map?['medium'] as num?)?.toDouble() ?? 3.0,
      high: (map?['high'] as num?)?.toDouble() ?? 6.0,
      overlayAlphaDark: (map?['overlayAlphaDark'] as num?)?.toDouble() ?? 0.08,
    );
  }

  @override
  ElevationTokens copyWith({double? low, double? medium, double? high, double? overlayAlphaDark}) => ElevationTokens(
        low: low ?? this.low,
        medium: medium ?? this.medium,
        high: high ?? this.high,
        overlayAlphaDark: overlayAlphaDark ?? this.overlayAlphaDark,
      );

  @override
  ThemeExtension<ElevationTokens> lerp(ThemeExtension<ElevationTokens>? other, double t) => this;
}

class MotionTokens extends ThemeExtension<MotionTokens> {
  final Duration fast;
  final Duration medium;
  final Duration slow;
  final String easingStandard;
  final String? easingEmphasized;
  final String? easingExit;
  final Curve curveStandard;
  final Curve? curveEmphasized;
  final Curve? curveExit;
  const MotionTokens({
    required this.fast,
    required this.medium,
    required this.slow,
    required this.easingStandard,
    this.easingEmphasized,
    this.easingExit,
    required this.curveStandard,
    this.curveEmphasized,
    this.curveExit,
  });

  factory MotionTokens.from(DesignTokens? tokens) {
    final map = tokens?.raw['motion'] as Map<String, dynamic>?;
    final durations = map?['durations'] as Map<String, dynamic>?;
    final easings = map?['easings'] as Map<String, dynamic>?;
    int _ms(String k, int d) => (durations?[k] as num?)?.toInt() ?? d;
    String? _ease(String k) => easings?[k] as String?;
    return MotionTokens(
      fast: Duration(milliseconds: _ms('fast', 100)),
      medium: Duration(milliseconds: _ms('medium', 200)),
      slow: Duration(milliseconds: _ms('slow', 300)),
      easingStandard: _ease('standard') ?? 'cubic(0.2,0.0,0.0,1.0)',
      easingEmphasized: _ease('emphasized'),
      easingExit: _ease('exit'),
      curveStandard: _parseCurve(_ease('standard') ?? 'cubic(0.2,0.0,0.0,1.0)'),
      curveEmphasized: _ease('emphasized') != null ? _parseCurve(_ease('emphasized')!) : null,
      curveExit: _ease('exit') != null ? _parseCurve(_ease('exit')!) : null,
    );
  }

  static Curve _parseCurve(String spec) {
    // Format: cubic(x1,y1,x2,y2) or predefined: linear, easeIn, easeOut, easeInOut
    spec = spec.trim();
    if (spec == 'linear') return Curves.linear;
    if (spec == 'easeIn') return Curves.easeIn;
    if (spec == 'easeOut') return Curves.easeOut;
    if (spec == 'easeInOut') return Curves.easeInOut;
    final cubic = RegExp(r'^cubic\(([-0-9.]+),([-0-9.]+),([-0-9.]+),([-0-9.]+)\)$');
    final m = cubic.firstMatch(spec);
    if (m != null) {
      final x1 = double.parse(m.group(1)!);
      final y1 = double.parse(m.group(2)!);
      final x2 = double.parse(m.group(3)!);
      final y2 = double.parse(m.group(4)!);
      return Cubic(x1, y1, x2, y2);
    }
    // Fallback
    return Curves.easeInOut;
  }

  @override
  MotionTokens copyWith({Duration? fast, Duration? medium, Duration? slow, String? easingStandard, String? easingEmphasized, String? easingExit}) => MotionTokens(
        fast: fast ?? this.fast,
        medium: medium ?? this.medium,
        slow: slow ?? this.slow,
        easingStandard: easingStandard ?? this.easingStandard,
        easingEmphasized: easingEmphasized ?? this.easingEmphasized,
        easingExit: easingExit ?? this.easingExit,
    curveStandard: curveStandard,
    curveEmphasized: curveEmphasized,
    curveExit: curveExit,
      );

  @override
  ThemeExtension<MotionTokens> lerp(ThemeExtension<MotionTokens>? other, double t) => this;
}

class InteractionStateTokens extends ThemeExtension<InteractionStateTokens> {
  final double hoverOpacity;
  final double focusOpacity;
  final double pressedOpacity;
  final double disabledOpacity;
  final Color focusColorLight;
  final Color focusColorDark;
  const InteractionStateTokens({
    required this.hoverOpacity,
    required this.focusOpacity,
    required this.pressedOpacity,
    required this.disabledOpacity,
    required this.focusColorLight,
    required this.focusColorDark,
  });

  factory InteractionStateTokens.from(DesignTokens? tokens) {
    final map = tokens?.raw['state'] as Map<String, dynamic>?;
  Color _parse(String? hex) => DesignTokens._parseHex(hex) ?? Colors.transparent;
    final focusMap = map?['focusColor'] as Map<String, dynamic>?;
    return InteractionStateTokens(
      hoverOpacity: (map?['hoverOpacity'] as num?)?.toDouble() ?? 0.04,
      focusOpacity: (map?['focusOpacity'] as num?)?.toDouble() ?? 0.06,
      pressedOpacity: (map?['pressedOpacity'] as num?)?.toDouble() ?? 0.10,
      disabledOpacity: (map?['disabledOpacity'] as num?)?.toDouble() ?? 0.40,
      focusColorLight: _parse(focusMap?['light'] as String?),
      focusColorDark: _parse(focusMap?['dark'] as String?),
    );
  }

  @override
  InteractionStateTokens copyWith({
    double? hoverOpacity,
    double? focusOpacity,
    double? pressedOpacity,
    double? disabledOpacity,
    Color? focusColorLight,
    Color? focusColorDark,
  }) => InteractionStateTokens(
        hoverOpacity: hoverOpacity ?? this.hoverOpacity,
        focusOpacity: focusOpacity ?? this.focusOpacity,
        pressedOpacity: pressedOpacity ?? this.pressedOpacity,
        disabledOpacity: disabledOpacity ?? this.disabledOpacity,
        focusColorLight: focusColorLight ?? this.focusColorLight,
        focusColorDark: focusColorDark ?? this.focusColorDark,
      );

  @override
  ThemeExtension<InteractionStateTokens> lerp(ThemeExtension<InteractionStateTokens>? other, double t) => this;
}

