import 'package:flutter/material.dart';

class DatasetsScreen extends StatelessWidget {
  const DatasetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _SectionStub(title: 'Datasets');
  }
}

class _SectionStub extends StatelessWidget {
  final String title;
  const _SectionStub({required this.title});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.table_chart, size: 64),
          const SizedBox(height: 16),
          Text(title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          const Text('Stub content — to be implemented'),
        ],
      ),
    );
  }
}
