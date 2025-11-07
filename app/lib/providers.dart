import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:datanet/tokens.dart';
import 'package:datanet/data/database.dart';
import 'package:datanet/data/csv_importer.dart';
import 'dart:io';

final highContrastProvider = StateProvider<bool>((ref) => false);

final tokensProvider = FutureProvider<DesignTokens>((ref) async {
  return DesignTokens.load();
});

final databaseProvider = FutureProvider<AppDatabase>((ref) async {
  return AppDatabase.create();
});

final datasetsProvider = StreamProvider.autoDispose((ref) async* {
  final db = await ref.watch(databaseProvider.future);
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
  final db = await ref.watch(databaseProvider.future);
  final importer = CsvImporter(db);
  final preview = await importer.preview(CsvImportOptions(
    path: opts.path!,
    delimiter: opts.delimiter,
    hasHeader: opts.hasHeader,
  ));
  return preview;
});

class ImportProgressState {
  final bool running;
  final int processed;
  final int? total;
  final int? datasetId;
  final String? error;
  const ImportProgressState({this.running = false, this.processed = 0, this.total, this.datasetId, this.error});
  ImportProgressState copyWith({bool? running, int? processed, int? total, int? datasetId, String? error}) => ImportProgressState(
        running: running ?? this.running,
        processed: processed ?? this.processed,
        total: total ?? this.total,
        datasetId: datasetId ?? this.datasetId,
        error: error,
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
      final db = await ref.read(databaseProvider.future);
      final importer = CsvImporter(db);
      int? total; // unknown until parse
      final id = await importer.importFile(
        CsvImportOptions(
          path: opts.path!,
          delimiter: opts.delimiter,
          hasHeader: opts.hasHeader,
          datasetName: opts.nameOverride ?? File(opts.path!).uri.pathSegments.last,
        ),
        onProgress: (p) => state = state.copyWith(processed: p, total: total),
        isCancelled: () => _cancelled,
      );
      state = state.copyWith(running: false, datasetId: id);
      ref.invalidate(datasetsProvider); // refresh list
    } catch (e) {
      state = state.copyWith(running: false, error: e.toString());
    }
  }
}

final importControllerProvider = StateNotifierProvider<ImportController, ImportProgressState>((ref) => ImportController(ref));
