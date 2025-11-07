# Datanet app (stub)

Minimal Flutter application scaffold to serve as a starting point.

## What’s included
- MaterialApp with light/dark themes
- Placeholder home screen
- Lints setup
 - Responsive navigation (NavigationBar / NavigationRail)
 - Token loader (`assets/tokens.json`) wired into ThemeExtensions (spacing, typography, chart)
 - Riverpod providers scaffold (high contrast toggle)

## Next steps
- Wire design tokens (from `docs/tokens.schema.json`) into a proper theme
- Add navigation skeleton (tabs/sidebar per UI_V1)
- Implement CSV → SQLite pipeline and basic screens
 - Expand tokens mapping (background/surface/on-* colors → ColorScheme)
 - High contrast variant theme adjustments (focus ring, elevated borders)
 - Add Drift database layer and initial tables
 - Build Filter DSL parser & tests

## Optional: make platforms
## High contrast mode (stub)
Toggle in Settings screen. Currently only flips a provider flag; future work will branch theme values (see `DESIGN_SYSTEM.md`).

If you don’t see android/ios/macos/windows/linux/web folders, create them locally:

```
flutter create .
```

Then run the app from this `app` directory in your desired platform.
