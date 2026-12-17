import 'package:flutter/widgets.dart';

import 'liquid_dock_theme.dart';

/// Animation durations after the platform reduced-motion setting is applied.
@immutable
class LiquidDockMotion {
  /// Creates a resolved motion value.
  const LiquidDockMotion({
    required this.minimize,
    required this.indicator,
    required this.reduced,
  });

  /// Duration of scroll and programmatic collapse changes.
  final Duration minimize;

  /// Duration of selection movement within the expanded cluster.
  final Duration indicator;

  /// Whether the surrounding [MediaQuery] disabled animations.
  final bool reduced;

  /// Resolves [theme] against [context].
  ///
  /// Missing media query data is treated as motion enabled. Reduced motion
  /// uses zero durations so later renderers can jump to the end state.
  static LiquidDockMotion resolve(BuildContext context, LiquidDockTheme theme) {
    final reduced = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (!reduced) {
      return LiquidDockMotion(
        minimize: theme.minimizeDuration,
        indicator: theme.indicatorDuration,
        reduced: false,
      );
    }
    return const LiquidDockMotion(
      minimize: Duration.zero,
      indicator: Duration.zero,
      reduced: true,
    );
  }
}
