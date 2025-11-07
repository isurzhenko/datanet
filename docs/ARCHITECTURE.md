# Architecture — Datanet (v1)

## 1. System context
Offline, single‑user app. Data imported from CSV is stored locally in SQLite. All analytics and visualization run on device. No server dependency.

## 2. Technology choice
- Selected: Flutter (Dart) for a single codebase across iOS/Android/macOS/Windows/Linux.
- Embedded DB: SQLite with Drift ORM (drift, sqlite3, sqlite3_flutter_libs).
- CSV & file I/O: csv (streaming), file_picker, path_provider.
- State/DI: flutter_riverpod (or Bloc).
- Models/serialization: freezed, json_serializable, build_runner.
- Charts & export: fl_chart (or Syncfusion Flutter Charts), printing (or syncfusion_flutter_pdf), RepaintBoundary for PNG.
- Intl/security: intl (locale-aware formats), local_auth (biometrics).
- Previously considered: .NET MAUI (C#), Electron/Tauri (JS/TS).

## 3. Component breakdown
- Import/ETL
	- CSV stream reader (chunked)
	- Type inference (sample-based with refinement)
	- Row validator (collects bad rows with reason codes)
	- SQLite writer (batched inserts within transactions)
- Storage & Metadata
	- SQLite via Drift ORM
	- Dataset registry and per-dataset schema overrides
	- Precomputed stats, histograms, and cached correlations
	- Saved filters (serialized predicates)
- Analytics
	- Stats calculators (count, distinct, min, max, mean, median, null rate)
	- Correlation engine (numeric: Pearson/Spearman; categorical associations TBD)
	- Time-series resampler (zoom-aware bucketing)
- Visualization & UX
	- Chart adapters (time series, bar, line, pie, scatter, heatmap)
	- Cross-filter controller (linked brushing/selection)
	- Theming, locale-aware formatting, dark mode
	- See DESIGN_SYSTEM.md for tokens, components, and chart style standards.
- Export
	- PNG (RepaintBoundary capture)
	- PDF (printing or Syncfusion PDF)
- Platform services
	- File pickers, biometrics, path & storage management
	- Packaging & update channels

See UI_V1.md for detailed screen flows, navigation, and component placement.

## 4. Data model (logical)
- datasets(id PK, name, path, created_at, updated_at)
- columns(id PK, dataset_id FK, name, sql_type, detected_type, user_type, is_time, tz, format)
- stats(id PK, dataset_id FK, column_id FK, count, distinct, min, max, mean, median, null_rate)
- histograms(id PK, dataset_id FK, column_id FK, bin_index, bin_start, bin_end, freq)
- correlations(id PK, dataset_id FK, col_a FK, col_b FK, method, value)
- filters(id PK, dataset_id FK, name, definition_json, created_at)
- settings(key PK, value)

Indexes & constraints (performance):
- columns: (dataset_id, name) UNIQUE
- stats: (dataset_id, column_id)
- histograms: (dataset_id, column_id, bin_index)
- correlations: (dataset_id, col_a, col_b, method) UNIQUE
- filters: (dataset_id, name) UNIQUE

### 4.1 Data model evolution (v1 → v26)
This outlines how the schema evolves across the 26 releases in the roadmap. Migrations are additive-first, backward compatible where feasible, and orchestrated via Drift migrations with a `schema_version` record.

General migration strategy
- Maintain a `schema_version` singleton row in `settings` (key: `schema_version`) in v1; move to a dedicated `schema_migrations(version INT, applied_at)` table when introduced below.
- Prefer additive columns/tables with NULL-safe defaults; backfill in background jobs for large data.
- Gate new features on presence of required columns/tables to allow rollbacks.

v1 — Baseline
- Tables: datasets, columns, stats, histograms, correlations, filters, settings (as listed above).
- Indexes as listed above.

v2 — Import & schema UX polish
- columns: add `source_name TEXT NULL` (original header) and `is_excluded INTEGER DEFAULT 0` (treated as boolean).
- filters: add `updated_at DATETIME NULL`.
- Migrations: backfill `source_name = name` for all columns.

v3 — Filter Builder + DSL foundation
- filters: add `definition_version INTEGER DEFAULT 1` to version the DSL payload; add index on `(dataset_id, updated_at)`.
- Optional: introduce `schema_migrations(version INT PRIMARY KEY, applied_at DATETIME)` and migrate `schema_version` from settings.

v4 — Overview & chart usability
- New table `dashboard_cards(id PK, dataset_id FK, kind TEXT, payload_json TEXT, sort_index INTEGER, created_at)` to store overview/pinned cards (e.g., distributions to render on Overview).
- Index on `dashboard_cards(dataset_id, sort_index)`.

v5 — Export UX and fidelity
- New table `exports(id PK, dataset_id FK, what TEXT, format TEXT, dest_path TEXT, bytes INTEGER, success INTEGER, created_at DATETIME)` for recent export history (optional; can be purged).
- Index on `exports(dataset_id, created_at DESC)`.

v6 — Performance hardening
- Index additions: common filter targets (dataset-specific) created on demand and recorded in `settings` (key: `indexes_created_json`).
- No table changes.

v7 — Accessibility baseline
- No schema changes.

v8 — Design system enforcement (incl. high-contrast)
- settings: add keys for theme preferences (`theme_mode`, `high_contrast_override`); no structural change.

v9 — Chart set refinements
- New table `column_prefs(id PK, dataset_id FK, column_id FK, hist_bins INTEGER NULL, format_overrides_json TEXT NULL, created_at)` for per-column visualization prefs.
- Unique index on `column_prefs(dataset_id, column_id)`.

v10 — Excel import (XLSX)
- New generic source registry: `sources(id PK, kind TEXT, label TEXT, config_json TEXT, created_at, updated_at)`.
- Import sessions: `imports(id PK, dataset_id FK, source_id FK, started_at, finished_at, status TEXT, stats_json TEXT)`.
- Source mapping: `source_columns(id PK, source_id FK, dataset_id FK, column_id FK, source_name TEXT, transform_json TEXT)`.
- Indexes: `imports(dataset_id, started_at DESC)`, `source_columns(dataset_id, column_id)`.

v11 — Google Sheets import (guided)
- sources: allow `kind='sheets'`; store export guidance metadata in `config_json`.
- No new tables.

v12 — SQL connectors I (SQLite, Postgres)
- sources: allow `kind in ('sqlite','postgres')`; extend `config_json` with DSN/credentials (stored locally).
- Optional `connection_profiles(id PK, label TEXT, source_id FK)` if multiple DSNs per label are needed.

v13 — SQL connectors II (MSSQL, MySQL)
- sources: allow `kind in ('mssql','mysql')`.
- No new tables.

v14 — Background jobs framework
- New `jobs(id PK, type TEXT, state TEXT, created_at, started_at, finished_at, payload_json TEXT, error_text TEXT)`.
- Index on `jobs(state, created_at DESC)`.

v15 — Advanced analytics I: Regression
- New `models(id PK, dataset_id FK, type TEXT, spec_json TEXT, created_at)`.
- New `model_metrics(id PK, model_id FK, name TEXT, value REAL)`.
- New `model_coefficients(id PK, model_id FK, feature TEXT, coefficient REAL, stderr REAL NULL, p_value REAL NULL)`.
- Indexes: `model_metrics(model_id)`, `model_coefficients(model_id)`.

v16 — Advanced analytics II: Clustering
- New `cluster_runs(id PK, dataset_id FK, algorithm TEXT, params_json TEXT, created_at)`.
- New `cluster_centroids(id PK, run_id FK, cluster_index INTEGER, centroid_json TEXT, count INTEGER)`.
- Note: per-row assignments are intentionally omitted in v1–v26 for portability; summaries only.

v17 — Advanced analytics III: Anomaly detection
- New `anomalies(id PK, dataset_id FK, column_id FK NULL, ts DATETIME NULL, row_ref TEXT NULL, score REAL, method TEXT, created_at)`.
- Index on `anomalies(dataset_id, created_at DESC)` and optionally `(dataset_id, ts)` for time-series anomalies.

v18 — Additional charts I (pair/parallel)
- No schema changes; leverage existing stats/histograms.

v19 — Time-series deepening (seasonality, forecasts)
- New `decompositions(id PK, dataset_id FK, column_id FK, method TEXT, components_json TEXT, created_at)`.
- New `forecasts(id PK, dataset_id FK, column_id FK, method TEXT, horizon INTEGER, values_json TEXT, created_at)`.
- Indexes: `decompositions(dataset_id, column_id)`, `forecasts(dataset_id, column_id)`.

v20 — Plugin system (analytics & charts)
- New `plugins(id PK, type TEXT, name TEXT, version TEXT, enabled INTEGER, manifest_json TEXT, settings_json TEXT, installed_at DATETIME)`.
- settings: add `plugins_registry_version` key.

v21 — Encryption at rest (optional)
- datasets: add `is_encrypted INTEGER DEFAULT 0`, `encryption_meta_json TEXT NULL`.
- settings: secure storage key references not stored in DB; only metadata.

v22 — GPU acceleration (optional)
- No schema changes.

v23 — Accessibility deep dive
- No schema changes; tests and docs only.

v24 — Collaboration & portability foundations (optional)
- New `bundles(id PK, dataset_id FK, kind TEXT, path TEXT, created_at)` to export/import saved searches and metadata bundles.

v25 — Cloud sync & remote sources (optional)
- New `sync_accounts(id PK, provider TEXT, email TEXT, created_at)`.
- New `sync_state(id PK, dataset_id FK, last_pushed_at, last_pulled_at, version TEXT)`.
- New `sync_queue(id PK, dataset_id FK, entity TEXT, entity_id TEXT, op TEXT, payload_json TEXT, queued_at)`.

v26 — Completeness & polish
- Finalize indexes based on telemetry (local only) and usage; add foreign key constraints where previously deferred.
- Add `CHECK` constraints for enums (method/type) where supported.
- Vacuum/analyze guidance and maintenance routines.

Backward/forward compatibility
- All new tables/columns use NULLable fields or sensible defaults.
- Feature flags in `settings` gate use of optional tables (encryption, GPU, cloud).
- Migrations are idempotent; re-runnable guard clauses prevent double-application.

## 5. Key flows (sequence summaries)
1) Import
- User picks CSV and DB location → stream rows; infer types from sample then refine; write to SQLite.
- Compute stats/histograms incrementally; show progress; collect bad rows; present resolution dialog.

