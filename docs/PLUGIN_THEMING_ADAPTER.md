# Plugin Theming Adapter

Provides a contract ensuring third-party or plugin-provided chart/rendering libraries integrate seamlessly with the Datanet design system (tokens, accessibility, interaction states, high-contrast mode).

## 1. Goals
- Enforce visual consistency (colors, typography, spacing, motion) across core and plugin charts.
- Avoid hard-coded styling inside plugins; centralize style derivation.
- Support light, dark, and high-contrast modes transparently.
- Provide minimal API surface to reduce maintenance burden.

## 2. Adapter Interface (Dart pseudo)
```dart
abstract class PluginThemingAdapter {
  String id; // unique plugin id
  ChartContext context; // dataset + filter context (optional for conditional styling)

  PluginPalette resolvePalette(ThemeTokens tokens);
  PluginTypography resolveTypography(ThemeTokens tokens);
  PluginLayout resolveLayout(ThemeTokens tokens);
  PluginMotion resolveMotion(ThemeTokens tokens);
  PluginAccessibilityHints resolveA11y(ThemeTokens tokens);

  // Optional hook for mode changes (light/dark/highContrast) if plugin caches colors
  void onThemeModeChanged(ThemeMode mode, bool highContrast);
}
```

### 2.1 Models
```dart
class PluginPalette {
  final Color background; // chart background
  final Color surface; // inner plotting area surface
  final List<Color> categoricalSequence; // reused or extended
  final List<Color> sequentialGradient; // min -> max
  final List<Color> divergingGradient; // negative -> neutral -> positive
  final Color gridline; // subtle gridlines
  final Color axisLabel; // axis label color
  final Color axisTick; // tick label color
  final Color focusOutline; // selection/focus outline
  final Color selectionFill; // selection fill overlay
  final Color tooltipBackground; // tooltip surface
  final Color tooltipText; // tooltip foreground text
}

class PluginTypography {
  final TextStyle axisLabel;
  final TextStyle axisTick;
  final TextStyle legendItem;
  final TextStyle tooltip;
  final TextStyle title;
}

class PluginLayout {
  final double axisThickness;
  final double gridlineStroke;
  final double focusOutlineStroke;
  final double selectionFillOpacity; // 0-1
  final EdgeInsets chartPadding; // top/right/bottom/left
  final int maxLegendItemsBeforeScroll;
}

class PluginMotion {
  final Duration tooltipFade;
  final Duration selectionTransition;
  final Curve easing;
}

class PluginAccessibilityHints {
  final bool reducedMotion; // propagate OS setting
  final double minContrastRatio; // used for fallback adjustments
  final bool highContrast; // mode flag
}
```

## 3. Token Mapping Rules
- Colors derive from `chartTheme` categorical/sequential/diverging; no plugin-defined hex values.
- In high-contrast mode: axisLabel/axisTick use elevated contrast tokens; gridline opacity increases.
- Tooltip background uses `surface` (light) or `surface` dark variant with 92-96% opacity.
- Focus outline uses `accent/600` (light) or `accent/300` (dark/high-contrast), thickness 2px (3px in high-contrast).

## 4. Lifecycle
1. Plugin registers adapter in a global registry: `PluginThemeRegistry.register(id, adapterFactory)`.
2. Core chart host resolves current `ThemeTokens` and invokes adapter to obtain palette/typography/layout/motion/a11y objects.
3. On theme or contrast mode change, host calls `onThemeModeChanged` allowing plugin to invalidate caches.
4. Plugins should avoid retaining raw color references; rebuild on change.

## 5. High-Contrast Behavior
- Increase axisLabel/legendItem weight by one level (e.g., Regular -> Medium) if contrast <7:1.
- Ensure focusOutlineStroke = 3px.
- selectionFillOpacity raised by ~4% to improve visibility while not obscuring data.

## 6. Accessibility Guarantees
- All text styles must achieve ≥4.5:1 contrast against their backgrounds (adapter responsible for fallback if base token fails).
- Tooltip text minimum 12px size; axisTick minimum 12px with truncation/ellipsis logic provided by plugin.
- Reduced motion: selectionTransition replaced with zero-duration fade or immediate state change; tooltipFade ≤80ms.

## 7. Validation & Testing
- Golden tests: axis labels, legend rendering, tooltip style (light/dark/high-contrast).
- Contrast tests: compute luminance for axisLabel/axisTick/legendItem/tooltip vs background.
- Motion tests: ensure durations respect reduced motion setting.
- Registry test: verify adapter resolves without throwing across all modes.

## 8. Fallback Strategy
- If plugin requests more colors than available in categoricalSequence, wrap around and apply subtle pattern overlay (diagonal stripe) to differentiate.
- If sequentialGradient length < required stops, interpolate linearly to requested count.
- Diverging outside bounds: values beyond domain clamp to end colors.

## 9. Performance Considerations
- Adapter resolution should be O(1) over token counts; avoid expensive computations.
- Cache computed gradients if heavy interpolation needed; invalidate on theme change.

## 10. Security Considerations
- Plugins cannot access raw system resources beyond allowed Flutter APIs; theming adapter returns pure data objects.
- No dynamic code execution; plugin must be a compiled Dart package.

## 11. Versioning
- Initial adapter spec version: 1.0.0.
- Breaking changes require design system major version increment and migration notes.

## 12. Registry Example
```dart
class PluginThemeRegistry {
  static final Map<String, PluginThemingAdapter Function(ChartContext)> _factories = {};

  static void register(String id, PluginThemingAdapter Function(ChartContext) factory) {
    _factories[id] = factory;
  }

  static PluginThemingAdapter resolve(String id, ChartContext ctx) {
    final factory = _factories[id];
    if (factory == null) throw ArgumentError('No adapter registered for $id');
    return factory(ctx);
  }
}
```

## 13. Migration Notes (Future)
- Add dynamic color support: adapter receives OS dynamic palette object and remaps chart hues.
- Add contrast override path for charts with dense labeling (e.g., violin plots).

---
References: `DESIGN_SYSTEM.md` (tokens, high-contrast), `ARCHITECTURE.md` (chart adapters), `UI_V1.md` (chart UI), `SRS.md` (accessibility requirements).
