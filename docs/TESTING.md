# Testing Strategy — Datanet (v1)

This testing strategy operationalizes SPEC-V1 acceptance criteria using unit, integration, golden/UI, performance, and accessibility tests. It aligns with Architecture, UI/UX, Filter DSL, and the Design System.

References: `SPEC-V1.md`, `ARCHITECTURE.md`, `UI_V1.md`, `FILTER_DSL.md`, `DESIGN_SYSTEM.md`, `PLUGIN_THEMING_ADAPTER.md`.

## 1) Test levels & scope
- Unit
   - CSV parsing, type inference; stats calculators; histogram/quantile bins
   - Query planner & SQL builders (FROM + WHERE + GROUP BY from DSL)
   - Time bucket calculations and resampling thresholds
   - Chart adapters (data mapping and interaction event streams)
- Integration
   - CSV → SQLite pipeline (streamed import, transactions, bad-row capture)
   - Cross-filtering state → parameterized SQL WHERE; consistent data slice across charts
   - Export rendering (PNG/PDF) including metadata pipeline
   - Saved searches: serialize/restore DSL across sessions
- UI/Golden
   - Component library (Buttons, Inputs, Cards, Tooltip, Snackbar, ChartLegend)
   - Chart snapshots (light/dark/high-contrast), legend overflow/truncation, tooltips
   - Interaction flows (import wizard, filter builder, export)
- Performance
   - Import time, time to first interaction, first chart render, chart refresh latency, tooltip latency
   - Zoom debounce prevents query flood
- Accessibility
   - Keyboard traversal and activation on desktop; focus ring visibility/contrast
   - Hit-target size; semantics labels on interactive/chart elements
   - High-contrast mode visuals and behavior

## 2) Matrix mapped to SPEC-V1
Use SPEC identifiers to trace tests to acceptance criteria.

- A1 (Import): unit (parser), integration (streamed import), UI flow, error dialogs
- A2 (Type detection/overrides): unit (inference), UI (schema preview), integration (persisted per dataset)
- A3 (Stats): unit (calculators), integration (precompute), UI (overview cards)
- A4 (Visualizations & interactions): chart adapter unit tests; golden (light/dark/high-contrast); interaction tests
- A5 (Filtering): DSL unit (validation + SQL), integration (cross-filter), UI (Filter Builder + saved searches)
- A6 (Time series): unit (bucket calc), integration (GROUP BY), UI (zoom→resample)
- A7 (Exports): integration (render), UI (preview, metadata), file assertions
- A8 (Offline/parity): integration (no network), UI (mobile/desktop navigation parity)

Performance & responsiveness
- P1: first interaction ≤ 5s post-import
- P2: first chart render ≤ 500ms
- P3: chart refresh ≤ 250ms after filter apply
- P4: tooltip latency ≤ 100ms

Theming & accessibility
- T1–T7: token usage, modes, high-contrast, keyboard, hit targets, locale, plugin theming adapter compliance

Error handling & resilience
- E1–E5: bad rows; empty states; numeric guards; export failures; insufficient numeric pairs for correlation

## 3) Filter DSL tests (per `FILTER_DSL.md`)
- Validation
   - Accept valid operators (eq, ne, lt, lte, gt, gte, between, in, not_in, like, is_null, not_null) and AND/OR groups
   - Reject malformed payloads (unknown operator, wrong type arity, invalid column names)
   - Version field presence and migration behavior (if version mismatch)
- Translation
   - Parameterized SQL generation (no string interpolation)
   - Null semantics (IS NULL/IS NOT NULL) and LIKE escaping
   - BETWEEN inclusive bounds; IN lists with >100 values handled correctly
- Round-trip
   - Serialize → store → restore → equivalence of effective predicate

## 4) Design System & theming tests (per `DESIGN_SYSTEM.md`)
- Golden tests for components/charts in light, dark, and high-contrast
- No hard-coded colors: lint rule and static checks; token lookups only
- Contrast checks
   - Body/caption/tooltip text meet WCAG AA (4.5:1/3:1 as applicable)
   - Focus ring contrast ≥3:1 and thickness per mode (2px base, 3px high-contrast)