2) Explore & cross‑filter
- App loads dataset → queries precomputed stats/hists → render charts.
- User applies filters on any chart → central filter state updates → WHERE clauses applied → all charts refresh.
- Users save current filter state as a named search (persisted to filters table).

3) Time series
- On date/time columns, apply user‑confirmed formats/timezone.
- Resample window derived from zoom level → aggregate in SQL (GROUP BY bucket) → update charts.

4) Export
- Snapshot current views → render PNG/PDF; optionally attach selected metadata.

### 5.1 State & data flow (Mermaid)
```mermaid
flowchart LR
	UI[Charts/Controls] -- selections --> CF[Cross-Filter Store]
	CF -- predicates --> QP[Query Planner]
	QP -- SQL WHERE --> DB[(SQLite)]
	DB --> Charts[Datasets/Series]
	Stats[Precomputed Stats/Hist] --> UI
```

## 6. Performance strategy
- Target: ~5k×50 datasets interactive in <5s post‑import.
- Use streaming import and batched SQLite inserts (transactions).
- Precompute stats & small histograms; lazy compute correlations (on demand or cached).
- Use isolates/worker threads for heavy calculations to keep UI responsive.
- Create covering indexes for frequent filters; parameterize queries; reuse prepared statements.
- Cache chart data for current filter state; invalidate on predicate change.
- Limit default data points for heavy charts (downsample for display, preserve accuracy in tooltips).

