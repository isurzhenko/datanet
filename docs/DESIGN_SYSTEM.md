# Design System — Datanet

A cohesive design system to unify look & feel across desktop and mobile, enabling fast, consistent implementation in Flutter.

Version: 1.0.0 — See DESIGN_SYSTEM_CHANGELOG.md for updates.

## 1. Principles
- Clarity over density: prioritize readability and direct manipulation
- Consistency: identical components and behaviors across platforms
- Accessibility first: color contrast, hit targets, keyboard/touch parity
- Scalability: tokens and components scale from phone to desktop
- Calm visuals: soft palette; highlight data, not chrome

## 2. Design tokens
Tokens are the single source of truth; all components reference tokens.

### 2.1 Color
- Palette: soft neutrals + accent hues
  - Primary: `primary/50..900` (blue)
  - Accent: `accent/50..900` (teal)
  - Semantic: success, warning, error, info
  - Surfaces: background, surface, surface-variant, overlay
  - Text: on-background, on-surface, on-primary, on-accent, muted
- Modes
  - Light and dark modes with mapped tokens
  - High-contrast mode increases contrast of surfaces, text, borders, and focus states while retaining brand hue relationships
- Chart colors
  - Categorical: 12-color loop, color-blind safe, adjustable saturation
  - Sequential: light→dark gradients for heatmaps
  - Diverging: center neutral for correlations (e.g., -1 to 1)
#### 2.1.1 Sample palette values (light)
| Token | Hex |
|-------|-----|
| primary/50 | #E8F3FF |
| primary/100 | #D0E7FF |
| primary/300 | #7CB7F5 |
| primary/600 | #1F6FD4 |
| primary/900 | #0D305E |
| accent/100 | #D2F6F1 |
| accent/300 | #78DACD |
| accent/600 | #1E9F90 |
| accent/900 | #0C4A45 |
| success/600 | #208A4B |
| warning/600 | #C97A05 |
| error/600 | #C94545 |
| info/600 | #2661A8 |

Dark mode maps each token to adjusted contrast versions; avoid pure #000/#FFF; maintain legibility.

#### 2.1.1.1 Sample palette values (dark)
| Token | Hex |
|-------|-----|
| primary/50 | #0F1B2A |
| primary/100 | #13233A |
| primary/300 | #25486E |
| primary/600 | #68A2F0 |
| primary/900 | #BFD8FF |
| accent/100 | #0E2624 |
| accent/300 | #1F4F4A |
| accent/600 | #6BD4C7 |
| accent/900 | #C9F1EC |
| success/600 | #61C489 |
| warning/600 | #E4A53B |
| error/600 | #E07A7A |
| info/600 | #66A0E0 |

#### 2.1.2 Chart categorical sequence (index → color)
`[primary/600, accent/600, success/600, warning/600, info/600, primary/300, accent/300, success/300, warning/300, info/300, primary/900, accent/900]`

#### 2.1.3 Fallback rules
- Dynamic/system accent unavailable: use `primary/600` as accent.
- High contrast (future): promote /900 tones for text, /600 for borders.

#### 2.1.4 High-contrast palette (implemented)
Purpose: meet or exceed WCAG AA for all text/UI with greater headroom in complex chart UIs.

Activation
- Respect OS/user setting via MediaQuery (Flutter: `MediaQuery.of(context).highContrast`). Provide a toggle in app settings.
- High-contrast modifies derived semantic tokens without changing the underlying brand palette names.

Token adjustments
- Surfaces: darken (light mode) or lighten (dark mode) by ~6–10% vs base; increase border contrast by ~25%.
- Text: elevate to higher-contrast tones (`on-*` moves closer to extremes) targeting 7:1 for body text where feasible.
- Focus ring: increase thickness to 3px and use `accent/600` (light) or `accent/300` (dark) with sufficient contrast.
- Links: use `primary/700` (light) / `primary/300` (dark); underline by default in high-contrast mode.

Sample high-contrast semantic tokens (light)
| Token | Hex | Notes |
|-------|-----|-------|
| background | #F7FAFE | +8% brightness vs base background |
| surface | #FFFFFF | Pure white cards for maximum separation |
| surface-variant | #E9EFF7 | Used for inputs and subtle containers |
| overlay | #0F141A99 | 60% opacity over background |
| on-background | #0B0F14 | Very dark text (≈#0B0F14) for 12–14:1 |
| on-surface | #10151B | |
| on-primary | #FFFFFF | |
| on-accent | #062A27 | Dark text on light accent where applicable |
| border | #2B3A4C | Stronger borders for separation |
| focus-ring | #1E9F90 | Accent 600, 3px outline |
| link | #1557B2 | Primary 700, always underlined |
| disabled | #99A7B6 | Increased contrast vs surface |

