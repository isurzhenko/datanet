# v1 Specification & Acceptance Checklist — Datanet

## Acceptance criteria
1. Import CSV to user-selected SQLite file
   - Progress shown during import; bad rows listed with options (fix+retry, skip all similar, skip individually, cancel)
2. Auto-detect SQL-aligned types (INTEGER, REAL, TEXT, BOOLEAN, DATETIME/TIMESTAMP)
   - Users can override types; per-dataset config persisted
3. Stats available per column (count, distinct, min, max, mean, median, null rate)
4. Visualizations
   - Time series, bar, line, pie + scatter/heatmaps for relationships
   - Interactions: zoom/pan, tooltips, brushing, selection, filtering, cross-filtering
   - Pie capped at 7 slices by default (configurable)
   - Dark mode and soft palette
5. Filtering
   - Cross-filtering across all charts; saved filter states (saved searches)
6. Time series
   - User confirms date/time columns & timezone; resampling aligns to zoom level
7. Exports
   - PNG and PDF; optional metadata with granular selection
8. Performance
   - ≤5 seconds to first interaction with results for ~5k×50 datasets (post-import)
9. Offline operation
   - Full parity desktop & mobile; no network required

## Test scenarios (high level)
- Import: valid CSV; malformed CSV with bad rows; large CSV (~5k×50)
- Type detection overrides; persisted per dataset
- Cross-filtering responsiveness; saved searches create/restore/delete
- Time-series zoom-resample behavior; timezone/format confirmation flow
- Exports with/without metadata; PNG/PDF correctness
- Dark mode and locale formatting validation

## Deliverables for v1
- Application builds for Windows, macOS, Linux, iOS, Android
- User guide for import, filtering, and exports
- Quickstart dataset for demo and performance verification
