# Software Requirements Specification (SRS) — Datanet (v1)

## 1. Overview
Datanet is a cross‑platform, offline‑first EDA application for PMs, analysts, and non‑technical stakeholders. It imports CSV files, auto‑detects SQL‑aligned types, stores data in a user‑selected SQLite file, and provides interactive charts with cross‑filtering to visualize distributions, correlations, and trends.

## 2. Personas
- Product Manager: validates hypotheses, compares cohorts, shares quick visuals.
- Analyst/Researcher: explores distributions, correlations, anomalies without coding.
- Non‑technical stakeholder: reviews summaries and exports.

## 3. Goals & Non‑goals
- Goals: fast EDA; under 5s to first interaction for ~5k×50 datasets; full desktop/mobile parity; offline operation.
- Non‑goals (v1): live DB connectivity; Excel/Sheets import; web app; complex ML pipelines.

## 4. Supported platforms
Windows, Linux, macOS, iOS, Android.

## 5. Data sources
- v1: CSV import
- Roadmap: Excel, Google Sheets, SQL (MSSQL, Postgres, SQLite, MySQL)

## 6. Functional requirements
6.1 Import & schema
- CSV import with streaming parser.
- User chooses SQLite storage path; app creates/opens DB.
- Type inference to SQL‑aligned types: INTEGER, REAL, TEXT, BOOLEAN, DATETIME/TIMESTAMP.
- User can override types per column; per‑dataset config persisted.
- Large import handling: progress indicator; collect bad rows; user options: fix+retry, skip all similar, skip individually, cancel.

6.2 Data profiling & stats
- Per‑column: count, distinct count, min, max, mean, median, null rate.
- Precompute lightweight histograms/quantiles to speed charts.

6.3 Visualization
- v1 charts: time series, bar, line, pie; plus scatter/heatmaps for relationships.
- Interactions: zoom/pan, tooltips, brushing, selection, filtering, cross‑filtering.
- Saveable filter states ("saved searches").
- Theming: soft palette, dark mode; locale‑aware number/date formatting.
- Pie: default 7 slices max (rest grouped as "Other"), configurable.

6.4 Relationships & correlations
- Pairwise correlations for numeric; associations for categorical where feasible.
- Correlation matrix and scatter/heatmap visualizations.

6.5 Time series
- User confirms date/time columns and timezone; local defaults proposed.
- Resampling adapts to zoom level.

6.6 Exports
- Export charts/summaries to PNG and PDF.
- Optional metadata inclusion; user selects which metadata items.

6.7 Configuration
- Per‑dataset settings for types, parsing rules, metrics, chart options.
- Sensible defaults with user override.

6.8 Filtering (DSL)
- All charts, stats, and exports must respect a shared filter predicate defined in a JSON-based DSL.
- Filters can be saved/restored per dataset as "saved searches".
- Full DSL specification: see FILTER_DSL.md.

## 7. Non‑functional requirements
- Performance: target <5s to first interaction after import for ~5k×50; UI at 60 FPS typical.
- Offline: fully functional without network.
- Portability: single codebase with desktop/mobile parity.
- Accessibility: dark mode; readable color palette; keyboard shortcuts on desktop (roadmap).

## 8. Architecture constraints
- Embedded SQLite as the source of truth.
- Cross‑platform UI framework: Flutter (Dart) is the selected stack.

Selected core packages (subject to change during implementation):
- Persistence: drift, sqlite3, sqlite3_flutter_libs
- CSV import: csv (streaming), file_picker, path_provider
- State/DI: flutter_riverpod (or Bloc)
- Models/serialization: freezed, json_serializable, build_runner
- Charts/exports: fl_chart (or Syncfusion Flutter Charts), printing (or syncfusion_flutter_pdf), RepaintBoundary for PNG
- Intl/security: intl (locale formats), local_auth (biometrics)

## 9. Error handling
- Import errors surfaced with actionable options (fix, skip, cancel).
- Chart errors fail gracefully with clear user messages.

## 10. Security & privacy
- Data stored locally in SQLite.
- Mobile biometric verification where available.
- No additional encryption in v1.

## 11. Distribution
- Mobile via App Store/Google Play; desktop via installers (macOS DMG/PKG, Windows MSI, Linux AppImage).

## 12. Acceptance criteria (high‑level)
- Can import a CSV (≥5k rows, ≤50 cols) and interact with charts in <5s post‑import.
- Auto‑detected types editable; persisted per dataset.
- Cross‑filtering works across charts; saved searches restorable.
- Exports produce PNG/PDF; metadata inclusion toggle works.
- Works offline on desktop and mobile with parity.

See also: UI_V1.md for screen-level flows and interactions.

## 13. Out of scope (v1)
- Database connectors; Excel/Sheets import; history/undo for filters; server/cloud features; encryption at rest.
