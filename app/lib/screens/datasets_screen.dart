import 'package:flutter/material.dart';
import 'package:datanet/screens/import_wizard_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:datanet/widgets/app_scaffold.dart';
import 'package:datanet/components/components.dart';
import 'package:datanet/providers.dart';

class DatasetsScreen extends ConsumerWidget {
  const DatasetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncDatasets = ref.watch(datasetsProvider);
    return AppScaffold(
      title: 'Datasets',
      actions: [
          AppButton(label: 'Import CSV', onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ImportWizardScreen()),
            );
          }),
      ],
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: asyncDatasets.when(
          data: (rows) {
            if (rows.isEmpty) {
              return const AppEmptyState(
                icon: Icons.table_chart,
                title: 'No datasets yet',
                message: 'Import a CSV to create your first dataset.',
              );
            }
            return ListView.separated(
              itemCount: rows.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final r = rows[i];
                final subtitle = 'Rows: \\${r.rows ?? '-'} Cols: \\${r.cols ?? '-'} Last opened: \\${r.lastOpened ?? '-'}';
                return ListTile(
                  title: Text(r.name),
                  subtitle: Text(subtitle),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                );
              },
            );
          },
          loading: () => const Center(child: CircularProgressIndicator.adaptive()),
          error: (e, st) => Center(child: Text('Error: \\${e.toString()}')),
        ),
      ),
    );
  }
}
