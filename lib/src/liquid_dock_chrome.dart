import 'package:flutter/widgets.dart';

import 'liquid_dock_configuration.dart';

/// Tells a slot which renderer is active.
class LiquidDockChrome extends InheritedWidget {
  /// Creates a chrome description.
  const LiquidDockChrome({
    super.key,
    required this.style,
    required super.child,
  });

  /// Renderer currently painting the dock.
  final LiquidDockStyle style;

  /// The style above [context], or glass when no dock is present.
  static LiquidDockStyle styleOf(BuildContext context) {
    final chrome = context
        .dependOnInheritedWidgetOfExactType<LiquidDockChrome>();
    return chrome?.style ?? LiquidDockStyle.glass;
  }

  @override
  bool updateShouldNotify(LiquidDockChrome oldWidget) {
    return oldWidget.style != style;
  }
}
