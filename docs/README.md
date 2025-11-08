## Datanet — Explore Relationships in Your Tabular Data

Datanet is a lightweight, cross‑platform application (Windows, Linux, macOS, iOS, Android) for quickly exploring tabular datasets and visualizing how columns relate to each other. It’s designed for product managers, analysts, and non‑technical stakeholders who need fast exploratory data analysis (EDA) without code. Datanet surfaces trends and anomalies by combining automatic schema detection aligned to common SQL data types, interactive charting, correlation/spread analysis, and optional advanced analytics (e.g., regression, clustering, and anomaly detection).

### What it does
- Ingests tabular data from common sources (e.g., CSV, TSV, spreadsheets, parquet).
- Imports datasets into an embedded SQLite database for fast, offline processing. Users choose where the SQLite file is stored.
- Automatically detects columns and their data types (aligned to typical SQL types: INTEGER, REAL, TEXT, BOOLEAN, DATETIME/TIMESTAMP), with an option for users to override or refine the detected schema.
- Computes core descriptive statistics per column: min, max, mean (avg), median, count, and null/missing rates.
- Evaluates relationships and correlations between columns (e.g., Pearson/Spearman for numeric, associations for categorical), including pairwise matrices and targeted comparisons.
- Presents results through interactive visualizations prioritized for v1: time series, bar, line, and pie charts; plus distributions and scatter/heatmaps where relevant. All core interactions are supported: zoom/pan, tooltips, brushing, selection, filtering, and cross‑filtering across charts. Users can save filter states (saved searches) for reuse; no filter history/undo is kept.
- Supports grouping and segmenting by one or more categorical columns to compare distributions and relationships across cohorts.
- Provides optional advanced analytics beyond v1 focus: regression, clustering, and anomaly detection.
- Handles date/time data based on user‑confirmed formats and timezone preferences. Local system date/time settings are proposed by default; time‑series resampling adapts to the current zoom level.

### Why it’s useful
- Quickly understand the shape and quality of your data.
- Visualize relationships between columns and/or groups of columns to spot patterns.
- Identify anomalies, drifts, or outliers that may affect downstream modeling or decisions.
- Work entirely offline on desktop and mobile with data stored locally in SQLite.
- Accelerate exploratory data analysis without writing code, on desktop or mobile.

### Typical workflow
1. Load your dataset and review/adjust the detected schema (column types and parsing rules).
2. Choose where to store the local SQLite file and import data (v1: CSV; roadmap: Excel, Google Sheets, SQL sources like MSSQL, Postgres, SQLite, MySQL). During large imports, progress is shown; any bad rows are reported with options to fix and retry, skip individually or in bulk, or cancel the import.
3. Inspect basic statistics and data quality indicators (missing values, distinct counts).
4. Explore distributions and relationships with charts (v1: time series, bar, line, pie; plus scatter/heatmaps for correlations).
5. Slice by categories or time windows to compare cohorts and uncover trends; save useful filter states for quick reuse.
6. Optionally apply advanced analytics (regression, clustering, anomaly detection) for deeper insights.
7. Export or share visual summaries and reports as needed.

### Key features at a glance
- Auto-detected schema with manual overrides
- Descriptive stats: min, max, mean, median, count, null rate
- Correlation and association analysis across columns; correlation matrices and pairwise comparisons
- Interactive charts (v1 focus): time series, bar, line, pie; plus scatter/heatmaps for relationships; with zoom/pan, tooltips, brushing, selection, filtering, and cross‑filtering
- Grouping/segmentation for cohort comparisons
- Advanced analytics (beyond v1 focus): regression, clustering, anomaly detection
- Offline-first architecture with embedded SQLite; user controls database storage location
- Cross‑platform: Windows, Linux, macOS, iOS, Android with feature parity
- Theming and formatting: soft color palette, dark mode, and locale‑aware number/date formatting
- Pie chart readability: default cap of 7 slices with automatic grouping into “Other” (configurable)

### Supported platforms
- Windows
- Linux
- macOS (Mac OS X)
- iOS
- Android

If you have specific data sources, chart types, or analytical methods you’d like supported next (Excel, Google Sheets, MSSQL/Postgres/SQLite/MySQL connectors), open an issue or contribute a feature request.

### Architecture and data handling
- Offline-first: No server or web dependency; all computation happens on-device.
- Embedded database: All imported data is stored in a user-selected SQLite file for performance and portability.
- SQL-aligned types: Auto-detection targets common SQL types (INTEGER, REAL, TEXT, BOOLEAN, DATETIME/TIMESTAMP) with manual overrides.
- Import behavior: For large files, import runs in a single pass with a progress indicator. Rows that fail validation are collected and presented to the user with options to fix and retry, skip all similar rows, skip individually, or cancel the import.
- Date/time handling: No fixed expected format; propose local system settings by default and let users confirm formats and timezone. Time‑series resampling aligns to the active zoom level in charts.

### Configuration and defaults
- Per‑dataset configuration: Users can tailor settings (types, parsing rules, metrics, chart options) for each dataset.
- Sensible defaults are provided for metrics, charts, and interactions; all defaults can be overridden.

