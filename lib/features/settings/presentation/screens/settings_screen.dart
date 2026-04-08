import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart' show onboardingComplete;
import '../../../../core/theme/app_spacing.dart';
import '../../../onboarding/presentation/providers/onboarding_provider.dart';
import '../providers/theme_mode_provider.dart';

/// The Einstellungen (Settings) screen.
///
/// Provides:
/// - Theme toggle (Hell / Dunkel / System) via [SegmentedButton]
/// - App version display
/// - Link to voxloop.de (opens in system browser)
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _restartOnboarding(BuildContext context, WidgetRef ref) async {
    await ref.read(onboardingProvider.notifier).resetOnboarding();
    onboardingComplete = false;

    if (context.mounted) {
      context.go('/onboarding');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final currentMode = ref.watch(themeModeProvider);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.lg,
          ),
          children: [
            Text('Einstellungen', style: theme.textTheme.headlineMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Passe Darstellung und Entwicklungsoptionen der App an.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _SettingsSectionCard(
              title: 'Erscheinungsbild',
              subtitle: 'Wähle, wie voxloop auf deinem Gerät dargestellt wird.',
              child: SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text('Hell'),
                    icon: Icon(Icons.light_mode),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text('Dunkel'),
                    icon: Icon(Icons.dark_mode),
                  ),
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text('System'),
                    icon: Icon(Icons.settings_brightness),
                  ),
                ],
                selected: {currentMode},
                onSelectionChanged: (Set<ThemeMode> selected) {
                  ref
                      .read(themeModeProvider.notifier)
                      .setThemeMode(selected.first);
                },
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _SettingsSectionCard(
              title: 'Entwicklung',
              subtitle:
                  'Hilfen für Tests und Iteration während der Entwicklung.',
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.replay_outlined),
                    title: const Text('Onboarding erneut starten'),
                    subtitle: const Text(
                      'Zeigt die Einführung sofort wieder an.',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _restartOnboarding(context, ref),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _SettingsSectionCard(
              title: 'Info',
              subtitle: 'Produkt- und Projektinformationen.',
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.info_outline),
                    title: const Text('App-Version'),
                    trailing: Text(
                      AppConstants.appVersion,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Divider(
                    height: 1,
                    color: colorScheme.outline.withValues(alpha: 0.2),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.open_in_new),
                    title: Text(
                      'voxloop.de besuchen',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.primary,
                      ),
                    ),
                    onTap: () => launchUrl(Uri.parse(AppConstants.websiteUrl)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSectionCard extends StatelessWidget {
  const _SettingsSectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}
