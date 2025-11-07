import 'package:flutter/material.dart';
import 'package:datanet/widgets/app_scaffold.dart';
import 'package:datanet/components/components.dart';

class FilterBuilderScreen extends StatelessWidget {
  const FilterBuilderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Filter Builder',
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Predicates (stub)'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: const [
                AppChip(label: 'country IN [US, CA]', selected: true),
                AppChip(label: 'amount > 100', selected: true),
                AppChip(label: 'created BETWEEN 2024-01-01..2024-02-01', selected: true),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                AppButton(label: 'Apply', onPressed: () => Navigator.of(context).pop()),
                const SizedBox(width: 12),
                AppButton(label: 'Save as', variant: AppButtonVariant.secondary, onPressed: () {}),
                const SizedBox(width: 12),
                TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Validation, DSL editor, preview counts TBD.'),
          ],
        ),
      ),
    );
  }
}
