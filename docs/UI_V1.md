# UI/UX Specification — Datanet v1

This document defines the complete v1 UI flow, screens, navigation, key components, interactions, and edge cases. It targets Flutter implementation across desktop and mobile with feature parity.
Design tokens, component styling, and accessibility guidelines are defined in DESIGN_SYSTEM.md.

## 1. Navigation model
- Entry: Splash → Onboarding (first run only) → Home
- Primary nav: Tabbed on mobile, left sidebar on desktop
  - Tabs/Sections: Datasets, Explore, Saved, Export, Settings
- Dataset context is required for Explore/Saved/Export; select current dataset from header switcher.
 - Deep links (future): open directly into a saved search or chart detail; not required v1 but routes defined.
 - Routing pattern: Named routes with guarded middleware checking dataset selection.

## 2. Screens overview
1) Splash (stubbed)
- Shows app logo, brief loading; routes to Onboarding or Home.
 - Duration: minimal (≤1s); performs initial SQLite integrity check.
 - Error state: if DB path inaccessible, prompt user to reselect before proceeding.

2) Onboarding (first run) — stubbed
- Choose app language (locale autodetected with override)
- Choose default theme (light/dark/system)
- Set default database location (with change later option)
 - Skip option: user can accept defaults and proceed.
 - Validation: ensure writable directory; show disk space (approx) if available.
 - Accessibility: all controls focusable; large tap targets on mobile.

3) Home — Datasets
- Empty state: CTA to Import CSV
- List of datasets with: name, path, row/col counts, last opened
- Actions per dataset: Open, Rename, Duplicate, Delete
- Header: Import CSV, Quickstart sample dataset
 - Sorting: default by last opened desc; user can switch to name or size.
 - Search bar: filter datasets by name substring.
 - Duplicate flow: copies SQLite file and metadata tables; renames with suffix "(copy)".
 - Delete confirmation: shows dataset name and irreversible warning.
 - Error states: read-only file system (disable rename/delete with tooltip).

4) Import Wizard — stubbed UI only
- Step 1: Select CSV and SQLite destination path
- Step 2: Schema preview & type overrides (SQL-aligned types)
- Step 3: Import progress with stats computed incrementally
- Error handling: Bad rows dialog with options (fix+retry, skip all similar, skip individually, cancel)
- Completion: Go to Explore
 - Step 1 details: show recent folders; validate file extension; preview first 50 rows.
 - Step 2 details: show detected type + raw sample values; column actions (rename, exclude).
 - Step 3 details: progress bar (percent rows processed), counters (# bad rows, # skipped), incremental stats pane.
 - Performance note: batch size auto-tuned (e.g., 500 rows) to balance speed vs. UI responsiveness.
 - Bad rows dialog: table with row number, truncated contents, reason code; bulk action buttons.
 - Cancellation: if canceled mid-import, partial DB removed (prompt to keep for partial analysis? v1: remove).

5) Explore — Overview — stubbed (cards, global filter bar)
- Layout: responsive grid of cards
  - Data quality summary (row count, null rate, distinct counts for key columns)
  - Distribution cards for selected columns (hist/bar)
  - Correlation heatmap (on demand)
  - Time series spotlight if a time column exists
- Global filter bar: dataset picker, filter builder button, active filter chips, Clear All
- Saved search dropdown (apply/save/delete)
 - Card interactions: clicking a distribution card opens Chart detail with that column preselected.
 - Correlation heatmap: lazy loaded; shows spinner; cell click opens scatter of the pair.
 - Performance: virtualization not needed at v1 scale; ensure deferred loading of heavy chart components.
 - Empty states: if no columns selected for distribution preview, show hint to add columns.
 - Filter chips: display concise syntax; truncation with tooltip for long value lists.

