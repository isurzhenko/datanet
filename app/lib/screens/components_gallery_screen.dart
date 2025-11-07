import 'package:flutter/material.dart';
import 'package:datanet/components/app_button.dart';
import 'package:datanet/components/app_card.dart';

class ComponentsGalleryScreen extends StatelessWidget {
  const ComponentsGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Components Gallery')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _Section(title: 'Buttons'),
          _ButtonsDemo(),
          SizedBox(height: 16),
          _Section(title: 'Cards'),
          _CardsDemo(),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  const _Section({required this.title});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(title, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}

class _ButtonsDemo extends StatelessWidget {
  const _ButtonsDemo();
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: const [
        AppButton(label: 'Primary', variant: AppButtonVariant.primary),
        AppButton(label: 'Secondary', variant: AppButtonVariant.secondary),
        AppButton(label: 'Destructive', variant: AppButtonVariant.destructive),
      ],
    );
  }
}

class _CardsDemo extends StatelessWidget {
  const _CardsDemo();
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: const [
        SizedBox(width: 260, child: AppCard(child: Text('Default Card'))),
        SizedBox(width: 260, child: AppCard(elevated: false, child: Text('Flat Card'))),
      ],
    );
  }
}
