import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voxloop_mobile/core/ble/ble_adapter.dart';
import 'package:voxloop_mobile/core/ble/ble_constants.dart';
import 'package:voxloop_mobile/core/ble/ble_scan_provider.dart';
import 'package:voxloop_mobile/core/ble/mock_ble_adapter.dart';
import 'package:voxloop_mobile/core/theme/app_theme.dart';
import 'package:voxloop_mobile/features/devices/presentation/screens/scan_screen.dart';
import 'package:voxloop_mobile/features/devices/presentation/widgets/scan_animation.dart';

class EmptyBleAdapter extends MockBleAdapter {
  @override
  Stream<List<ScanResultData>> startScan({Duration? timeout}) {
    return const Stream.empty();
  }
}

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  /// Pumps the ScanScreen inside a test GoRouter at /devices/scan.
  Future<void> pumpScanScreen(
    WidgetTester tester, {
    BleAdapter? adapter,
  }) async {
    final testRouter = GoRouter(
      initialLocation: '/devices/scan',
      routes: [
        GoRoute(
          path: '/devices',
          builder: (context, state) => const Scaffold(body: Text('Devices')),
          routes: [
            GoRoute(
              path: 'scan',
              builder: (context, state) => const ScanScreen(),
            ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: adapter == null
            ? const []
            : [bleAdapterProvider.overrideWithValue(adapter)],
        child: MaterialApp.router(
          routerConfig: testRouter,
          theme: AppTheme.light(),
        ),
      ),
    );
    // Do NOT pumpAndSettle since timers are running and animations loop
    await tester.pump();
  }

  group('ScanScreen', () {
    testWidgets('shows scan heading', (tester) async {
      await pumpScanScreen(tester);
      expect(find.text('Gerät suchen'), findsOneWidget);
    });

    testWidgets('shows scanning text', (tester) async {
      await pumpScanScreen(tester);
      expect(
        find.text(
          'Noch nichts gefunden. Schalte dein Gerät jetzt ein, '
          'solange die Suche noch läuft.',
        ),
        findsOneWidget,
      );
      expect(find.text('Noch kein Gerät sichtbar'), findsNothing);
    });

    testWidgets('shows scan animation widget', (tester) async {
      await pumpScanScreen(tester);
      expect(find.byType(ScanAnimation), findsOneWidget);
    });

    testWidgets('scan results appear after delay', (tester) async {
      await pumpScanScreen(tester);

      // Initially no results
      expect(find.text('Wohnzimmer LED'), findsNothing);

      // The mock BLE scan returns results after 500ms.
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Wohnzimmer LED'), findsOneWidget);
      expect(find.text('Werkstatt LED'), findsOneWidget);
    });

    testWidgets('shows Verbinden button on online device', (tester) async {
      await pumpScanScreen(tester);

      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text('Verbinden'), findsNWidgets(3));
    });

    testWidgets('tapping connect returns to device list route', (tester) async {
      await pumpScanScreen(tester);
      await tester.pump(const Duration(milliseconds: 600));

      await tester.tap(find.text('Verbinden').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 900));

      expect(find.text('Devices'), findsOneWidget);
    });

    testWidgets('does not show empty state while scan is active', (
      tester,
    ) async {
      await pumpScanScreen(tester, adapter: EmptyBleAdapter());

      expect(find.text('Noch kein Gerät sichtbar'), findsNothing);
      expect(find.text('Suche neu starten'), findsNothing);
      expect(find.byTooltip('Suche neu starten'), findsOneWidget);
    });

    testWidgets('shows manual retry state after scan timeout', (tester) async {
      await pumpScanScreen(tester, adapter: EmptyBleAdapter());

      await tester.pump(BleConstants.scanTimeout);

      expect(
        find.text(
          'Keine Geräte gefunden. Starte die Suche erneut, wenn dein '
          'Gerät jetzt bereit ist.',
        ),
        findsNothing,
      );
      expect(find.text('Noch kein Gerät sichtbar'), findsOneWidget);
      expect(find.text('Wiederholen'), findsOneWidget);
      expect(find.byType(ScanAnimation), findsNothing);
    });

    testWidgets('does not automatically restart after scan timeout', (
      tester,
    ) async {
      await pumpScanScreen(tester, adapter: EmptyBleAdapter());

      await tester.pump(BleConstants.scanTimeout);
      await tester.pump(const Duration(seconds: 2));

      expect(find.text('Noch kein Gerät sichtbar'), findsOneWidget);
      expect(find.text('Wiederholen'), findsOneWidget);
      expect(
        find.text(
          'Noch nichts gefunden. Schalte dein Gerät jetzt ein, '
          'solange die Suche noch läuft.',
        ),
        findsNothing,
      );
    });
  });
}
