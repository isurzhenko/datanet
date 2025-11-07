# Roadmap — Datanet

This roadmap splits delivery into 26 incremental releases. v1 is the MVP aligned to SPEC-V1. By v26, the app includes all functionality referenced across Architecture, UI, Filter DSL, and Design System, plus optional long‑term items (GPU, encryption, connectors, plugin system, collaboration/sync) behind flags where applicable.

Tip: Each release aims to be shippable within a small iteration, with measurable acceptance criteria mapped back to `SPEC-V1.md` and tests in `TESTING.md`.

## v1 — MVP (baseline)
- CSV import to user‑selected SQLite
- SQL‑aligned type detection with overrides
- Basic stats + lightweight histograms
- Charts: time series, bar, line, pie; scatter/heatmap for relationships
- Interactions: zoom/pan, tooltips, brushing, selection, filtering, cross‑filtering
- Saved searches (create/apply)
- Offline‑first; desktop/mobile parity; dark mode & soft palette; locale‑aware formatting
- Exports: PNG, PDF with optional metadata
- Performance: ≤5s to first interaction for ~5k×50

## v2 — Import & schema UX polish
- Schema preview improvements: sample values, rename/exclude columns
- Bad rows: bulk “skip similar” and fix+retry flow polish; cancel removes partial DB
- Persisted per‑dataset overrides verified across restarts
- Quickstart sample dataset for smoke/perf

## v3 — Filter Builder + DSL foundation
- Type‑aware Filter Builder UI (categorical, numeric, datetime, text)
- DSL validation + parameterized SQL translation; Clear All shortcut
- Saved searches: rename, duplicate, delete; restore round‑trip fidelity

## v4 — Explore overview & chart usability
- Overview cards (quality, distributions) with lazy loading
- Correlation heatmap on‑demand; scatter rectangular selection polish
- Legend overflow handling (scroll/collapse) and label truncation with tooltips

## v5 — Export UX and fidelity
- Export preview thumbnail and file size estimate
- DPI/resolution controls (default 2×) with warnings for large sizes
- Desktop: Open File; Mobile: Share intents

## v6 — Performance hardening
- Prepared statements + covering indexes for frequent filters
- Chart data caching per active predicate; invalidation on change
- Harness: measure first render, refresh latency, tooltip latency; add budgets to CI

## v7 — Accessibility baseline
- Keyboard traversal and activation on desktop; ESC to dismiss dialogs
- Focus ring visibility; min hit targets (≥44px mobile)
- Screen reader semantics for controls and key chart elements

## v8 — Design system enforcement
- Tokenized theming in app (no hard‑coded colors); ThemeExtension wiring
- High‑contrast mode enabled (toggle follows OS; in‑app override)
- Golden tests for light/dark/high‑contrast; token schema validation in CI

## v9 — Chart set refinements
- Distribution cards: configurable bins; summary stats overlay
- Pie “Other” grouping customization; legend toggles persist per chart
- Chart tooltip polish (units, precision, filter summary)

## v10 — Excel import (XLSX)
- Importer for Excel workbooks; sheet selection and schema mapping
- Large file streaming where possible; error surfacing consistent with CSV

## v11 — Google Sheets import (offline‑friendly)
- Guided flow to export Sheets → CSV/XLSX and import
- Optional direct API connector gated (offline‑first preserved by default)

## v12 — SQL connectors I (SQLite, Postgres)
- Connection dialog, query preview, bulk fetch → local SQLite
- Type mapping and pagination; basic retry on transient failures

## v13 — SQL connectors II (MSSQL, MySQL)
- Drivers and mapping; transaction‑aware import; batching & progress reporting
- Saved connection profiles (local only)

## v14 — Background jobs framework
- Jobs table and isolate runner; enqueue/observe/cancel API
- Correlation matrix compute as a job; progress UI and persistence

## v15 — Advanced analytics I: Regression
- Linear regression UX: select target/predictors, fit metrics, residual plots
- Export model summary as part of report

## v16 — Advanced analytics II: Clustering
- K‑means clustering; choose k; elbow method aid
- Cohort labeling; selection → filter integration

## v17 — Advanced analytics III: Anomaly detection
- Simple z‑score and rolling window outlier detection (time series)
- Highlight anomalies on charts; export anomaly list

## v18 — Additional charts I
- Pair plots and parallel coordinates
- Performance guards for dense visuals; downsampling strategies

## v19 — Time‑series deepening
- Seasonality/decomposition views; baseline forecasts (ETS/naive) with confidence bands
- Timezone inspector; per‑series resampling overrides

## v20 — Plugin system (analytics & charts)
- Plugin registry and loading; enable/disable per dataset
- Chart/analytics plugin contracts; UI for minimal plugin management
- Theming: enforce Plugin Theming Adapter for third‑party charts

## v21 — Encryption at rest (optional)
- SQLCipher (where supported) or OS‑level encryption integration
- Passcode gate; secure key storage; migration tools
- Performance toggle and guidance documentation

## v22 — GPU acceleration (optional)
- GPU‑assisted rendering for heavy scatter/heatmaps; feature flag
- Parity tests and fallbacks; measure gains and numerical parity

## v23 — Accessibility deep dive
- High‑contrast certification checks and automated contrast tests in CI
- Screen reader narration improvements for charts; desktop shortcuts guide

## v24 — Collaboration & portability foundations (optional)
- Export/import of saved searches and dataset metadata bundles
- Plugin sandboxing hardening; security review checklist

## v25 — Cloud sync & remote sources (optional)
- Opt‑in account and encrypted sync of settings/saved searches
- Remote data sources connectors patterns prepared (read‑only)

## v26 — Completeness & polish
- All referenced functionality delivered and stabilized: connectors, advanced analytics, plugin system, background jobs, encryption, GPU (flags), high‑contrast, additional charts
- Packaging across platforms; store submissions; telemetry opt‑in; docs & governance complete
- CI quality gates locked (goldens, DSL, tokens schema, performance budgets)

---
Notes
- Optional features (encryption, GPU, cloud sync) ship behind flags and remain fully offline‑capable by default.
- Each release should update `SPEC-V1.md`/successor specs and `TESTING.md` matrices to ensure traceable acceptance.
