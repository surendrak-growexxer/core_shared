import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/extensions/context_extensions.dart';
import '../utils/test_helpers.dart';

void main() {
  group('ContextExtensions', () {
    testWidgets('theme returns ThemeData', (tester) async {
      final theme = ThemeData.light();
      final widget = TestHelpers.createTestWidgetWithTheme(
        Builder(
          builder: (context) {
            expect(context.theme, isA<ThemeData>());
            expect(context.theme.brightness, equals(theme.brightness));
            return const SizedBox();
          },
        ),
        theme,
      );

      await tester.pumpWidget(widget);
    });

    testWidgets('textTheme returns TextTheme', (tester) async {
      final theme = ThemeData.light();
      final widget = TestHelpers.createTestWidgetWithTheme(
        Builder(
          builder: (context) {
            expect(context.textTheme, isA<TextTheme>());
            expect(context.textTheme.bodyLarge, isNotNull);
            return const SizedBox();
          },
        ),
        theme,
      );

      await tester.pumpWidget(widget);
    });

    testWidgets('colors returns ColorScheme', (tester) async {
      final theme = ThemeData.light();
      final widget = TestHelpers.createTestWidgetWithTheme(
        Builder(
          builder: (context) {
            expect(context.colors, isA<ColorScheme>());
            expect(
              context.colors.brightness,
              equals(theme.colorScheme.brightness),
            );
            return const SizedBox();
          },
        ),
        theme,
      );

      await tester.pumpWidget(widget);
    });

    testWidgets('mediaQuery returns MediaQueryData', (tester) async {
      final widget = TestHelpers.createTestWidget(
        Builder(
          builder: (context) {
            expect(context.mediaQuery, isA<MediaQueryData>());
            return const SizedBox();
          },
        ),
      );

      await tester.pumpWidget(widget);
    });

    testWidgets('screenSize returns Size', (tester) async {
      const testSize = Size(400, 800);
      final widget = MediaQuery(
        data: MediaQueryData(size: testSize),
        child: TestHelpers.createTestWidget(
          Builder(
            builder: (context) {
              expect(context.screenSize, equals(testSize));
              return const SizedBox();
            },
          ),
        ),
      );

      await tester.pumpWidget(widget);
    });

    testWidgets('screenWidth returns width', (tester) async {
      const testSize = Size(400, 800);
      final widget = MediaQuery(
        data: MediaQueryData(size: testSize),
        child: TestHelpers.createTestWidget(
          Builder(
            builder: (context) {
              expect(context.screenWidth, equals(400));
              return const SizedBox();
            },
          ),
        ),
      );

      await tester.pumpWidget(widget);
    });

    testWidgets('screenHeight returns height', (tester) async {
      const testSize = Size(400, 800);
      final widget = MediaQuery(
        data: MediaQueryData(size: testSize),
        child: TestHelpers.createTestWidget(
          Builder(
            builder: (context) {
              expect(context.screenHeight, equals(800));
              return const SizedBox();
            },
          ),
        ),
      );

      await tester.pumpWidget(widget);
    });

    testWidgets('padding returns EdgeInsets', (tester) async {
      final widget = TestHelpers.createTestWidget(
        Builder(
          builder: (context) {
            expect(context.padding, isA<EdgeInsets>());
            return const SizedBox();
          },
        ),
      );

      await tester.pumpWidget(widget);
    });

    testWidgets('isLandscape returns true for landscape', (tester) async {
      final widget = MediaQuery(
        data: const MediaQueryData(size: Size(800, 400)),
        child: TestHelpers.createTestWidget(
          Builder(
            builder: (context) {
              expect(context.isLandscape, isTrue);
              return const SizedBox();
            },
          ),
        ),
      );

      await tester.pumpWidget(widget);
    });

    testWidgets('isPortrait returns true for portrait', (tester) async {
      final widget = MediaQuery(
        data: const MediaQueryData(size: Size(400, 800)),
        child: TestHelpers.createTestWidget(
          Builder(
            builder: (context) {
              expect(context.isPortrait, isTrue);
              return const SizedBox();
            },
          ),
        ),
      );

      await tester.pumpWidget(widget);
    });

    testWidgets('showSnackBar displays snackbar', (tester) async {
      BuildContext? testContext;
      final widget = TestHelpers.createTestWidget(
        Builder(
          builder: (context) {
            testContext = context;
            return const SizedBox();
          },
        ),
      );

      await tester.pumpWidget(widget);
      await tester.pump();

      // Call showSnackBar after build is complete
      testContext!.showSnackBar('Test message');
      await tester.pump();

      expect(find.text('Test message'), findsOneWidget);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('showSnackBar with error displays red snackbar', (
      tester,
    ) async {
      BuildContext? testContext;
      final widget = TestHelpers.createTestWidget(
        Builder(
          builder: (context) {
            testContext = context;
            return const SizedBox();
          },
        ),
      );

      await tester.pumpWidget(widget);
      await tester.pump();

      // Call showSnackBar after build is complete
      testContext!.showSnackBar('Error message', isError: true);
      await tester.pump();

      expect(find.text('Error message'), findsOneWidget);
      final snackBar = tester.widget<SnackBar>(find.byType(SnackBar));
      expect(snackBar.backgroundColor, equals(Colors.red));
    });
  });
}
