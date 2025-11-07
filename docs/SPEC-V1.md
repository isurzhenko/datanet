# v1 Specification & Acceptance Checklist — Datanet

This document defines the concrete, testable acceptance criteria for v1 and ties them to the Architecture, UI/UX, Filter DSL, and Design System. It is the single source for “green or not” at release time.

## 1. Functional acceptance
1. Import CSV to user-selected SQLite file
   - A1.1 User can choose CSV file and destination SQLite path (UI_V1 §4: Import Wizard).
   - A1.2 Import runs with progress (% rows processed) and incremental stats visible.
   - A1.3 Bad rows dialog lists row number, truncated contents, and reason codes with actions: fix+retry, skip all similar, skip one, cancel (Architecture §12; UI_V1 §4 & Dialogs).
   - A1.4 On cancel, partial DB is removed (per UI_V1), with confirmation.
2. Auto-detect SQL-aligned types (INTEGER, REAL, TEXT, BOOLEAN, DATETIME/TIMESTAMP)
   - A2.1 Type inference shown in schema preview with sample values; user can override per column (SRS §6.1; UI_V1 §4 Step 2).
   - A2.2 Overrides persist per dataset and survive app restarts.
3. Data profiling & stats
   - A3.1 Per-column: count, distinct, min, max, mean, median, null rate available post-import (SRS §6.2; Architecture §3/§4).
   - A3.2 Lightweight histograms/quantiles precomputed to accelerate charts.
4. Visualizations
   - A4.1 Supported charts: time series, bar, line, pie; scatter/heatmap for relationships (SRS §6.3; UI_V1 §6).
   - A4.2 Interactions: zoom/pan, tooltips, brushing, selection, filtering, cross-filtering are available for applicable charts (UI_V1 §6).
   - A4.3 Pie charts cap at 7 slices by default with automatic “Other” grouping; cap is configurable (UI_V1 §6, §5).
   - A4.4 Legends collapse when items > 8; long labels truncate with tooltip (Design System §4; UI_V1 §6).
   - A4.5 Heatmap shows diverging legend with min/mid/max labels; scatter supports rectangular selection (UI_V1 §6).
5. Filtering (shared across app)
   - A5.1 Cross-filtering applies a single global predicate to all charts and stats (Architecture §7; UI_V1 §4.2).
   - A5.2 Saved searches: create, rename, duplicate, delete, apply; persisted per dataset (UI_V1 §8).
   - A5.3 Filter Builder provides type-aware controls and validates inputs; Apply is disabled on invalid predicates (UI_V1 §7; FILTER_DSL.md).
6. Time series handling
   - A6.1 User confirms datetime columns and timezone (default to system); resampling adapts to zoom (Architecture §9; UI_V1 §6 Time handling, §4.3).
   - A6.2 Query planner pushes GROUP BY bucket to SQLite; thresholds for bucket changes are respected.
7. Exports
   - A7.1 Export current chart or overview dashboard to PNG/PDF with a preview thumbnail (UI_V1 §9).
   - A7.2 Optional metadata inclusion with granular selection (filters, timestamps, version) (SRS §6.6; UI_V1 §9).
   - A7.3 On desktop, a post-export toast offers Open File; on mobile, Share (UI_V1 §4.4).
8. Offline operation & platform parity
   - A8.1 App functions entirely offline; no network required (SRS §7 Offline).
   - A8.2 Full feature parity mobile/desktop with respective navigation patterns (UI_V1 §1, §7).

## 2. Filtering & DSL acceptance
- D1. The active filter is represented as JSON compliant with FILTER_DSL.md (operators: eq, ne, lt, lte, gt, gte, between, in, not_in, like, is_null, not_null; AND/OR groups; versioned payload).
- D2. The filter is validated against the DSL rules before execution; errors are surfaced inline in the Filter Builder.
- D3. Translation to SQL uses parameterized queries (no string interpolation) to prevent injection; null semantics are correct.
- D4. Saved searches store the serialized DSL verbatim and restore equivalent predicates across sessions.