Sample high-contrast semantic tokens (dark)
| Token | Hex | Notes |
|-------|-----|-------|
| background | #0A0E14 | Slightly lighter than pure black to avoid bloom |
| surface | #10161F | Elevated surface |
| surface-variant | #162131 | Inputs and muted containers |
| overlay | #00000099 | 60% opacity over background |
| on-background | #E7EEF9 | High legibility text |
| on-surface | #D8E3F3 | |
| on-primary | #0A1220 | Dark ink over lightened primary |
| on-accent | #071815 | |
| border | #92A4BB | Strong but not glaring |
| focus-ring | #6BD4C7 | Accent 600, 3px outline |
| link | #9AC2FF | Primary 300 |
| disabled | #6B7889 | Elevated vs surface |

Charts in high-contrast
- Gridlines: increase opacity from 10–12% to 18–22%.
- Axis labels/ticks: ensure ≥4.5:1; elevate font weight by one step where needed.
- Selection/highlight: use `accent/600` outline + 8% fill (light) or 16% fill (dark).

Verification
- Automated: compute contrast (WCAG relative luminance) across token pairs used for text, icons, and controls; ensure thresholds hold.
- Manual: golden tests for components in high-contrast mode; chart snapshots verifying grid/label legibility.

### 2.2 Typography
 - Font scale (px): 12, 14, 16, 20, 24, 32, 40
 - Roles and specs table:

| Role | Size | Weight | Line height | Usage |
|------|------|--------|-------------|-------|
| Display | 40 | Bold | 1.2 | Rare hero headings |
| H1 | 32 | Semibold | 1.25 | Section headers |
| H2 | 24 | Semibold | 1.3 | Card titles |
| H3 | 20 | Medium | 1.35 | Chart panel titles |
| H4/H5/H6 | 16 | Medium | 1.4 | Subtitles |
| Body | 14/16 | Regular | 1.5 | General text |
| Caption | 12 | Regular | 1.4 | Hints, axis tick labels |
| Code | 12/14 | Regular (mono) | 1.4 | DSL/technical text |

 - Dynamic type: allow ±1 step per user preference; reflow labels.

### 2.3 Spacing & layout
- Base unit: 8px (mobile), 12px (desktop) — responsive scale
- Grid: 4/8pt system for paddings/margins; cards use 16/24 internal padding
- Breakpoints: <600 (compact), 600–1024 (medium), >1024 (wide)
#### 2.3.1 Spacing scale
| Token | px (mobile) | px (desktop) |
|-------|-------------|--------------|
| xs | 4 | 6 |
| sm | 8 | 12 |
| md | 16 | 20 |
| lg | 24 | 28 |
| xl | 32 | 36 |
| xxl | 48 | 56 |

Use md for most horizontal padding; lg for card content; xs only for dense internal grouping.

### 2.4 Radius & elevation
- Radius: 8 (default), 12 (cards), 20 (dialogs)
- Elevation: 0 (flat), 2 (card), 6 (sheet), 12 (dialog)
- Shadows tuned per theme (reduced in dark mode)

### 2.5 Motion
- Easing: standard (0.2s), smooth (0.3s), quick (0.12s)
- Use cases: hover/focus, press, open/close transitions, chart tooltip fade
- Reduce motion: respect OS reduce motion setting
#### 2.5.1 Motion catalog
| Interaction | Duration | Easing | Notes |
|-------------|----------|--------|-------|
| Button hover | 120ms | easeOutCubic | Color/background fade |
| Button press | 80ms | linear -> easeOut | Scale 0.98 then release |
| Dialog open | 200ms | easeOutCubic | Fade + elevate |
| Chart tooltip | 120ms | easeInOutQuad | Fade/translate 4px |
| Filter chip add/remove | 160ms | easeOutCubic | Slide in/out horizontally |
| Tab switch | 200ms | easeInOutCubic | Underline slide + content crossfade |
| Zoom animation debounce | 150ms | easeOut | Only after gesture end |

Reduced motion: durations <= 80ms, no translation animations (opacity only).

### 2.6 Elevation tokens (implemented)
Semantic elevation levels (dp) unify perception of depth:
- low: base raised surfaces (cards)
- medium: higher overlays (menus, popovers)
- high: dialogs and temporary layers
Dark mode can use an `overlayAlphaDark` token to apply subtle color overlays instead of heavy shadows.