### v1 scope
- Import from CSV
- Auto-detect fields and types
- View distributions of data
- See correlation and spread between all pairs of fields
- Interactive charts: time series, bar, line, pie (with zoom/pan, tooltips, brushing, selection, cross‑filtering)
- Full feature parity across desktop and mobile
- Saveable filter states (saved searches)
- Exports: PNG and PDF, with optional, granular metadata inclusion
- Theming: soft palette, dark mode, locale-aware formats

### Roadmap (post‑v1)
- Import from Excel, Google Sheets
- Connect to SQL sources: MSSQL, Postgres, SQLite, MySQL
- Advanced analytics UX for regression, clustering, anomaly detection
- Additional visualizations (pair plots, parallel coordinates, violin/ridge plots)

### Performance targets
- Typical datasets: up to ~50 columns and ~5,000 rows
- Target: under 5 seconds to first interaction with results after import completes

### Exports and reporting
- Export charts and summaries to PNG and PDF
- Optional metadata inclusion (filters, timestamps, versions); users can select exactly which metadata to include

### Security and access
- No special security requirements beyond platform defaults
- Mobile biometric verification supported where technically available

### Distribution and updates
- Mobile apps distributed via Apple App Store and Google Play
- Desktop installers: macOS (notarized DMG/PKG), Windows (MSI), Linux (AppImage)
- Future: distribution via desktop app stores where applicable

### Further reading
- Software Requirements Specification: SRS.md
- Architecture overview: ARCHITECTURE.md
- v1 Specification & Acceptance: SPEC-V1.md
- Testing strategy: TESTING.md
- Roadmap: ROADMAP.md
 - Filter DSL Specification: FILTER_DSL.md
 - UI/UX Specification (v1): UI_V1.md
 - Design System: DESIGN_SYSTEM.md
 - CI Workflows: see `.github/workflows/` for build & test automation (desktop, mobile, analysis)

### Tech stack (selected)
- Flutter (Dart) single codebase for iOS, Android, macOS, Windows, Linux
- Embedded SQLite with Drift ORM
- See ARCHITECTURE.md for package details and design

### v1 Dependency Rationale (App Layer)
| Category | Package | Purpose |
|----------|---------|---------|
| State mgmt | flutter_riverpod | Lightweight reactive providers for settings & future data contexts |
| Database | drift + sqlite3_flutter_libs | Typed SQLite access, code generation, native bundles |
| Paths | path_provider + path | Cross-platform filesystem locations & path utilities |
| Import | file_picker + csv | User file selection & CSV parsing for Import Wizard |
| Charts | fl_chart | Initial chart rendering (wrapped later with adapter for pluggability) |
| Export | screenshot + pdf + printing | Capture widgets to images, generate/export PDF, print integration |
| Codegen | build_runner + drift_dev + json_serializable | Generate drift database, potential models, and JSON helpers |
| Utils | collection | Common iterable helpers (grouping, equality) |

Future (roadmap) additions: data connectors (Postgres, MSSQL), advanced analytics libs, plugin theming adapters.

### SQLite Integration (v1 specifics)
The embedded database is SQLite, accessed via Drift for typed queries and migrations.

Key implementation points:
- Connection: LazyDatabase opened in application documents directory (`datanet.db`).
- Pragmas (applied before open):
	- `PRAGMA foreign_keys = ON` ensures referential integrity between tables (e.g., dataset columns/rows).
	- `PRAGMA journal_mode = WAL` improves write concurrency and read performance for interactive charts.
	- `PRAGMA synchronous = NORMAL` balances durability vs. speed for typical analytical workloads.
- Schema version: `schemaVersion = 3` with additive migrations. Upgrades create new tables and indexes idempotently.
- Indexes: dataset-level lookups accelerated via `idx_dataset_columns_dataset_id` and `idx_dataset_rows_dataset_id`.
- Import pipeline: CSV import runs inside a single transaction; columns and rows are batched for speed and atomicity.
	- Delimiter handling: Wizard supports comma/semicolon/tab/pipe or auto‑detects the delimiter during preview/import.
	- Schema overrides: Users can override inferred column types in the preview before importing; overrides are stored in column metadata.
	- Streaming import: Large files are processed in chunks with determinate progress and cancel support; invalid rows are skipped and surfaced as error entries for review.
- Data model (v1 minimal):
	- `datasets` basic metadata (name, path, rows, cols).
	- `dataset_columns` inferred type & ordering.
	- `dataset_rows` raw JSON per row for flexible evolution (future: normalized stats/correlation tables).
- Testing: Use `AppDatabase.memory()` (in‑memory DB) for fast, plugin‑free tests; wrap multi-table operations in transactions to mirror production behavior.
- Future evolution: Additional tables for stats, histograms, correlations, filters align with ROADMAP and ARCHITECTURE docs.

Operational guidance:
- Run `VACUUM` and `ANALYZE` sparingly (e.g., after large imports) for size and plan optimization.
- Prefer batched inserts (Drift `batch`) inside transactions for predictable performance.
- Avoid multiple open instances of `AppDatabase` sharing the same file path to prevent race conditions.


