import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bubble_chart, size: 80),
            const SizedBox(height: 16),
            Text('Datanet', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 24),
            const CircularProgressIndicator.adaptive(),
            const SizedBox(height: 24),
            TextButton(
              onPressed: () => Navigator.of(context).pushReplacementNamed('/onboarding'),
              child: const Text('Continue'),
            ),
          ],
        ),
      ),
    );
  }
}
