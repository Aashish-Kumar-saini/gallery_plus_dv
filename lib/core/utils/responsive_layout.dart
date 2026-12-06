import 'package:flutter/material.dart';

/// Shared responsive layout helpers for adapting grids, spacing, and max
/// content widths across compact phones, standard phones, and tablets.
abstract final class ResponsiveLayout {
  static int mediaGridColumns(double width) {
    if (width >= 900) return 6;
    if (width >= 600) return 4;
    return 3;
  }

  static int albumGridColumns(double width) {
    if (width >= 900) return 4;
    if (width >= 600) return 3;
    return 2;
  }

  static Widget centeredConstrained({
    required Widget child,
    double maxWidth = 640,
  }) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
