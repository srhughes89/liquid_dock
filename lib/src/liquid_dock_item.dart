import 'package:flutter/widgets.dart';

/// One destination in a [LiquidDock].
///
/// The label is both the visible text and the default semantics label.
/// [icon] and [selectedIcon] are supplied by the application, so the package
/// does not depend on a particular icon font.
@immutable
class LiquidDockItem {
  /// Creates a destination.
  const LiquidDockItem({
    required this.label,
    required this.icon,
    this.selectedIcon,
    this.semanticLabel,
  });

  /// Visible label. Also used for semantics when [semanticLabel] is null.
  final String label;

  /// Icon shown when this destination is not selected.
  final Widget icon;

  /// Icon shown when this destination is selected.
  ///
  /// Falls back to [icon] when null.
  final Widget? selectedIcon;

  /// Screen-reader label. Falls back to [label].
  final String? semanticLabel;

  /// Label exposed to semantics.
  String get semanticsLabel => semanticLabel ?? label;
}