## 7. Cross‑filtering design
- Global filter store (Riverpod/Bloc). Each chart maps its selections to filter predicates.
- SQL queries composed with the global filter → consistent data slice across all charts.
- Saved searches: serialize current predicate set (JSON) and persist to filters table.
 - Filter language: see FILTER_DSL.md for the complete grammar, JSON schema, validation, and SQL translation.

## 8. Configuration & defaults
- Per‑dataset overrides for types, parsing, metrics, and chart options.
- Defaults stored centrally; overridable per dataset.

## 9. Time‑series resampling spec
- Users confirm time columns and timezone; default to system locale/timezone.
- Zoom-aware resampling buckets: year, quarter, month, week, day, hour, minute (thresholds tuned empirically).
- Aggregations: count, sum, mean, median (as applicable per column type).
- Implementation: compute bucket boundaries in Dart; push GROUP BY bucket to SQLite; index time columns.

## 10. Packaging & distribution
- Mobile: App Store / Google Play.
- Desktop: macOS notarized DMG/PKG, Windows MSI, Linux AppImage.
- Signing: Apple Developer ID (macOS), Microsoft code signing (Windows); CI pipeline signs artifacts.
- Versioning: semantic versioning; build metadata stored in settings table.

## 11. Security & privacy
- Local SQLite only; no network access required.
- Biometrics (local_auth) where available.
- Optional passcode gate (roadmap); no encryption at rest in v1.

## 12. Error handling
- Import: accumulate bad rows (row number, reason); present resolution options (fix+retry, skip similar, skip one, cancel); audit count of skipped rows.
- Visualization: show empty state with guidance if filters lead to zero rows; guard divisions by zero and NaN.
- Storage: wrap transactions; on failure, rollback and surface actionable message.

## 13. Extensibility hooks
- Analytics providers interface for plugging in new metrics (e.g., MI, partial correlations).
- Chart adapter interface to add new visualization types without touching core.
- Connector layer (post‑v1) for Excel/Sheets/SQL with a common import contract.

## 13.1 Code generalization to minimize per‑feature work

Principle: prefer declarative configs and registries over bespoke flows.

1) Layered + feature‑slice architecture
- Layers: Data (SQLite/Drift), Domain (use cases), Presentation (widgets/state).
- Feature slices (import, explore, export) own minimal presentation code; shared domain services handle logic.

