import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:onneai_app/controllers/color_controller.dart';
import 'package:onneai_app/widgets/radius_indicator.dart';

void main() {
  group('RadiusIndicator Widget Tests', () {
    setUp(() {
      // Initialize GetX controller for testing
      Get.put(ColorController());
    });

    tearDown(() {
      // Clean up GetX controllers after each test
      Get.reset();
    });

    Widget createTestWidget(Widget child) {
      return GetMaterialApp(
        home: Scaffold(
          body: child,
        ),
      );
    }

    testWidgets('should not render when radius is null and forceShow is false', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const RadiusIndicator(
            currentRadius: null,
            resultCount: 10,
            forceShow: false,
          ),
        ),
      );

      expect(find.byType(RadiusIndicator), findsOneWidget);
      expect(find.text('Within'), findsNothing);
    });

    testWidgets('should render when radius is provided', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const RadiusIndicator(
            currentRadius: 50.0,
            resultCount: 25,
          ),
        ),
      );

      expect(find.byType(RadiusIndicator), findsOneWidget);
      expect(find.byType(RichText), findsOneWidget);
      expect(find.byIcon(Icons.location_on_rounded), findsOneWidget);

      // Check that the text contains the expected content
      final richTextWidget = tester.widget<RichText>(find.byType(RichText));
      final textSpan = richTextWidget.text as TextSpan;
      final fullText = textSpan.toPlainText();
      expect(fullText.contains('Within 50 miles'), isTrue);
      expect(fullText.contains('25 results'), isTrue);
    });

    testWidgets('should show correct text for single result', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const RadiusIndicator(
            currentRadius: 100.0,
            resultCount: 1,
          ),
        ),
      );

      final richTextWidget = tester.widget<RichText>(find.byType(RichText));
      final textSpan = richTextWidget.text as TextSpan;
      final fullText = textSpan.toPlainText();
      expect(fullText.contains('Within 100 miles'), isTrue);
      expect(fullText.contains('1 result'), isTrue);
    });

    testWidgets('should show correct text for no results', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const RadiusIndicator(
            currentRadius: 200.0,
            resultCount: 0,
          ),
        ),
      );

      final richTextWidget = tester.widget<RichText>(find.byType(RichText));
      final textSpan = richTextWidget.text as TextSpan;
      final fullText = textSpan.toPlainText();
      expect(fullText.contains('Within 200 miles'), isTrue);
      expect(fullText.contains('No results'), isTrue);
    });

    testWidgets('should render when forceShow is true even with null radius', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const RadiusIndicator(
            currentRadius: null,
            resultCount: 5,
            forceShow: true,
          ),
        ),
      );

      final richTextWidget = tester.widget<RichText>(find.byType(RichText));
      final textSpan = richTextWidget.text as TextSpan;
      final fullText = textSpan.toPlainText();
      expect(fullText.contains('Default search'), isTrue);
      expect(fullText.contains('5 results'), isTrue);
    });

    testWidgets('should display location icon', (WidgetTester tester) async {
      await tester.pumpWidget(
        createTestWidget(
          const RadiusIndicator(
            currentRadius: 50.0,
            resultCount: 10,
          ),
        ),
      );

      expect(find.byIcon(Icons.location_on_rounded), findsOneWidget);
    });
  });
}
