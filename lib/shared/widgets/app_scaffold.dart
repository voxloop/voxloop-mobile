import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Shell widget that wraps all tab screens with a bottom [NavigationBar].
///
/// Used by [GoRouter]'s [StatefulShellRoute] to provide persistent bottom
/// navigation across the three main tabs: Geräte, Entdecken, Einstellungen.
///
/// NavigationBar styling (colors, indicator shape) comes from the theme's
/// [NavigationBarThemeData] defined in [AppTheme] -- no manual color
/// overrides here.
class AppScaffold extends StatelessWidget {
  const AppScaffold({
    super.key,
    required this.navigationShell,
  });

  /// The navigation shell provided by [StatefulShellRoute.indexedStack].
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.devices),
            label: 'Geräte',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore),
            label: 'Entdecken',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings),
            label: 'Einstellungen',
          ),
        ],
      ),
    );
  }
}
