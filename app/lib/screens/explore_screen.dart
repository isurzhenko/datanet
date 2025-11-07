import 'package:flutter/material.dart';
import 'package:datanet/widgets/app_scaffold.dart';
import 'package:datanet/components/components.dart';

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Explore',
      showGlobalFilterBar: true,
      actions: [
        IconButton(onPressed: () => Navigator.of(context).pushNamed('/chart'), icon: const Icon(Icons.open_in_full), tooltip: 'Open Chart Detail'),
      ],
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: GridView.count(
          crossAxisCount: MediaQuery.of(context).size.width > 1024 ? 3 : 1,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: const [
            AppCard(child: Center(child: Text('Data quality summary (stub)'))),
            AppCard(child: Center(child: Text('Distribution card (stub)'))),
            AppCard(child: Center(child: Text('Correlation heatmap (stub)'))),
          ],
        ),
      ),
    );
  }
}
