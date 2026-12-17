import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../liquid_dock_theme.dart';

/// Rounded dock surface used by both renderers.
///
/// Glass passes a positive [sigma] and a translucent fill. Plain and the
/// opaque fallback pass a sigma of zero, which skips the backdrop filter.
class DockPlate extends StatelessWidget {
  /// Creates a plate.
  const DockPlate({
    super.key,
    required this.theme,
    required this.sigma,
    required this.color,
    required this.child,
    this.borderColor,
  });

  /// Tokens for radius, border, and shadow.
  final LiquidDockTheme theme;

  /// Backdrop blur. Zero skips the filter.
  final double sigma;

  /// Fill painted over the blur, or the only fill when blur is skipped.
  final Color color;

  /// Border color. Falls back to the theme border.
  final Color? borderColor;

  /// Cluster or accessory content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(theme.radius);
    final border = Border.all(
      color: borderColor ?? theme.borderColor,
      width: theme.borderWidth,
    );
    final shadows = theme.shadowBlur <= 0
        ? const <BoxShadow>[]
        : <BoxShadow>[
            BoxShadow(
              color: theme.shadowColor,
              blurRadius: theme.shadowBlur,
              offset: theme.shadowOffset,
            ),
          ];
    final fill = DecoratedBox(
      decoration: BoxDecoration(
        color: color,
        borderRadius: radius,
        border: border,
      ),
      child: child,
    );
    if (theme.opaque || sigma <= 0) {
      return DecoratedBox(
        decoration: BoxDecoration(borderRadius: radius, boxShadow: shadows),
        child: fill,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: radius, boxShadow: shadows),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: fill,
        ),
      ),
    );
  }
}
