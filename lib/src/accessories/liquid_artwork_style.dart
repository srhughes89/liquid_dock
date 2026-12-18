import 'package:flutter/widgets.dart';

import '../liquid_dock_unset.dart';

/// Colors supplied by the application for one piece of artwork.
///
/// Plain mode uses these values when they are present. Missing fields fall
/// back to the dock theme. Liquid mode ignores this object, so an application
/// can leave it attached while the user switches styles.
///
/// The library does not read pixels from an image. A future content service
/// can fill [background], [foreground], [subtitle], [accent], and [gradient].
@immutable
class LiquidArtworkStyle {
  /// Creates an artwork palette.
  const LiquidArtworkStyle({
    this.background,
    this.foreground,
    this.subtitle,
    this.accent,
    this.gradient,
  });

  /// Plain accessory fill. Null uses the theme's plain background.
  final Color? background;

  /// Title and icon color. Null uses a contrast color for the fill.
  final Color? foreground;

  /// Subtitle color. Null uses the foreground at reduced emphasis.
  final Color? subtitle;

  /// Accent for progress and actions that do not set their own color.
  final Color? accent;

  /// Optional fill gradient. When set, it replaces the solid [background].
  final Gradient? gradient;

  /// A copy with the given fields replaced.
  ///
  /// Omit a field to keep it. Pass null to clear it.
  LiquidArtworkStyle copyWith({
    Object? background = liquidDockUnset,
    Object? foreground = liquidDockUnset,
    Object? subtitle = liquidDockUnset,
    Object? accent = liquidDockUnset,
    Object? gradient = liquidDockUnset,
  }) {
    return LiquidArtworkStyle(
      background: liquidDockCopy(background, this.background),
      foreground: liquidDockCopy(foreground, this.foreground),
      subtitle: liquidDockCopy(subtitle, this.subtitle),
      accent: liquidDockCopy(accent, this.accent),
      gradient: liquidDockCopy(gradient, this.gradient),
    );
  }

  /// Whether every visual field is absent.
  bool get isEmpty =>
      background == null &&
      foreground == null &&
      subtitle == null &&
      accent == null &&
      gradient == null;
}
