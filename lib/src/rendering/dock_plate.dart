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
    this.borderWidth,
    this.shadowBlur,
  });

  /// Tokens for radius, border, and shadow.
  final LiquidDockTheme theme;

  /// Backdrop blur. Zero skips the filter.
  final double sigma;

  /// Fill painted over the blur, or the only fill when blur is skipped.
  final Color color;

  /// Border color. Falls back to the theme border.
  final Color? borderColor;

  /// Border width. Falls back to the theme width.
  final double? borderWidth;

  /// Shadow blur. Falls back to the theme shadow. Zero removes it.
  final double? shadowBlur;

  /// Cluster or accessory content.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(theme.radius);
    final border = Border.all(
      color: borderColor ?? theme.borderColor,
      width: borderWidth ?? theme.borderWidth,
    );
    final shadow = shadowBlur ?? theme.shadowBlur;
    final shadows = shadow <= 0
        ? const <BoxShadow>[]
        : <BoxShadow>[
            BoxShadow(
              color: theme.shadowColor,
              blurRadius: shadow,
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
    // Clip the glass and the content to the pill. The shadow stays outside
    // that clip so it can follow the same rounded outline.
    final Widget surface;
    if (theme.opaque || sigma <= 0) {
      surface = ClipRRect(borderRadius: radius, child: fill);
    } else {
      surface = ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: fill,
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: radius, boxShadow: shadows),
      child: surface,
    );
  }
}