- High-contrast behavior
   - Semantic token adjustments applied (surfaces, borders, text)
   - Chart gridline opacity and label contrast elevated
- Token schema validation
   - Validate tokens JSONs against `docs/tokens.schema.json` (include `docs/tokens.example.json`) in CI

## 5) Plugin Theming Adapter tests (per `PLUGIN_THEMING_ADAPTER.md`)
- Adapter resolution
   - Palette/typography/layout/motion/a11y objects resolve for light/dark/high-contrast
   - onThemeModeChanged triggers recomputation without leaks
- Golden tests
   - Plugin chart legend, axes, tooltip styled to tokens across modes
- Contrast and accessibility
   - Axis/legend/tooltip text ≥4.5:1; focus outline thickness per mode
- Fallbacks
   - Categorical overflow wraps with pattern overlay; gradient interpolation correctness

## 6) UI flows & interaction tests (per `UI_V1.md`)
- Import Wizard: step navigation, schema overrides, progress/bad rows dialog
- Explore Overview: cards render with deferred heavy components; empty states
- Chart Detail: encoding controls, resampling with zoom, cross-filter toggle
- Filter Builder: type-aware editors, grouped predicates, validation, Apply disabled on errors
- Saved Searches: create/apply/rename/duplicate/delete; schema change warnings
- Export: PNG/PDF with metadata selection; preview thumbnail; failure retries

## 7) Performance harness
- Datasets
   - Synthetic generator producing ~5k×50 datasets with controllable distributions/null rates
   - Quickstart sample dataset for repeatable baselines
- Metrics
   - Import duration, rows/sec; time to first interaction; first chart render time; filter→refresh latency; tooltip latency
   - Zoom debounce effectiveness (event count vs query count)
- Methodology
   - Run on representative desktop and mobile profiles; warm and cold runs
   - Record 3 iterations; report median and p90; flag regressions >10%
- Budgets
   - Enforce P1–P4 thresholds; fail CI on consistent violations (allow flaky buffer once with retry)

## 8) Accessibility test plan
- Keyboard navigation on desktop: tab order, Enter/Space actions, Esc dismiss
- Screen reader semantics labels on interactive/chart elements
- Hit-target sizes ≥44px on mobile; selection radius for chart points increased in accessibility mode
- High-contrast toggle follows OS; in-app override exists; visuals match high-contrast tokens

## 9) Internationalization & RTL
- Locale-aware number/date formatting in tooltips, axes, summaries
- RTL smoke tests: layout mirroring for dataset list, filter chips, dialogs; charts maintain data orientation

## 10) Tooling & utilities
- Flutter packages: flutter_test, integration_test or patrol, golden_toolkit, mocktail, fake_async
- Benchmarking: custom perf harness using Timeline + Stopwatch; optional e2e timing via integration tests
- Static checks: custom lint to forbid Color literals outside token/theme files

## 11) Fixtures & data
- CSV fixtures: small/edge (empty columns, all nulls), mixed types, malformed rows, large (~5k×50)
- Saved search fixtures: valid/invalid DSL; migration cases (version)
- Token fixtures: `docs/tokens.example.json` validated against schema

## 12) CI & reporting
- Pipelines
   - Run unit/integration/golden on PR and main; generate golden diffs for review
   - Validate token JSONs via `docs/tokens.schema.json`
   - Enforce performance budgets (P1–P4) on scheduled and pre-release runs; store metrics as artifacts
- Reports
   - Map results to SPEC IDs (A*, D*, T*, P*, E*)
   - Flaky test tracking with quarantine + retries; create follow-up issues

### Appendix: SQLite/Drift testing tips (v1)
- Prefer `AppDatabase.memory()` for unit/integration tests to avoid platform plugins (e.g., `path_provider`).
- Wrap multi-table operations in `db.transaction` for parity with production code paths.
- Close DB instances in `tearDown`/`addTearDown` to avoid multiple-instance warnings and leaks.
- Generated code (e.g., `database.g.dart`) can be excluded from coverage if desired to focus on authored logic.

