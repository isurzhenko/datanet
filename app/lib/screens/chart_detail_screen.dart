import 'package:flutter/material.dart';
import 'package:datanet/widgets/app_scaffold.dart';

class ChartDetailScreen extends StatelessWidget {
  const ChartDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Chart Detail',
      showGlobalFilterBar: true,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(
          children: [
            // Left: chart preview area
            Expanded(
              flex: 2,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: const Text('Chart canvas (stub)'),
              ),
            ),
            const SizedBox(width: 24),
            // Right: controls panel
            Expanded(
              flex: 1,
              child: ListView(
                children: const [
                  ListTile(title: Text('Encodings')), 
                  ListTile(title: Text('Aggregations')), 
                  ListTile(title: Text('Appearance')), 
                  ListTile(title: Text('Interactions')), 
                  ListTile(title: Text('Export Snapshot')), 
                  SizedBox(height: 16),
                  Text('All sections stubbed; dynamic form logic TBD.'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