2) Schema‑driven UI
- Use dataset schema/metadata to auto‑generate controls (type pickers, format inputs, filter widgets).
- Component library maps SQL types → default editors & renderers; overrides via config.

3) Chart adapter protocol
- Common interface: `ChartAdapter` with inputs (data frame, encodings, interactions) and outputs (Widget, selection events).
- Register adapters (time series, bar, line, pie, scatter, heatmap). New charts only implement the adapter, not the core.

4) Filter DSL and query planner
- Define a small predicate DSL (AND/OR, comparisons, IN, BETWEEN, LIKE, NULL checks).
- Query Planner translates DSL → Drift queries with prepared statements; same filters reused across all charts.

5) Aggregation/metric registry
- Register metrics (count, distinct, min, max, mean, median, correlation) with signatures and SQL snippets.
- UI references registry to render metric pickers; computation resolved via registry (SQL/compute) without new plumbing.

6) Action bus for cross‑chart events
- Unified event bus for selections, hover, zoom; charts publish/subscribe with a small contract.
- Enables linked brushing without custom per‑chart glue.

7) Code generation
- Drift codegen for DB; freezed/json_serializable for models; build_runner to maintain types automatically.
- Form/controls generation from JSON schema (for plugin UIs and dataset settings).

8) Theming and formatting tokens
- Centralized theme with semantic tokens (surface, emphasis, success/warn); locale formats via intl everywhere.

9) Testing harness
- Shared fixtures and golden tests per adapter; DSL unit tests verify planner output; scenario tests validate event bus.

Outcome: adding a new metric or chart is primarily a registry entry + one focused adapter/processor, not a full-stack change.

## 14. Extensions (concrete designs)

### 14.1 Connectors (Excel, Google Sheets, SQL DBs)
- Abstraction: `Importer` interface with methods: `probe(source)`, `schema(source)`, `streamRows(source)`, `close()`.
- Implementations:
	- Excel: read via platform library; map sheets to tables; types inferred then overridden by user.
	- Google Sheets: offline constraint → support Sheets export to CSV/XLSX with guided flow; native API connector optional later.
	- SQL DBs (MSSQL, Postgres, SQLite, MySQL): connection dialog → query preview → bulk fetch → write to local SQLite.
- Flow:
	1) User selects connector and source → importer probes and shows schema preview.
	2) User confirms types/transform rules → stream rows into local SQLite with progress.
	3) On conflicts/bad rows, same resolution options as CSV import.
- Schema mapping: maintain `source_columns` table to track origin names/types and transformations applied.

### 14.2 Background jobs (heavy analytics)
- Job model: `jobs(id, type, state[pending|running|done|failed|canceled], created_at, started_at, finished_at, payload_json, error_text)`.
- Runner: isolate-based worker pool; max N concurrent jobs to preserve UI responsiveness.
- API: enqueue(jobType, payload) → jobId; observe(jobId) stream; cancel(jobId).
- Use cases: correlation matrix computation, clustering runs, large export rendering.
- Persistence: write intermediate results to SQLite; resume/retry failed jobs with idempotent payloads.

### 14.3 Plugin system (analytics & visualizations)
- Plugin types: `analytics` (metrics/transforms) and `chart` (renderers/adapters).
- Contract:
	- Analytics plugin: `spec.json` (name, params schema, input shape, outputs), `lib` (Dart package or dynamic module via FFI in future).
	- Chart plugin: `spec.json` (encodings, interactions supported) + Flutter widget factory.
- Registration: scan `plugins/` folder; entries stored in `settings` table; enable/disable per dataset.
- Security: only local, user-installed plugins; no remote execution; sandbox via isolate boundaries.
 - Theming: chart plugins must implement the adapter defined in `PLUGIN_THEMING_ADAPTER.md` to integrate with tokens (light/dark/high-contrast).

### 14.4 Encryption at rest (optional)
- Approach: use SQLCipher-compatible build on platforms that support it; otherwise wrap DB file with OS-level encryption (FileProtection on iOS, Keychain+Secure Enclave for keys on macOS/iOS, DPAPI on Windows).
- Key management: derive per-dataset key from user passphrase; store key material in secure storage (Keychain/Keystore) when available; prompt on open.
- Performance: enable page cache; measure overhead; allow non-encrypted mode for performance-critical datasets.
- Migration: commands to encrypt/decrypt existing datasets with integrity verification.

### 14.5 GPU acceleration (optional)
- Scope: visualization (large scatter/heatmaps) and certain analytics (matrix ops for correlations/DR).
- Strategy: leverage Flutter Impeller/Skia GPU paths for rendering; for compute, add optional native plugin using Metal (iOS/macOS), Vulkan (Android/Linux), or DirectX (Windows) behind a feature flag.
- Fallback: CPU path remains default; GPU used when available and beneficial; results validated for numerical parity.
