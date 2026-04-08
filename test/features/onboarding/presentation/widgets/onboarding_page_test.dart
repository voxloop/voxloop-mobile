import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voxloop_mobile/features/onboarding/presentation/widgets/onboarding_page.dart';

void main() {
  setUp(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Widget buildTestWidget({List<Widget>? children}) {
    return MaterialApp(
      home: Scaffold(
        body: OnboardingPage(
          icon: Icons.rocket_launch_outlined,
          heading: 'Test Heading',
          body: 'Test body text',
          children: children,
        ),
      ),
    );
  }

  group('OnboardingPage', () {
    testWidgets('renders icon', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.byIcon(Icons.rocket_launch_outlined), findsOneWidget);
    });

    testWidgets('renders heading text', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Test Heading'), findsOneWidget);
    });

    testWidgets('renders body text', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Test body text'), findsOneWidget);
    });

    testWidgets('renders optional children when provided',
        (tester) async {
      await tester.pumpWidget(buildTestWidget(
        children: [const Text('Extra child')],
      ));
      expect(find.text('Extra child'), findsOneWidget);
    });

    testWidgets('does not render children placeholder when null',
        (tester) async {
      await tester.pumpWidget(buildTestWidget());
      expect(find.text('Extra child'), findsNothing);
    });
  });
}
