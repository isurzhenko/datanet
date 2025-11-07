import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:datanet/providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final highContrast = ref.watch(highContrastProvider);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Settings', style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 24),
          SwitchListTile(
            title: const Text('High Contrast Mode'),
            value: highContrast,
            onChanged: (v) => ref.read(highContrastProvider.notifier).state = v,
          ),
          const SizedBox(height: 8),
          const Text('Stub settings screen — more options coming.'),
        ],
      ),
    );
  }
}
