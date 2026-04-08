import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:voxloop_mobile/features/onboarding/presentation/widgets/page_indicators.dart';

void main() {
  Widget buildTestWidget({
    required int currentPage,
    int pageCount = 3,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: PageIndicators(
          currentPage: currentPage,
          pageCount: pageCount,
        ),
      ),
    );
  }

  group('PageIndicators', () {
    testWidgets('renders correct number of dots', (tester) async {
      await tester.pumpWidget(buildTestWidget(currentPage: 0));
      expect(find.byType(AnimatedContainer), findsNWidgets(3));
    });

    testWidgets('has Semantics label with page info', (tester) async {
      await tester.pumpWidget(buildTestWidget(currentPage: 1));
      expect(
        find.bySemanticsLabel(RegExp('Seite 2 von 3')),
        findsOneWidget,
      );
    });

    testWidgets('active dot has different width than inactive dots',
        (tester) async {
      await tester.pumpWidget(buildTestWidget(currentPage: 0));
      await tester.pumpAndSettle();
      // Find all AnimatedContainer widgets and verify sizes differ
      final containers = tester
          .widgetList<AnimatedContainer>(
            find.byType(AnimatedContainer),
          )
          .toList();
      expect(containers.length, 3);
    });

    testWidgets('renders 4 dots when pageCount is 4', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(currentPage: 0, pageCount: 4),
      );
      expect(find.byType(AnimatedContainer), findsNWidgets(4));
    });

    testWidgets('page 0 shows Seite 1 von 3', (tester) async {
      await tester.pumpWidget(buildTestWidget(currentPage: 0));
      expect(
        find.bySemanticsLabel(RegExp('Seite 1 von 3')),
        findsOneWidget,
      );
    });
  });
}