6) Explore — Chart detail — stubbed UI only
- Chart types: Time series, Bar, Line, Pie, Scatter, Heatmap
- Controls (contextual):
  - Encodings: X, Y, Color/Group, Aggregation (sum/mean/median/count)
  - Time handling: column, timezone confirm; resampling follows zoom
  - Appearance: palette, dark mode toggle (inherits global), legend
  - Interactions: zoom/pan; brushing/selection; tooltips; cross-filter toggle
- Data panel: current filter summary, row count; export snapshot (PNG/PDF)
 - State management: local chart state merges with global filter state; unsaved changes persist until navigation away.
 - Validation: incompatible aggregation (e.g., median on text) disabled with tooltip.
 - Pie slice cap: auto-group logic preview before applying.
 - Scatter: selection via rectangular or lasso (v1 rectangle only); max point threshold before downsampling.
 - Heatmap: color scale legend; hover tooltip showing value + correlation coefficient.
 - Accessibility: high-contrast focus outlines; keyboard zoom (Ctrl/Cmd +/-) fallback.

7) Filter Builder — stubbed UI only
- Type-aware controls:
  - Categorical: multi-select chips/dropdown (IN/NOT IN)
  - Numeric: min/max sliders, BETWEEN, gt/gte/lt/lte; quick presets (top N, percentile)
  - Datetime: range picker with presets (last 7/30/90 days), timezone confirm
  - Text: contains/equals (LIKE/eq)
- Advanced (optional): inspect/edit DSL JSON (disabled by default)
- Actions: Apply, Save as (saved search), Cancel
- Validation: inline errors with guidance
- Reference: see FILTER_DSL.md for operator rules
 - UX: grouped predicates foldable; add AND/OR group buttons; duplicate predicate action.
 - Error surfacing: show badge count of invalid predicates; disable Apply until resolved.
 - Preview: row count estimate (SELECT COUNT(*)) before applying (async; can skip if expensive).

8) Saved Searches — pending
- List: name, created date, preview of predicates
- Actions: Apply, Rename, Delete, Duplicate
 - Sorting: alphabetical or last used.
 - Validation: if schema changed (column removed), show warning icon; allow edit to fix.
 - Duplicate: appends "(copy)" and opens rename inline.

9) Export — pending
- Export what: current chart or overview dashboard
- Format: PNG, PDF
- Metadata: toggle inclusion; granular checklist (filters, timestamps, version)
- Destination: file picker; remember last path
- Confirm: show preview thumbnail and size estimate
 - Dashboard export (overview): composite PDF page with card layout snapshot.
 - Resolution settings: default 2x; user can adjust (warn large sizes).
 - Error handling: disk write failure (permission/full) → retry or choose new path.

10) Settings — partial (high contrast toggle)
- General: language/locale, theme (light/dark/system), palette softness
- Data: default SQLite location, confirm on each import (toggle), time/date defaults
- Privacy: biometric verification toggle where supported
- About: version/build, licenses
 - Validation: changing DB default location prompts migration (v1: new datasets only use new path).
 - Privacy: if device does not support biometrics, show disabled control with explanation.
 - Advanced subsection (future placeholder): plugin management (hidden v1).

## 3. Cross-cutting components
- Dataset switcher: header component visible on Explore/Saved/Export; shows current dataset and quick switch list
- Global filter chips: visible summary with quick remove (“x”) per predicate
- Toasts/snackbars: progress, success, error notifications
- Dialogs: confirmation, error details (including bad row list)
 - Loading indicators: inline spinners for charts; skeleton placeholders for stats.
 - Error banners: top non-modal banner for recoverable issues (e.g., failed correlation compute) with retry.
 - Empty states library: standardized icon + message + CTA pattern.

## 4. Interaction flows
### 4.1 Import flow
1) User clicks Import CSV → chooses CSV and DB location
2) Schema preview (edit types) → Start import
3) Progress UI updates; bad rows dialog appears if encountered
4) Completion → Open in Explore (Overview)
 - Metrics captured: import duration, rows/sec (internal performance logging).

