# Roadmap — Datanet

## v1 (MVP)
- CSV import to user-selected SQLite database
- SQL-aligned type detection with overrides
- Basic stats and histograms
- Charts: time series, bar, line, pie; scatter/heatmaps for relationships
- Interactions: zoom/pan, tooltips, brushing, selection, filtering, cross-filtering
- Saved filter states (saved searches)
- Offline-first; desktop/mobile parity
- Exports: PNG, PDF with optional metadata
- Soft palette, dark mode, locale-aware formatting
- Performance: <5s to first interaction for ~5k×50 datasets

## v1.x (near-term)
- Excel and Google Sheets import
- SQL connectors: MSSQL, Postgres, SQLite, MySQL
- Advanced analytics UX: regression, clustering, anomaly detection
- Additional charts: pair plots, parallel coordinates, violin/ridge
- Desktop accessibility improvements (shortcuts)
- Import UX enhancements (schema preview, batch fixes for bad rows)

## v2 (mid-term)
- Rich time-series tooling (seasonality, decomposition, baseline forecasts)
- Cohort analysis workflows
- Plugin system for custom metrics and visualizations
- Encryption at rest and dataset sharing mechanics

## v3 (long-term)
- GPU acceleration for heavy analytics
- Collaborative features (if online mode is added later)
- Cloud sync and remote data sources (optional)