### 2.7 State tokens (implemented)
State-driven opacity ramps and focus color enable consistent interaction feedback:
- hoverOpacity: 0.04; focusOpacity: 0.06; pressedOpacity: 0.10; disabledOpacity: 0.40
- focusColor: brand-aligned focus ring color (light/dark variants)
Applied to interactive components (e.g., `AppButton`).

#### 2.7.1 Consumption patterns (Flutter)
- General rule: prefer overlays/alpha to preserve base hues; avoid ad-hoc darken/lighten logic in components.
- Mapping to states
  - Hover: apply a subtle overlay (or reduce background alpha) using `hoverOpacity`.
  - Pressed: stronger overlay using `pressedOpacity`.
  - Focus: show an outline using `focusColorLight/Dark` plus FocusRing thickness tokens; do not change fill.
  - Disabled: reduce content alpha by `disabledOpacity`; remove elevation and disable interactions.
- Brightness-aware
  - Choose `focusColorLight` in light themes and `focusColorDark` in dark themes.
  - For surface containers, an easy approach is `bg' = bg.withOpacity(1 - hoverOpacity)` for hover and `1 - pressedOpacity` for pressed.
- Material state integration
  - Use `MaterialStateProperty.resolveWith` to derive colors/decoration per state; ensure `disabled` and `selected` have highest precedence when applicable.
- Accessibility
  - Always show visible focus rings on keyboard focus, even if mouse hover is present.
  - Respect reduce-motion by shortening or removing hover/pressed animations; maintain color feedback.

Example (Dart, simplified):
```dart
final state = Theme.of(context).extension<InteractionStateTokens>()!;
final focus = Theme.of(context).extension<FocusRingTokens>()!;
final bg = colors.secondaryContainer;

final decoration = MaterialStateProperty.resolveWith<BoxDecoration>((states) {
  double opacity = 1.0;
  if (states.contains(MaterialState.disabled)) opacity -= state.disabledOpacity;
  else if (states.contains(MaterialState.pressed)) opacity -= state.pressedOpacity;
  else if (states.contains(MaterialState.hovered)) opacity -= state.hoverOpacity;
  return BoxDecoration(
    color: bg.withOpacity(opacity),
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: colors.outlineVariant),
  );
});

// Focus ring (outline)
final focusColor = Theme.of(context).brightness == Brightness.dark
  ? state.focusColorDark
  : state.focusColorLight;
```

### 2.8 Motion tokens (implemented)
Structured durations and easings consumed by animation code:
```
durations: fast=100ms, medium=200ms, slow=300ms
easings: standard=cubic(0.2,0.0,0.0,1.0), emphasized=cubic(0.3,0.0,0.0,1.0), exit=cubic(0.4,0.0,0.0,1.0)
```
Mapped via `MotionTokens` ThemeExtension.

## 3. Components
- Buttons: primary, secondary, text, icon; sizes (sm/md/lg)
- Inputs: text, numeric, slider, select, chips, date/time picker
- Navigation: tabs, sidebar, app bar, breadcrumbs (desktop)
- Feedback: snackbar, banner, dialog, tooltip, skeleton
- Data display: card, list, table, empty state
- Chart UI: legend, axis labels, gridlines, color scale, selection handles

States to support: default, hover, focus (visible focus ring), active, disabled, loading, error.
### 3.1 Component contracts
Each component defines API, states, and accessibility semantics.

#### Button
- Props: `variant` (primary|secondary|text|icon), `size` (sm|md|lg), `onPressed`, `icon`, `label`, `loading`.
- Sizes: sm (32px height, 12px horizontal), md (40px, 16px), lg (48px, 20px).
- Focus ring: 2px accent/300 outside bounds.
- Disabled: 40% opacity, no elevation.
- Loading: spinner replaces icon; label stays.

#### Input (Text/Numeric)
- Props: `value`, `placeholder`, `errorText`, `onChanged`, `onSubmitted`, `leadingIcon`, `trailingIcon`.
- States: error (border error/600), focus (border primary/600 + glow), disabled (background surface-variant).
- Validation: show error below field in caption style.

#### Slider
- Min/Max labels (body style), thumb radius 12, track height 4.
- Active track primary/600; inactive track surface-variant.
- Tooltip on drag showing value.

#### Select / Multi-select chips
- Dropdown: elevation 6; max visible items 8, scroll after.
- Chips: selected background accent/300, deselected surface-variant.
- Keyboard: arrow keys navigate options; space to toggle.

