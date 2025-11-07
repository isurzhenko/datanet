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

## Continuous Integration
GitHub Actions workflows build artifacts for all supported platforms (see `.github/workflows/`).

Desktop workflow (`build-desktop.yml`) produces per-OS release bundles uploaded as artifacts:
- macOS: `app/build/macos/Build/Products/Release/datanet.app` (zipped by artifact uploader)
- Linux: `app/build/linux/x64/release/bundle/`
- Windows: `app/build/windows/runner/Release/`

Mobile workflow (`build-mobile.yml`) produces:
- Android APK: `app/build/app/outputs/flutter-apk/app-release.apk`
- Android App Bundle (Play Store): `app/build/app/outputs/bundle/release/app-release.aab`
- iOS (no codesign) raw build products: `app/build/ios/iphoneos/` (requires local signing for distribution)

Test workflow (`test.yml`) runs static analysis (`flutter analyze`) and the widget smoke tests.

High-contrast provider currently toggles a flag; a later step will branch theme colors (contrast ratios per `DESIGN_SYSTEM.md`).

### macOS artifacts & Gatekeeper
CI provides ad-hoc signed zip archives for both Intel (`macos-13`) and Apple Silicon (`macos-14`). After downloading:

1. Unzip the archive.
2. First launch may show a Gatekeeper warning (unidentified developer).
3. Right-click the app and choose "Open" to bypass once OR remove quarantine:

```bash
xattr -d com.apple.quarantine datanet.app
```

For distribution, replace ad-hoc signing with a Developer ID certificate and notarize/staple the app.
