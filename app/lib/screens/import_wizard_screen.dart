import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:datanet/widgets/app_scaffold.dart';
import 'package:datanet/providers.dart';
import 'package:datanet/data/csv_importer.dart';

class ImportWizardScreen extends ConsumerStatefulWidget {
  const ImportWizardScreen({super.key});
  @override
  ConsumerState<ImportWizardScreen> createState() => _ImportWizardScreenState();
}

class _ImportWizardScreenState extends ConsumerState<ImportWizardScreen> {
  int _step = 0;
  late final TextEditingController _nameController;
  late final ScrollController _previewScrollController;
  bool _showOverrides = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _previewScrollController = ScrollController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _previewScrollController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['csv', 'txt'],
        lockParentWindow: true,
      );
      if (result == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('File selection canceled')));
        }
        return;
      }
      final file = result.files.single;
      final path = file.path;
      if (path == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selected file has no path (permission issue?)')));
        }
        return;
      }
      final name = file.name;
      ref.read(importOptionsProvider.notifier).state = ref.read(importOptionsProvider).copyWith(path: path, nameOverride: name);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Selected: $name')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to open file picker: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final opts = ref.watch(importOptionsProvider);
    final previewAsync = ref.watch(csvPreviewProvider);
    final importState = ref.watch(importControllerProvider);
    final overrides = ref.watch(typeOverridesProvider);

    return AppScaffold(
      title: 'Import Wizard',
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Stepper(
                  currentStep: _step,
                  type: StepperType.vertical,
                  controlsBuilder: (context, details) => const SizedBox.shrink(),
                  steps: [
                    Step(
                      title: const Text('Select File'),
                      isActive: _step >= 0,
                      content: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              ElevatedButton.icon(
                                onPressed: _pickFile,
                                icon: const Icon(Icons.upload_file),
                                label: const Text('Choose CSV'),
                              ),
                              const SizedBox(width: 12),
                              Expanded(child: Text(opts.path ?? 'No file selected')),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Text('Delimiter'),
                              const SizedBox(width: 8),
                              DropdownButton<String>(
                                value: opts.delimiter,
                                items: const ['auto', ',', ';', '\t', '|']
                                    .map((d) => DropdownMenuItem(value: d, child: Text(d == '\t' ? 'Tab' : d)))
                                    .toList(),
                                onChanged: (v) => ref.read(importOptionsProvider.notifier).state = opts.copyWith(delimiter: v ?? ','),
                              ),
                              const SizedBox(width: 16),
                              Checkbox(
                                value: opts.hasHeader,
                                onChanged: (v) => ref.read(importOptionsProvider.notifier).state = opts.copyWith(hasHeader: v ?? true),
                              ),
                              const Text('Has header'),
                            ],
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            decoration: const InputDecoration(labelText: 'Dataset name'),
                            controller: _nameController..text = opts.nameOverride ?? '',
                            onChanged: (v) => ref.read(importOptionsProvider.notifier).state = opts.copyWith(nameOverride: v),
                          ),
                        ],
                      ),
                    ),
                    Step(
                      title: const Text('Preview & Schema'),
                      isActive: _step >= 1,
                      content: previewAsync.when(
                        data: (preview) => preview == null
                            ? const Text('Select a file to preview')
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton.icon(
                                      onPressed: () => _openFullscreenPreview(preview, overrides ?? preview.types),
                                      icon: const Icon(Icons.open_in_full),
                                      label: const Text('Fullscreen preview'),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 24),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: [
                                        SizedBox(
                                          height: 320,
                                          child: Scrollbar(
                                            controller: _previewScrollController,
                                            thumbVisibility: true,
                                            notificationPredicate: (notif) => notif.metrics.axis == Axis.horizontal,
                                            child: SingleChildScrollView(
                                              controller: _previewScrollController,
                                              scrollDirection: Axis.horizontal,
                                              child: _PreviewTable(
                                                preview: preview,
                                                overrides: overrides,
                                                onTypeChange: (index, type) {
                                                  final list = List<InferredType>.from(overrides ?? preview.types);
                                                  if (index < list.length) {
                                                    list[index] = type;
                                                    ref.read(typeOverridesProvider.notifier).state = list;
                                                  }
                                                },
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            IconButton(
                                              icon: Icon(_showOverrides ? Icons.expand_less : Icons.expand_more),
                                              onPressed: () => setState(() => _showOverrides = !_showOverrides),
                                            ),
                                            const SizedBox(width: 4),
                                            const Text('Column types'),
                                            const Spacer(),
                                            TextButton(
                                              onPressed: () => setState(() => _showOverrides = !_showOverrides),
                                              child: Text(_showOverrides ? 'Hide' : 'Show'),
                                            ),
                                          ],
                                        ),
                                        if (_showOverrides)
                                          SingleChildScrollView(
                                            scrollDirection: Axis.horizontal,
                                            child: Padding(
                                              padding: const EdgeInsets.only(bottom: 8, left: 8, right: 8),
                                              child: _TypeOverridesRow(
                                                headers: preview.headers,
                                                types: overrides ?? preview.types,
                                                onTypeChange: (index, type) {
                                                  final list = List<InferredType>.from(overrides ?? preview.types);
                                                  if (index < list.length) {
                                                    list[index] = type;
                                                    ref.read(typeOverridesProvider.notifier).state = list;
                                                  }
                                                },
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                        loading: () => const Padding(
                          padding: EdgeInsets.all(8),
                          child: CircularProgressIndicator(),
                        ),
                        error: (e, st) => Text('Error: $e'),
                      ),
                    ),
                    Step(
                      title: const Text('Import'),
                      isActive: _step >= 2,
                      content: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (importState.error != null)
                            Text('Error: ${importState.error}', style: const TextStyle(color: Colors.red)),
                          Row(
                            children: [
                              ElevatedButton.icon(
                                onPressed: importState.running || opts.path == null
                                    ? null
                                    : () => ref.read(importControllerProvider.notifier).start(),
                                icon: const Icon(Icons.play_arrow),
                                label: const Text('Start import'),
                              ),
                              const SizedBox(width: 12),
                              if (importState.running)
                                ElevatedButton.icon(
                                  onPressed: () => ref.read(importControllerProvider.notifier).cancel(),
                                  icon: const Icon(Icons.stop),
                                  label: const Text('Cancel'),
                                ),
                              if (!importState.running && importState.errors.isNotEmpty) ...[
                                const SizedBox(width: 12),
                                ElevatedButton.icon(
                                  onPressed: () async {
                                    await ref.read(importControllerProvider.notifier).retryFailedRows();
                                  },
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Retry failed'),
                                ),
                                const SizedBox(width: 12),
                                ElevatedButton.icon(
                                  onPressed: () async {
                                    final outPath = '${DateTime.now().millisecondsSinceEpoch}_errors.csv';
                                    final p = await ref.read(importControllerProvider.notifier).exportErrors(outPath);
                                    if (p != null && context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(content: Text('Errors exported: $p')),
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.save_alt),
                                  label: const Text('Export errors'),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 12),
                          LinearProgressIndicator(
                            value: importState.total == null || importState.total == 0
                                ? null
                                : (importState.processed.clamp(0, importState.total!) / importState.total!.toDouble()),
                          ),
                          const SizedBox(height: 8),
                          Text('Processed: ${importState.processed} of ${importState.total ?? '—'}  •  Skipped: ${importState.skipped}'),
                          if (importState.errors.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text('Errors: ${importState.errors.length}', style: const TextStyle(color: Colors.orange)),
                            const SizedBox(height: 4),
                            SizedBox(
                              height: 120,
                              child: ListView.builder(
                                itemCount: importState.errors.length.clamp(0, 5),
                                itemBuilder: (context, idx) {
                                  final err = importState.errors[idx];
                                  return Text('Row ${err.rowIndex + 1}: ${err.message}');
                                },
                              ),
                            ),
                          ],
                          if (importState.datasetId != null)
                            Text('Done. Dataset ID: ${importState.datasetId}'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Divider(height: 1),
            Row(
              children: [
                if (_step > 0)
                  TextButton(
                    onPressed: () => setState(() => _step = (_step - 1).clamp(0, 2)),
                    child: const Text('Back'),
                  ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () {
                    if (_step < 2) {
                      setState(() => _step++);
                    } else {
                      Navigator.of(context).pop();
                    }
                  },
                  child: Text(_step == 2 ? 'Finish' : 'Next'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openFullscreenPreview(CsvPreview preview, List<InferredType> types) {
    showDialog(
      context: context,
      builder: (ctx) {
        final localController = ScrollController();
        return Dialog(
          insetPadding: const EdgeInsets.all(24),
          child: SizedBox(
            width: MediaQuery.of(ctx).size.width * 0.9,
            height: MediaQuery.of(ctx).size.height * 0.75,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Text('Fullscreen Preview', style: Theme.of(ctx).textTheme.titleMedium),
                    const Spacer(),
                    IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(ctx).pop()),
                  ],
                ),
                const Divider(height: 1),
                Expanded(
                  child: Scrollbar(
                    controller: localController,
                    thumbVisibility: true,
                    notificationPredicate: (n) => n.metrics.axis == Axis.horizontal,
                    child: SingleChildScrollView(
                      controller: localController,
                      scrollDirection: Axis.horizontal,
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _PreviewTable(
                              preview: preview,
                              overrides: types,
                              onTypeChange: (index, type) {
                                final list = List<InferredType>.from(types);
                                if (index < list.length) {
                                  list[index] = type;
                                  ref.read(typeOverridesProvider.notifier).state = list;
                                }
                              },
                            ),
                            const SizedBox(height: 12),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: _TypeOverridesRow(
                                headers: preview.headers,
                                types: types,
                                onTypeChange: (index, type) {
                                  final list = List<InferredType>.from(types);
                                  if (index < list.length) {
                                    list[index] = type;
                                    ref.read(typeOverridesProvider.notifier).state = list;
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.check),
                    label: const Text('Apply & Close'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}


class _PreviewTable extends StatelessWidget {
  final CsvPreview preview;
  final List<InferredType>? overrides;
  final void Function(int index, InferredType type) onTypeChange;
  const _PreviewTable({required this.preview, required this.onTypeChange, this.overrides});

  @override
  Widget build(BuildContext context) {
    final headers = preview.headers;
    return DataTable(
      headingRowHeight: 48,
      columns: [
        for (int i = 0; i < headers.length; i++)
          DataColumn(
            label: Text(headers[i]),
          ),
      ],
      rows: [
        for (final row in preview.rows)
          DataRow(cells: [for (final cell in row) DataCell(Text(cell ?? ''))]),
      ],
    );
  }
}

class _TypeOverridesRow extends StatelessWidget {
  final List<String> headers;
  final List<InferredType> types;
  final void Function(int index, InferredType type) onTypeChange;
  const _TypeOverridesRow({required this.headers, required this.types, required this.onTypeChange});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < headers.length; i++)
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(headers[i], style: Theme.of(context).textTheme.labelMedium),
                const SizedBox(height: 4),
                SizedBox(
                  width: 140,
                  child: DropdownButton<InferredType>(
                    isExpanded: true,
                    value: types[i],
                    items: InferredType.values
                        .map((t) => DropdownMenuItem(value: t, child: Text(t.name)))
                        .toList(),
                    onChanged: (t) {
                      if (t != null) onTypeChange(i, t);
                    },
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