#### Date/Time Picker
- Range selection with dual calendar (desktop) or stacked months (mobile).
- Presets panel: last 7/30/90 days, YTD.
- Timezone badge showing selected zone.

#### Card
- Padding md; elevation 2; hover elevation 4 (desktop only).
- Header: title (h6) + optional actions (icon buttons).
- Loading skeleton: pulses at 12% opacity change.

#### Components Gallery (implemented)
Screen route showcasing primitive components (buttons, cards) for visual QA and future golden tests. Accessible via navigation tab "Components".

#### Tooltip
- Max width 240px; padding sm; arrow size 8; elevation 6.
- Accessible: `semanticsLabel` matches visible content.

#### Snackbar
- Duration default 4s; action button variant text.
- Position: bottom (mobile), bottom-left (desktop).

#### Dialog
- Width: mobile full-bleed minus spacing lg; desktop 480–640px.
- Close via ESC, backdrop click (unless critical).

#### ChartLegend
- Scrollable if >8 items; each item 24px height, color swatch radius 4.
- Toggle series visibility with checkbox or tap; focusable entries.

#### EmptyState
- Icon size 64px, headline h6, body caption, primary CTA button.

### 3.2 Naming conventions
- Dart: `AppColors.primary600`, `AppSpacing.md`, `AppTypography.h6`.
- File structure: `lib/design_system/{tokens,components,theme,chart}`.

High-contrast implementation in Flutter
- Provide a `HighContrastTheme` variant derived from base tokens.
- Switch via `MediaQuery.highContrast` with a user override in settings.
- Expose `theme.isHighContrast` to component contracts for subtle tweaks (e.g., underline links, thicker focus rings).

## 4. Charts styling
- Axes: muted gridlines, clear labels, tick density adapts to zoom
- Legends: collapsible; truncate long labels with tooltip
- Tooltips: compact, readable; show exact values, units, and filters applied
- Selections: high-contrast highlight; cross-filter state indicated via chip/badge
- Pie: 7-slice cap; group rest into “Other” with patterned fill or muted color
- Heatmap: diverging palette with zero-centered neutral; legend min/mid/max labels
### 4.1 Style matrix (by chart type)
| Chart | Min sample | Max ticks | Label truncation | Interaction |
|-------|------------|-----------|------------------|-------------|
| Time series | 1 | dynamic (<8 small, <12 large) | >14 chars truncate | Zoom, pan, brush |
| Bar | 1 | categories ≤12 else scroll | >10 chars truncate | Click select, range brush vertical |
| Line | 1 | dynamic like time | >14 chars truncate | Point hover, segment highlight |
| Pie | 1 | slices ≤7 shown | >12 chars truncate | Slice select |
| Scatter | 2 | axis ticks adaptive | >12 chars truncate | Lasso/rect (v1 rect) |
| Heatmap | 4 pairs | 8 x, 8 y | >10 chars truncate | Cell click |

### 4.2 Color assignment
- Categorical index selects color from sequence; overflow wraps.
- Sequential scale: compute min/max; map value → gradient; missing values use surface-variant pattern.
- Diverging: negative → warning palette blend, positive → accent/primary blend, zero → neutral.

## 5. Accessibility
- Contrast ratios: aim for WCAG AA (4.5:1 text; 3:1 UI components)
- Hit targets: ≥44px on mobile; cursor changes on interactive elements
- Keyboard: tab order, focus indicators, Esc to dismiss dialogs; shortcuts on desktop
- Screen readers: semantics and labels on interactive/chart elements
### 5.1 Metrics & thresholds
- Focus ring contrast ≥3:1 against background.
- Body text min size 14px; caption 12px (avoid smaller).
- Tooltip text min size 12px; ensure readable contrast.
- Keyboard shortcut discoverability: tooltip or help modal listing all shortcuts.

## 6. Theming in Flutter
- Implement tokens via ThemeData extensions and InheritedTheme
- Define semantic color/spacing/typography classes consumed by widgets
- Centralize chart styling via a ChartTheme (custom) to standardize axes/legends/colors
- Support dynamic color (Android 12+) and system appearance toggles
### 6.1 Implementation notes
- Provide `AppTheme` class exposing tokens; choose variant via `MediaQuery` & user settings.
- Use `ThemeExtension` for custom token groups (Spacing, Elevation, ChartTheme).
- Avoid passing raw colors; rely on semantic getters (e.g., `theme.colors.error`) for future flexibility.
 - ChartTheme added as a ThemeExtension to centralize axis labels, gridlines, and legend spacing.
 - MotionTokens now parse easing strings (e.g., `cubic(…)`) into Flutter `Curve`s; components use `curveStandard`.
 - Reduced-motion honored via `MediaQuery.disableAnimations`/`accessibleNavigation`: components shorten animations to zero.
 - ElevationTokens & MotionTokens integrated in `ThemeData.extensions`; motion easings are strings currently, map to Curves where needed.
 - Tokens loader includes a plugin token merge stub that accepts `plugin.<name>.colors` and exposes them under namespaced keys.