## 3. Theming & accessibility acceptance
- T1. All UI components and built-in charts use semantic tokens; no hard-coded hex values in widgets (Design System §2, §8.1 Anti-patterns).
- T2. Light and dark modes are fully supported; visuals match Design System token tables.
- T3. High-contrast mode is supported: increased focus ring thickness, elevated contrast for text/borders/surfaces, chart gridlines/labels adjusted (Design System §2.1.4). Toggle follows OS setting with in-app override.
- T4. Keyboard accessibility on desktop: focus traversal, Esc to dismiss dialogs, space/enter activation; focus ring contrast ≥ 3:1 (Design System §5).
- T5. Hit targets meet minimum sizes (≥44px on mobile) and tooltips are legible (min 12px) (Design System §5).
- T6. Locale-aware number/date formatting is applied consistently (UI_V1 §6; SRS §7).
- T7. If any third-party chart libraries are used, they must be themed via the Plugin Theming Adapter (PLUGIN_THEMING_ADAPTER.md) to align with tokens, including high-contrast behavior.

## 4. Performance acceptance
- P1. Time to first interaction after import completes: ≤ 5 seconds for ~5k×50 datasets (SRS §7; Architecture §6).
- P2. First chart render after Explore Overview loads: ≤ 500ms.
- P3. Chart refresh after filter apply (data slice change): ≤ 250ms.
- P4. Tooltip display latency: ≤ 100ms.
- P5. Zoom interactions are debounced (~150ms) to avoid query floods (UI_V1 §4.3; Architecture §6).

## 5. Error handling & resilience acceptance
- E1. Import failures present actionable options (fix+retry, skip all similar, skip one, cancel) with accurate counts (Architecture §12; UI_V1 §4).
- E2. Empty or zero-result states show guidance and a Clear Filters shortcut (UI_V1 §5).
- E3. Charts guard against divide-by-zero/NaN values and surface friendly messages instead of crashes (Architecture §12).
- E4. Export failures (e.g., disk full) present retry/new path options; PNG fallback to lower resolution is offered (UI_V1 §5, §9).
- E5. Correlation heatmap handles “not enough numeric pairs” with a clear message (UI_V1 §5).

## 6. Test scenarios (expanded)
- Import
  - Valid CSV; malformed CSV with bad rows; large CSV (~5k×50); cancel mid-import.
  - Schema preview overrides; persistence of overrides.
- Filtering & DSL
  - Build predicates with UI controls for each type; validation errors; SQL translation parity tests; saved search round-trip.
- Cross-filtering responsiveness
  - Apply filters via brushing and Filter Builder; verify all charts update within budget; Clear All works.
- Time series
  - Zoom-resample thresholds; timezone confirmation flow; aggregation correctness per bucket.
- Visualizations
  - Pie slice cap and “Other” grouping; legend truncation/tooltip; heatmap legend; scatter selection.
- Exports
  - PNG/PDF correctness; metadata on/off; desktop Open File vs mobile Share.
- Theming & accessibility
  - Golden tests for components and charts in light/dark/high-contrast; keyboard navigation; focus ring contrast checks; min hit areas.
- Performance harness
  - Measure P1–P4 thresholds on target hardware; capture metrics in CI artifacts.

## 7. Deliverables for v1
- Distro builds for Windows, macOS, Linux, iOS, Android.
- User guide covering import, filtering, saved searches, and exports.
- Quickstart dataset for demo and performance verification.
- Design System artifacts:
  - `docs/DESIGN_SYSTEM.md`, `docs/DESIGN_SYSTEM_CHANGELOG.md`.
  - Tokens: `docs/tokens.schema.json` and an example `docs/tokens.example.json`; implemented theme validates against the schema.
- Testing assets:
  - Golden tests (components, charts) for light/dark/high-contrast.
  - DSL unit tests (validation + SQL translation) and cross-filter integration tests.
  - Performance harness capturing budgets (P1–P4).

---
References: `FILTER_DSL.md` (filter grammar), `SRS.md` (requirements), `ARCHITECTURE.md` (flows, data model), `UI_V1.md` (screens/interactions), `DESIGN_SYSTEM.md` (tokens, contrast), `PLUGIN_THEMING_ADAPTER.md` (plugin chart theming).
