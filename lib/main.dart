import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/ble/ble_scan_provider.dart';
import 'core/ble/real_ble_adapter.dart';
import 'core/router/app_router.dart' show onboardingComplete;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  // Pre-warm SharedPreferences singleton so the GoRouter redirect
  // can read the onboarding flag synchronously.
  final prefs = await SharedPreferences.getInstance();
  onboardingComplete = prefs.getBool('onboarding_complete') ?? false;

  runApp(
    ProviderScope(
      overrides: [bleAdapterProvider.overrideWithValue(RealBleAdapter())],
      child: const VoxloopApp(),
    ),
  );
}
