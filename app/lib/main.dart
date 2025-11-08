import 'package:flutter/material.dart';

import 'package:datanet/theme.dart';
import 'package:datanet/tokens.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:datanet/screens/datasets_screen.dart';
import 'package:datanet/screens/explore_screen.dart';
import 'package:datanet/screens/saved_screen.dart';
import 'package:datanet/screens/export_screen.dart';
import 'package:datanet/screens/settings_screen.dart';
import 'package:datanet/screens/components_gallery_screen.dart';
import 'package:datanet/screens/splash_screen.dart';
import 'package:datanet/screens/onboarding_screen.dart';
import 'package:datanet/screens/import_wizard_screen.dart';
import 'package:datanet/screens/chart_detail_screen.dart';
import 'package:datanet/screens/filter_builder_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: DatanetApp()));
}

class DatanetApp extends StatefulWidget {
  const DatanetApp({super.key});

  @override
  State<DatanetApp> createState() => _DatanetAppState();
}

class _DatanetAppState extends State<DatanetApp> {
  DesignTokens? _tokens;

  @override
  void initState() {
    super.initState();
    DesignTokens.load().then((t) => setState(() => _tokens = t));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = _tokens;
    final themeLight = buildLightTheme(tokens: tokens);
    final themeDark = buildDarkTheme(tokens: tokens);

    return MaterialApp(
      title: 'Datanet',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: themeLight,
      darkTheme: themeDark,
      initialRoute: '/splash',
      routes: {
        '/splash': (_) => const SplashScreen(),
        '/onboarding': (_) => const OnboardingScreen(),
        '/home': (_) => const _RootNav(),
        '/import': (_) => const ImportWizardScreen(),
        '/chart': (_) => const ChartDetailScreen(),
        '/filters': (_) => const FilterBuilderScreen(),
      },
    );
  }
}

enum _Section { datasets, explore, saved, export, components, settings }

class _RootNav extends StatefulWidget {
  const _RootNav();

  @override
  State<_RootNav> createState() => _RootNavState();
}

class _RootNavState extends State<_RootNav> {
  _Section _section = _Section.datasets;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 1024;
    final body = _buildBody();

    if (isWide) {
      return Scaffold(
        appBar: AppBar(title: const Text('Datanet')),
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _section.index,
              onDestinationSelected: (i) => setState(() => _section = _Section.values[i]),
              labelType: NavigationRailLabelType.all,
              destinations: const [
                NavigationRailDestination(icon: Icon(Icons.dataset), label: Text('Datasets')),
                NavigationRailDestination(icon: Icon(Icons.explore), label: Text('Explore')),
                NavigationRailDestination(icon: Icon(Icons.bookmark), label: Text('Saved')),
                NavigationRailDestination(icon: Icon(Icons.ios_share), label: Text('Export')),
                NavigationRailDestination(icon: Icon(Icons.widgets), label: Text('Components')),
                NavigationRailDestination(icon: Icon(Icons.settings), label: Text('Settings')),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Datanet')),
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _section.index,
        onDestinationSelected: (i) => setState(() => _section = _Section.values[i]),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dataset), label: 'Datasets'),
          NavigationDestination(icon: Icon(Icons.explore), label: 'Explore'),
          NavigationDestination(icon: Icon(Icons.bookmark), label: 'Saved'),
          NavigationDestination(icon: Icon(Icons.ios_share), label: 'Export'),
          NavigationDestination(icon: Icon(Icons.widgets), label: 'Components'),
          NavigationDestination(icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_section) {
      case _Section.datasets:
        return const DatasetsScreen();
      case _Section.explore:
        return const ExploreScreen();
      case _Section.saved:
        return const SavedScreen();
      case _Section.export:
        return const ExportScreen();
      case _Section.components:
        return const ComponentsGalleryScreen();
      case _Section.settings:
        return const SettingsScreen();
    }
  }
}

// Removed local stub, replaced by dedicated screen widgets.
