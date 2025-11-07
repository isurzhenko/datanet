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

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['csv', 'txt']);
    if (result != null && result.files.single.path != null) {
      final path = result.files.single.path!;
      final name = result.files.single.name;
      ref.read(importOptionsProvider.notifier).state = ref.read(importOptionsProvider).copyWith(path: path, nameOverride: name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final opts = ref.watch(importOptionsProvider);
    final previewAsync = ref.watch(csvPreviewProvider);
    final importState = ref.watch(importControllerProvider);

    return AppScaffold(
      title: 'Import Wizard',
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stepper(
              currentStep: _step,
              onStepCancel: () => setState(() => _step = (_step - 1).clamp(0, 2)),
              onStepContinue: () => setState(() => _step = (_step + 1).clamp(0, 2)),
              steps: [
                Step(
                  title: const Text('Select File'),
                  content: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          ElevatedButton.icon(onPressed: _pickFile, icon: const Icon(Icons.upload_file), label: const Text('Choose CSV')),
                          const SizedBox(width: 12),
                          Expanded(child: Text(opts.path ?? 'No file selected')),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(children: [
                        const Text('Delimiter'),
                        const SizedBox(width: 8),
                        DropdownButton<String>(
                          value: opts.delimiter,
                          items: const [',', ';', '\t', '|'].map((d) => DropdownMenuItem(value: d, child: Text(d == '\t' ? 'Tab' : d))).toList(),
                          onChanged: (v) => ref.read(importOptionsProvider.notifier).state = opts.copyWith(delimiter: v ?? ','),
                        ),
                        const SizedBox(width: 16),
                        Checkbox(value: opts.hasHeader, onChanged: (v) => ref.read(importOptionsProvider.notifier).state = opts.copyWith(hasHeader: v ?? true)),
                        const Text('Has header'),
                      ]),
                      const SizedBox(height: 8),
                      TextField(
                        decoration: const InputDecoration(labelText: 'Dataset name'),
                        controller: TextEditingController(text: opts.nameOverride ?? ''),
                        onChanged: (v) => ref.read(importOptionsProvider.notifier).state = opts.copyWith(nameOverride: v),
                      ),
                    ],
                  ),
                ),
                Step(
                  title: const Text('Preview & Schema'),
                  content: previewAsync.when(
                    data: (preview) => preview == null
                        ? const Text('Select a file to preview')
                        : _PreviewTable(preview: preview, onTypeChange: (index, type) {
                            // For v1, we keep inferred types read-only; future: allow override
                          }),
                    loading: () => const Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator()),
                    error: (e, st) => Text('Error: $e'),
                  ),
                ),
                Step(
                  title: const Text('Import'),
                  content: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (importState.error != null) Text('Error: ${importState.error}', style: const TextStyle(color: Colors.red)),
                      Row(children: [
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
                      ]),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(value: importState.total == null ? null : (importState.processed / (importState.total!.toDouble().clamp(1, double.infinity))),),
                      const SizedBox(height: 8),
                      Text('Processed: ${importState.processed}'),
                      if (importState.datasetId != null) Text('Done. Dataset ID: ${importState.datasetId}'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewTable extends StatelessWidget {
  final CsvPreview preview;
  final void Function(int index, InferredType type) onTypeChange;
  const _PreviewTable({required this.preview, required this.onTypeChange});

  @override
  Widget build(BuildContext context) {
    final headers = preview.headers;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: [
          for (int i = 0; i < headers.length; i++)
            DataColumn(label: Row(children: [Text(headers[i]), const SizedBox(width: 8), Text('(${preview.types[i].name})', style: const TextStyle(color: Colors.grey))])),
        ],
        rows: [
          for (final row in preview.rows)
            DataRow(cells: [for (final cell in row) DataCell(Text(cell ?? ''))]),
        ],
      ),
    );
  }
}
