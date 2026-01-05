import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Common test helpers and utilities for testing core_shared package
class TestHelpers {
  /// Creates a test widget with MaterialApp wrapper
  static Widget createTestWidget(Widget child) {
    return MaterialApp(home: Scaffold(body: child));
  }

  /// Creates a test widget with MaterialApp and Theme wrapper
  static Widget createTestWidgetWithTheme(Widget child, ThemeData theme) {
    return MaterialApp(
      theme: theme,
      home: Scaffold(body: child),
    );
  }

  /// Helper to pump widget and wait for frame
  static Future<void> pumpAndSettleWidget(
    WidgetTester tester,
    Widget widget,
  ) async {
    await tester.pumpWidget(createTestWidget(widget));
    await tester.pumpAndSettle();
  }

  /// Helper to create a BuildContext for testing
  static BuildContext createTestContext(WidgetTester tester) {
    return tester.element(find.byType(MaterialApp));
  }
}