## 7. Internationalization
- Number/date formatting via intl; respect locale in axes and tooltips
- Right-to-left (RTL) readiness: mirror layouts for Arabic/Hebrew locales
### 7.1 RTL specifics
- Mirror padding for horizontal tokens; keep logical order (start/end not left/right).
- Ensure charts flip axis labels but maintain data orientation culturally (time flows left→right still by default; review if locale demands otherwise).

## 8. Usage guidelines
- Prefer system and semantic colors; avoid hard-coded hex in widgets
- Use spacing tokens for margins/paddings, not magic numbers
- Keep titles short; wrap and tooltips for long labels
- Limit concurrent accents; prioritize data color encodings over chrome
### 8.1 Anti-patterns
- Hard-coded hex values inside widgets.
- Multiple primary buttons adjacent; use hierarchy.
- Overuse of bright accents reducing data salience.

## 9. Implementation checklist
  - Planned additions for v1 generic components: InputText, NumericInput, Slider, Select, MultiSelectChip, DateRangePicker wrapper, Tooltip, Snackbar helper, Dialog, EmptyState, ChartLegend.
 - [ ] Contrast test script integrated (future)

Schema: tokens JSON structure is defined in `tokens.schema.json`.

## 10. Performance budgets
- Theme initialization: <50ms on mid-tier mobile.
- First chart render after data load: <500ms.
- Interaction response (filter apply → charts update): <250ms.
- Tooltip display latency: <100ms.
- Memory overhead for theme objects: <1MB retained.

## 11. Versioning & governance
- `design_system_version: 1` at launch.
- Changes follow: Proposal (PR) → Review (design + dev) → Merge → Increment minor version.
- Deprecation: mark token/component; maintain for 2 minor versions; remove in next major.
- Changelog maintained in `DESIGN_SYSTEM_CHANGELOG.md` (future).
  - High-contrast palette and adapter specs are part of versions ≥ 1.1.0.

## 12. Testing & validation
- Golden tests: components (Button, Input, Card, Tooltip, Snackbar, ChartLegend) light/dark.
- Contrast tests: programmatically compute luminance pairs (future tooling).
- Lint: forbid direct `Color(0xFF...)` outside token files.
- Snapshot tests for chart legends with long labels & truncation.
 - Scripts integrated: `tool/build_tokens.dart` generates `lib/generated/tokens.g.dart`; `tool/contrast_audit.dart` enforces ≥4.5:1 for key pairs in CI; test workflow runs both before analysis.
 - Expanded audit pairs include `focus-ring` vs `background` and `border` vs `surface`.

### 12.1 Contrast audit pairs (current)
Pairs checked (both modes): on-background/background, on-surface/surface, primary/600/background, accent/600/background, error/600/background. Threshold: ≥4.5:1; failing ratios break CI.

## 13. Examples (Dart snippets - pseudo)
```dart
// Accessing tokens
final colors = context.appTheme.colors;
Button(
  variant: ButtonVariant.primary,
  onPressed: save,
  child: Text('Save', style: context.appTheme.typography.button),
)

// Chart color assignment
Color categoricalColor(int index) {
  final seq = context.appTheme.chartTheme.categoricalSequence;
  return seq[index % seq.length];
}

// Spacing tokens
Padding(padding: EdgeInsets.all(context.appTheme.spacing.md), child: child);
```

## 14. Extending the system
- Adding a token: define in tokens file, update ThemeExtension, add to docs table.
- Adding a component: implement contract template, write golden tests (light/dark), update checklist.
- Adding chart type: create adapter referencing ChartTheme; update style matrix & legend behavior.
 - Plugin theming adapter: see `PLUGIN_THEMING_ADAPTER.md` to theme third-party chart libraries consistently.
 - Plugin token merge: tokens loader merges `plugin.<name>.colors` into namespaced color entries without overriding core keys.

## 15. Future placeholders
- Automated accessibility reporting.

---
References: `UI_V1.md` (screens/components), `ARCHITECTURE.md` (theming), `SRS.md` (accessibility), Flutter ThemeData.
