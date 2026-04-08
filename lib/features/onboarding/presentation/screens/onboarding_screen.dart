import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_router.dart' show onboardingComplete;
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/onboarding_provider.dart';
import '../widgets/onboarding_info_card.dart';
import '../widgets/onboarding_page.dart';
import '../widgets/page_indicators.dart';

/// The 3-screen onboarding flow shown to first-time users.
///
/// Screens:
/// 1. **Was ist voxloop?** -- Introduces the app's purpose
/// 2. **Bluetooth verbindet** -- Explains BLE + Android location card
/// 3. **Gerät finden** -- CTA to start using the app
///
/// The user can swipe between screens or tap "Überspringen" to skip.
/// Both the skip link and the "Los geht's" button persist the completion
/// flag and navigate to `/devices`.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final PageController _pageController;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _pageController.addListener(() {
      final page = _pageController.page?.round() ?? 0;
      if (page != _currentPage) {
        setState(() {
          _currentPage = page;
        });
      }
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  /// Marks onboarding as complete, updates the router flag, and navigates
  /// to the device list. Uses [GoRouter.go] to replace the route stack
  /// so the user cannot navigate back to onboarding.
  Future<void> _completeOnboarding() async {
    await ref.read(onboardingProvider.notifier).completeOnboarding();
    onboardingComplete = true;
    if (mounted) {
      context.go('/devices');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // PageView fills entire screen
          PageView(
            controller: _pageController,
            children: [
              // Screen 1: Was ist voxloop
              const OnboardingPage(
                icon: Icons.rocket_launch_outlined,
                heading: 'Was ist voxloop?',
                body:
                    'voxloop ist eine Open-Source-Community für '
                    'DIY-Projekte mit standardisierten ESP32-Geräten. '
                    'Mit dieser App verbindest, steuerst und '
                    'aktualisierst du die Projekte aus dem voxloop-Ökosystem '
                    '\u2014 einfach und ohne Vorkenntnisse.',
              ),
              // Screen 2: Bluetooth erklären
              OnboardingPage(
                icon: Icons.bluetooth,
                heading: 'Bluetooth verbindet',
                body:
                    'voxloop findet deine Geräte automatisch über '
                    'Bluetooth. Stelle sicher, dass Bluetooth auf '
                    'deinem Smartphone aktiviert ist.',
                children: [
                  const SizedBox(height: AppSpacing.lg),
                  const OnboardingInfoCard(),
                ],
              ),
              // Screen 3: Gerät finden
              OnboardingPage(
                icon: Icons.search,
                heading: 'Gerät finden',
                body:
                    'Schalte dein ESP32-Gerät ein und tippe auf '
                    'den Button. voxloop erkennt es automatisch.',
                children: [
                  const SizedBox(height: AppSpacing.xl),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: _completeOnboarding,
                      style: FilledButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                        ),
                      ),
                      child: const Text("Los geht's"),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Skip link: top-right, inside SafeArea
          Positioned(
            top: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(
                  right: AppSpacing.md,
                  top: AppSpacing.sm,
                ),
                child: Semantics(
                  label: 'Onboarding überspringen',
                  button: true,
                  child: GestureDetector(
                    onTap: _completeOnboarding,
                    child: SizedBox(
                      height: 48,
                      child: Center(
                        child: Text(
                          'Überspringen',
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(color: AppColors.textSecondary),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Page indicators: bottom, centered
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: PageIndicators(currentPage: _currentPage, pageCount: 3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