### 4.2 Filtering & cross-filtering
1) User brushes on a chart → selection becomes a predicate in global filter
2) All charts requery using the shared filter; counts/stats update
3) User opens Filter Builder to refine/add conditions → Apply
4) User saves the state as a Saved Search (stored as DSL JSON)
 - Undo (not in v1): user uses Clear All instead; saved searches act as manual restore points.

### 4.3 Time-series zoom and resample
1) User zooms into a time-series chart
2) Bucketing level changes (month→week→day→hour) according to zoom
3) Query Planner regenerates GROUP BY; chart updates smoothly
 - Debounce: zoom gestures aggregated (e.g., 150ms) before triggering new query to avoid flood.

### 4.4 Export
1) From any chart, click Export → choose PNG/PDF and metadata options
2) Confirm destination → render and save
 - Post-export: toast with Open File action (desktop) or Share (mobile).

## 5. Edge cases & empty states
- Empty dataset after filtering: show guidance and “Clear filters” shortcut
- No time column: hide time-series controls with hint to set datetime type
- Too many categories for pie: auto-group into “Other” (default 7 slices, configurable)
- Large selection: suggest downsampling for interactive charts; preserve accuracy in tooltips
 - Correlation heatmap no numeric pairs: show message “Not enough numeric columns.”
 - Filter yields < X rows (e.g., < 5): hide correlation heatmap (insufficient data) with explanation.
 - Failed PNG render: fallback to lower resolution; surface error.

## 6. Accessibility & theming
- Dark mode and soft color palette by default; strong contrast for labels and selected states
- Keyboard access on desktop: focus traversal, space/enter to select, ESC to cancel dialogs
- Locale-aware number/date formatting everywhere
 - Minimum hit area: 44px (mobile); chart points selection radius enlarged for accessibility mode.
 - High contrast mode (future) acknowledged; use semantic colors tokens for easy theming pivot.

## 7. Mobile vs desktop
- Mobile uses bottom tabs; chart controls in expandable sheets/drawers
- Desktop uses sidebar + inspector panels; more screen for side-by-side charts
 - Responsive breakpoints: <600px (compact), 600–1024px (medium), >1024px (wide). Adjust chart control layout.
 - Touch gestures: pinch zoom (time series), drag brush; desktop uses scroll + modifier keys.

## 8. Acceptance criteria (UI)
- A user can import CSV, override types, and complete import with progress and bad-row handling
- A user can apply filters via UI controls without writing text; cross-filtering updates all charts
- A user can save and re-apply a saved search
- A user can explore distributions and relationships using the v1 chart set
- A user can export PNG/PDF with optional metadata
- The app works offline and behaves consistently on desktop and mobile
 - Performance: first chart render ≤500ms after Explore Overview loads.
   (Stub phase: no real chart rendering yet.)
 - Accessibility: all interactive elements reachable via keyboard; focus order logical.
 - Error resilience: deliberate malformed CSV import leads to actionable bad rows dialog, not crash.

## 9. Diagrams
```mermaid
flowchart TD
  A[Home/Datasets] --> B[Import Wizard]
  B --> C[Explore Overview]
  C --> D[Chart Detail]
  C --> E[Filter Builder]
  E --> C
  D --> E
  C --> F[Saved Searches]
  D --> G[Export]
```

---
References: `FILTER_DSL.md` (filter grammar), `SRS.md` (requirements), `ARCHITECTURE.md` (flows, data model).

---
Implementation status summary (startup scaffolding):
- Routes active: /splash, /onboarding, /home, /import, /chart, /filters
- Shared AppScaffold added (app bar + optional global filter bar)
- Dataset & Explore screens use card/grid placeholders
- Import wizard, chart detail, filter builder stubs created; logic & persistence TODO
- Interaction tokens integrated in components (see DESIGN_SYSTEM.md update pending)
