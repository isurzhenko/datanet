import 'package:flutter/material.dart';
import 'package:datanet/tokens.dart';
import 'package:datanet/components/components.dart';

class AppScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final bool showGlobalFilterBar;
  final List<Widget> actions;
  const AppScaffold({super.key, required this.title, required this.body, this.showGlobalFilterBar = false, this.actions = const []});

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<SpacingTokens>()!;
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: actions,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showGlobalFilterBar) _GlobalFilterBar(spacing: spacing),
          Expanded(child: body),
        ],
      ),
    );
  }
}

class _GlobalFilterBar extends StatelessWidget {
  final SpacingTokens spacing;
  const _GlobalFilterBar({required this.spacing});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 1,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: spacing.md, vertical: spacing.sm),
        child: Wrap(
          spacing: spacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            // Dataset picker (stub)
            SizedBox(
              width: 240,
              child: AppSelect<String>(
                value: 'Sample Dataset',
                items: const [
                  DropdownMenuItem(value: 'Sample Dataset', child: Text('Sample Dataset')),
                  DropdownMenuItem(value: 'Another Dataset', child: Text('Another Dataset')),
                ],
                onChanged: (_) {},
              ),
            ),
            AppButton(label: 'Filter Builder', onPressed: () => Navigator.of(context).pushNamed('/filters')),
            const Text('Active filters:'),
            const AppChip(label: 'country IN [US, CA]', selected: true),
            const AppChip(label: 'amount > 100', selected: true),
            TextButton(onPressed: () {}, child: const Text('Clear All')),
          ],
        ),
      ),
    );
  }
}
