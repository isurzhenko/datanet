# Testing Strategy — Datanet (v1)

## Levels
- Unit: parsing, type inference, stats calculators, SQL query builders, chart adapters
- Integration: CSV → SQLite pipeline; cross-filtering state → SQL WHERE clauses; export rendering
- UI/Golden: chart rendering snapshots (light/dark), interaction flows
- Performance: import time, time-to-first-interaction, chart refresh latency

## Scenarios
1. Import
   - Progress display during large import; bad row collection; user decisions (fix, skip, cancel)
   - Type overrides applied and persisted; re-import retains config
2. Stats & correlations
   - Correctness on numeric/categorical columns; null handling; small/edge datasets
3. Time series
   - Date/time parsing by user-confirmed formats; timezone handling; zoom-level resampling
4. Cross-filtering
   - Linked brushing/selection across charts; filters serialize/restore as saved searches
5. Visualizations
   - Pie cap and “Other” grouping; locale-aware formatting correctness; dark mode contrast
6. Exports
   - PNG/PDF generation; optional metadata inclusion; file sizes and DPI

## Performance targets & measurements
- Dataset: ~5,000 rows × up to 50 columns
- KPI: ≤5s to first interaction post-import; ≤250ms chart refresh under typical filters
- Method: automated perf harness with synthetic and sample datasets; CI baseline reports (where feasible)

## Tooling (suggested)
- Flutter: flutter_test, golden_toolkit, patrol/integration_test, Mockito/mocktail, benchmark harness (e.g., flutter_driver replacements)

## Reporting
- Test matrix mapped to SPEC-V1 acceptance criteria
- Known issues and flaky tests tracked per release
