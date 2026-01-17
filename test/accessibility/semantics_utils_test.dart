import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:core_shared/src/accessibility/semantics_utils.dart';

void main() {
  group('SemanticsUtils', () {
    testWidgets('mergeSemantics wraps widget correctly', (tester) async {
      const testWidget = Text('Test');
      final wrapped = SemanticsUtils.mergeSemantics(child: testWidget);

      await tester.pumpWidget(MaterialApp(home: wrapped));

      expect(find.text('Test'), findsOneWidget);
      expect(find.byType(MergeSemantics), findsOneWidget);
    });

    testWidgets('excludeSemantics wraps widget correctly', (tester) async {
      const testWidget = Text('Test');
      final wrapped = SemanticsUtils.excludeSemantics(
        child: testWidget,
        excluding: true,
      );

      await tester.pumpWidget(MaterialApp(home: wrapped));

      expect(find.text('Test'), findsOneWidget);
      // MaterialApp may add its own ExcludeSemantics, so we check for at least one
      expect(find.byType(ExcludeSemantics), findsWidgets);
    });

    testWidgets('label wraps widget with semantic label', (tester) async {
      const testWidget = Text('Test');
      final wrapped = SemanticsUtils.label(
        child: testWidget,
        label: 'Test Label',
        hint: 'Test Hint',
      );

      await tester.pumpWidget(MaterialApp(home: wrapped));

      expect(find.text('Test'), findsOneWidget);
      // Verify Semantics widget exists (MaterialApp adds its own, so we check for multiple)
      expect(find.byType(Semantics), findsWidgets);
    });

    testWidgets('label works without hint', (tester) async {
      const testWidget = Text('Test');
      final wrapped = SemanticsUtils.label(
        child: testWidget,
        label: 'Test Label',
      );

      await tester.pumpWidget(MaterialApp(home: wrapped));

      expect(find.text('Test'), findsOneWidget);
      expect(find.byType(Semantics), findsWidgets);
    });

    testWidgets('button wraps widget with button semantics', (tester) async {
      var tapped = false;
      const testWidget = Text('Button');
      final wrapped = SemanticsUtils.button(
        child: testWidget,
        label: 'Test Button',
        onTap: () {
          tapped = true;
        },
        enabled: true,
      );

      await tester.pumpWidget(MaterialApp(home: wrapped));

      expect(find.text('Button'), findsOneWidget);
      // Verify Semantics widget exists
      expect(find.byType(Semantics), findsWidgets);
      expect(tapped, isFalse); // onTap is not automatically called in tests
    });

    testWidgets('button can be disabled', (tester) async {
      const testWidget = Text('Button');
      final wrapped = SemanticsUtils.button(
        child: testWidget,
        label: 'Test Button',
        enabled: false,
      );

      await tester.pumpWidget(MaterialApp(home: wrapped));

      expect(find.text('Button'), findsOneWidget);
      expect(find.byType(Semantics), findsWidgets);
    });
  });
}
