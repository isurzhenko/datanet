import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:datanet/tokens.dart';
import 'package:datanet/data/database.dart';
import 'package:datanet/data/csv_importer.dart';
import 'dart:io';

final highContrastProvider = StateProvider<bool>((ref) => false);

final tokensProvider = FutureProvider<DesignTokens>((ref) async {
  return DesignTokens.load();
});

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

final datasetsProvider = StreamProvider.autoDispose((ref) async* {
  final db = ref.watch(databaseProvider);
  // Ensure at least one demo row exists
  final all = await db.select(db.datasets).get();
  if (all.isEmpty) {
    await db.into(db.datasets).insert(DatasetsCompanion.insert(name: 'sample.sqlite', path: '/tmp/sample.sqlite'));
  }
  yield* db.select(db.datasets).watch();
});

// CSV Import Providers

class ImportOptionsState {
  final String? path;
  final String delimiter;
  final bool hasHeader;
  final String? nameOverride;
  const ImportOptionsState({this.path, this.delimiter = ',', this.hasHeader = true, this.nameOverride});
  ImportOptionsState copyWith({String? path, String? delimiter, bool? hasHeader, String? nameOverride}) => ImportOptionsState(
        path: path ?? this.path,
        delimiter: delimiter ?? this.delimiter,
        hasHeader: hasHeader ?? this.hasHeader,
        nameOverride: nameOverride ?? this.nameOverride,
      );
}

final importOptionsProvider = StateProvider<ImportOptionsState>((ref) => const ImportOptionsState());

final csvPreviewProvider = FutureProvider<CsvPreview?>((ref) async {
  final opts = ref.watch(importOptionsProvider);
  if (opts.path == null) return null;
  final db = ref.watch(databaseProvider);
  final importer = CsvImporter(db);
  final overrides = ref.watch(typeOverridesProvider);
  final preview = await importer.preview(CsvImportOptions(
    path: opts.path!,
    delimiter: opts.delimiter,
    hasHeader: opts.hasHeader,
    typeOverrides: overrides,
  ));
  return preview;
});

class ImportProgressState {
  final bool running;
  final int processed;
  final int? total;
  final int? datasetId;
  final String? error;
  final int skipped;
  final List<ImportRowError> errors;
  const ImportProgressState({this.running = false, this.processed = 0, this.total, this.datasetId, this.error, this.skipped = 0, this.errors = const []});
  ImportProgressState copyWith({bool? running, int? processed, int? total, int? datasetId, String? error, int? skipped, List<ImportRowError>? errors}) => ImportProgressState(
        running: running ?? this.running,
        processed: processed ?? this.processed,
        total: total ?? this.total,
        datasetId: datasetId ?? this.datasetId,
        error: error,
        skipped: skipped ?? this.skipped,
        errors: errors ?? this.errors,
      );
}

class ImportController extends StateNotifier<ImportProgressState> {
  final Ref ref;
  bool _cancelled = false;
  ImportController(this.ref) : super(const ImportProgressState());
  void cancel() => _cancelled = true;

  Future<void> start() async {
    final opts = ref.read(importOptionsProvider);
    if (opts.path == null) return;
    state = state.copyWith(running: true, processed: 0, error: null);
    try {
  final db = ref.read(databaseProvider);
      final importer = CsvImporter(db);
      final overrides = ref.read(typeOverridesProvider);
      final outcome = await importer.importWithProgress(
        CsvImportOptions(
          path: opts.path!,
          delimiter: opts.delimiter,
          hasHeader: opts.hasHeader,
          datasetName: opts.nameOverride ?? File(opts.path!).uri.pathSegments.last,
          typeOverrides: overrides,
        ),
        onProgress: (p, t) => state = state.copyWith(processed: p, total: t),
        isCancelled: () => _cancelled,
      );
      state = state.copyWith(running: false, datasetId: outcome.datasetId, processed: outcome.processed, total: outcome.total, skipped: outcome.skipped, errors: outcome.errors);
      ref.invalidate(datasetsProvider); // refresh list
    } catch (e) {
      state = state.copyWith(running: false, error: e.toString());
    }
  }

  Future<String?> exportErrors(String suggestedPath) async {
    final errs = state.errors;
    if (errs.isEmpty) return null;
    final preview = await ref.read(csvPreviewProvider.future);
    if (preview == null) return null;
    final db = ref.read(databaseProvider);
    final importer = CsvImporter(db);
    final out = await importer.exportErrorsCsv(suggestedPath, preview.headers, errs);
    return out;
  }

  Future<(int processed, int skipped)?> retryFailedRows() async {
    if (state.errors.isEmpty || state.datasetId == null) return null;
    final opts = ref.read(importOptionsProvider);
    final overrides = ref.read(typeOverridesProvider);
    final db = ref.read(databaseProvider);
    final importer = CsvImporter(db);
    final indices = state.errors.map((e) => e.rowIndex).toSet();
    final result = await importer.retryFailedRows(
      datasetId: state.datasetId!,
      options: CsvImportOptions(
        path: opts.path!,
        delimiter: opts.delimiter,
        hasHeader: opts.hasHeader,
        datasetName: opts.nameOverride,
        typeOverrides: overrides,
      ),
      errorIndices: indices,
    );
    // Update state
    state = state.copyWith(
      processed: state.processed + result.$1,
      skipped: state.skipped + result.$2,
      errors: result.$3,
    );
    ref.invalidate(datasetsProvider);
    return (result.$1, result.$2);
  }
}

final importControllerProvider = StateNotifierProvider<ImportController, ImportProgressState>((ref) => ImportController(ref));

// Per-column type overrides. Length matches preview.headers length when set.
final typeOverridesProvider = StateProvider<List<InferredType>?>((ref) => null);
