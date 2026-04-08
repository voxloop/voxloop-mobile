import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voxloop_mobile/features/led_controller/presentation/widgets/effect_chip.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget buildTestWidget(Widget child) {
    return MaterialApp(home: Scaffold(body: child));
  }

  group('EffectChip', () {
    testWidgets('renders FilterChip', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(EffectChip(
          effectKey: 'rainbow',
          label: 'Regenbogen',
          icon: Icons.auto_awesome,
          isSelected: false,
          enabled: true,
          onSelected: (_) {},
        )),
      );
      expect(find.byType(FilterChip), findsOneWidget);
    });

    testWidgets('shows label text', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(EffectChip(
          effectKey: 'rainbow',
          label: 'Regenbogen',
          icon: Icons.auto_awesome,
          isSelected: false,
          enabled: true,
          onSelected: (_) {},
        )),
      );
      expect(find.text('Regenbogen'), findsOneWidget);
    });

    testWidgets('shows icon', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(EffectChip(
          effectKey: 'rainbow',
          label: 'Regenbogen',
          icon: Icons.auto_awesome,
          isSelected: false,
          enabled: true,
          onSelected: (_) {},
        )),
      );
      expect(find.byIcon(Icons.auto_awesome), findsOneWidget);
    });

    testWidgets('when selected, FilterChip.selected is true', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(EffectChip(
          effectKey: 'rainbow',
          label: 'Regenbogen',
          icon: Icons.auto_awesome,
          isSelected: true,
          enabled: true,
          onSelected: (_) {},
        )),
      );
      final chip = tester.widget<FilterChip>(find.byType(FilterChip));
      expect(chip.selected, isTrue);
    });

    testWidgets('when not selected, FilterChip.selected is false',
        (tester) async {
      await tester.pumpWidget(
        buildTestWidget(EffectChip(
          effectKey: 'rainbow',
          label: 'Regenbogen',
          icon: Icons.auto_awesome,
          isSelected: false,
          enabled: true,
          onSelected: (_) {},
        )),
      );
      final chip = tester.widget<FilterChip>(find.byType(FilterChip));
      expect(chip.selected, isFalse);
    });

    testWidgets('tap calls onSelected callback', (tester) async {
      bool callbackCalled = false;
      bool? callbackValue;

      await tester.pumpWidget(
        buildTestWidget(EffectChip(
          effectKey: 'rainbow',
          label: 'Regenbogen',
          icon: Icons.auto_awesome,
          isSelected: false,
          enabled: true,
          onSelected: (val) {
            callbackCalled = true;
            callbackValue = val;
          },
        )),
      );

      await tester.tap(find.byType(FilterChip));
      await tester.pump();

      expect(callbackCalled, isTrue);
      expect(callbackValue, isTrue); // selecting an unselected chip
    });

    testWidgets('when disabled, onSelected is null', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(EffectChip(
          effectKey: 'rainbow',
          label: 'Regenbogen',
          icon: Icons.auto_awesome,
          isSelected: false,
          enabled: false,
          onSelected: (_) {},
        )),
      );
      final chip = tester.widget<FilterChip>(find.byType(FilterChip));
      expect(chip.onSelected, isNull);
    });
  });
}
