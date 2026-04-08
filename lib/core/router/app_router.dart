import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/device_control/presentation/screens/device_control_screen.dart';
import '../../features/devices/presentation/screens/device_detail_screen.dart';
import '../../features/devices/presentation/screens/device_list_screen.dart';
import '../../features/devices/presentation/screens/scan_screen.dart';
import '../../features/discover/presentation/screens/discover_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/wifi_provisioning/presentation/screens/wifi_provisioning_screen.dart';
import '../../shared/widgets/app_scaffold.dart';

/// Whether the user has completed onboarding. Set from `main()` after
/// reading [SharedPreferences]. The [GoRouter.redirect] reads this
/// synchronously to decide whether to show the onboarding flow.
bool onboardingComplete = false;

/// Top-level router configuration for the voxloop app.
///
/// Uses [StatefulShellRoute.indexedStack] to provide persistent bottom
/// navigation with three tabs (Geräte, Entdecken, Einstellungen), each
/// maintaining its own navigation stack.
///
/// The `/onboarding` route lives outside the [StatefulShellRoute] so it
/// renders fullscreen without the bottom NavigationBar.
///
/// **Important:** This is a top-level final variable, not created inside
/// a widget build method, to avoid re-creating the router on every rebuild.
final appRouter = GoRouter(
  initialLocation: '/devices',
  debugLogDiagnostics: false,
  redirect: (BuildContext context, GoRouterState state) {
    final isOnboardingRoute = state.matchedLocation == '/onboarding';

    // First-time user: redirect to onboarding (unless already there)
    if (!onboardingComplete && !isOnboardingRoute) {
      return '/onboarding';
    }

    // Returning user trying to access onboarding: redirect to devices
    if (onboardingComplete && isOnboardingRoute) {
      return '/devices';
    }

    return null;
  },
  routes: [
    // Onboarding route OUTSIDE StatefulShellRoute (no NavigationBar)
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppScaffold(navigationShell: navigationShell),
      branches: [
        // Branch 1: Geräte (Devices)
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/devices',
              builder: (context, state) => const DeviceListScreen(),
              routes: [
                // Scan route MUST be above :deviceId to prevent "scan"
                // being captured as a deviceId parameter.
                GoRoute(
                  path: 'scan',
                  builder: (context, state) => const ScanScreen(),
                ),
                GoRoute(
                  path: ':deviceId',
                  builder: (context, state) {
                    final deviceId = state.pathParameters['deviceId']!;
                    return DeviceDetailScreen(deviceId: deviceId);
                  },
                  routes: [
                    GoRoute(
                      path: 'provisioning',
                      builder: (context, state) {
                        final deviceId = state.pathParameters['deviceId']!;
                        return WifiProvisioningScreen(deviceId: deviceId);
                      },
                    ),
                    GoRoute(
                      path: 'control',
                      builder: (context, state) {
                        final deviceId = state.pathParameters['deviceId']!;
                        final projectType = state.uri.queryParameters['type'];
                        return DeviceControlScreen(
                          deviceId: deviceId,
                          projectType: projectType,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        // Branch 2: Entdecken (Discover)
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/discover',
              builder: (context, state) => const DiscoverScreen(),
            ),
          ],
        ),
        // Branch 3: Einstellungen (Settings)
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
