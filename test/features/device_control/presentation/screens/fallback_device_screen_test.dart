import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voxloop_mobile/features/device_control/presentation/screens/fallback_device_screen.dart';

void main() {
  group('FallbackDeviceScreen', () {
    testWidgets('shows Unbekanntes Gerät heading', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: FallbackDeviceScreen(deviceId: 'test-123'),
        ),
      );
      expect(find.text('Unbekanntes Gerät'), findsOneWidget);
    });

    testWidgets('shows explanation text', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: FallbackDeviceScreen(deviceId: 'test-123'),
        ),
      );
      expect(
        find.text(
          'Dieser Gerätetyp wird von der App noch nicht '
          'unterstützt. Prüfe, ob ein App-Update verfügbar ist.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows device ID', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: FallbackDeviceScreen(deviceId: 'abc-device'),
        ),
      );
      expect(find.textContaining('abc-device'), findsOneWidget);
    });

    testWidgets('shows project type when provided', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: FallbackDeviceScreen(
            deviceId: 'test-123',
            projectType: 'robot_arm',
          ),
        ),
      );
      expect(find.textContaining('robot_arm'), findsOneWidget);
    });
  });
}
