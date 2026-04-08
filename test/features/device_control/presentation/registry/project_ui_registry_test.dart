import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voxloop_mobile/features/device_control/presentation/registry/project_ui_registry.dart';
import 'package:voxloop_mobile/features/led_controller/presentation/screens/led_controller_panel.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('ProjectUiRegistry', () {
    test('resolves led_controller to a non-null builder', () {
      final builder = ProjectUiRegistry.resolve('led_controller');
      expect(builder, isNotNull);
    });

    test('resolves led_module to a non-null builder', () {
      final builder = ProjectUiRegistry.resolve('led_module');
      expect(builder, isNotNull);
    });

    test('returns null for unknown project type', () {
      final builder = ProjectUiRegistry.resolve('unknown_device_xyz');
      expect(builder, isNull);
    });

    test('returns null for empty string', () {
      final builder = ProjectUiRegistry.resolve('');
      expect(builder, isNull);
    });

    test('registeredTypes contains led_controller', () {
      expect(ProjectUiRegistry.registeredTypes, contains('led_controller'));
    });

    test('registeredTypes contains led_module', () {
      expect(ProjectUiRegistry.registeredTypes, contains('led_module'));
    });

    test('registeredTypes does not contain unknown types', () {
      expect(ProjectUiRegistry.registeredTypes, isNot(contains('robot_dog')));
    });

    testWidgets('led_controller builder produces LedControllerPanel', (
      tester,
    ) async {
      final builder = ProjectUiRegistry.resolve('led_controller')!;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Builder(builder: (context) => builder(context, 'stub-001')),
            ),
          ),
        ),
      );
      expect(find.byType(LedControllerPanel), findsOneWidget);
    });

    testWidgets('led_module builder produces LedControllerPanel', (
      tester,
    ) async {
      final builder = ProjectUiRegistry.resolve('led_module')!;
      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(
              body: Builder(builder: (context) => builder(context, 'stub-001')),
            ),
          ),
        ),
      );
      expect(find.byType(LedControllerPanel), findsOneWidget);
    });
  });
}
