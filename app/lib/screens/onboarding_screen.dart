import 'package:flutter/material.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  String _language = 'System';
  ThemeMode _mode = ThemeMode.system;
  bool _configureDb = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Welcome')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: ListView(
          children: [
            Text('First-time Setup', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            Text('Language', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['System', 'English', 'Deutsch', 'Français'].map((l) {
                final selected = _language == l;
                return ChoiceChip(
                  label: Text(l),
                  selected: selected,
                  onSelected: (_) => setState(() => _language = l),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Text('Theme', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            DropdownButton<ThemeMode>(
              value: _mode,
              items: const [
                DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
                DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
              ],
              onChanged: (m) => setState(() => _mode = m ?? ThemeMode.system),
            ),
            const SizedBox(height: 24),
            SwitchListTile(
              title: const Text('Choose database location now'),
              value: _configureDb,
              onChanged: (v) => setState(() => _configureDb = v),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pushReplacementNamed('/home'),
                  child: const Text('Skip'),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pushReplacementNamed('/home'),
                  child: const Text('Continue'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text('All selections are placeholders; persistence logic TBD.'),
          ],
        ),
      ),
    );
  }
}
