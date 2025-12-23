import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class SemanticsUtils {
  static Widget mergeSemantics({required Widget child}) {
    return MergeSemantics(child: child);
  }

  static Widget excludeSemantics({required Widget child, required bool excluding}) {
    return ExcludeSemantics(child: child, excluding: excluding);
  }

  /// Wraps a widget with semantic label
  static Widget label({
    required Widget child,
    required String label,
    String? hint,
  }) {
    return Semantics(
      label: label,
      hint: hint,
      child: child,
    );
  }

  static Widget button({
    required Widget child,
    required String label,
    VoidCallback? onTap,
    bool enabled = true,
  }) {
    return Semantics(
      button: true,
      label: label,
      enabled: enabled,
      onTap: onTap,
      child: child,
    );
  }
}
