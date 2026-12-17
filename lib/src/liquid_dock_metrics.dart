import 'package:flutter/widgets.dart';

import 'liquid_dock_configuration.dart';
import 'liquid_dock_controller.dart';
import 'liquid_dock_theme.dart';

/// Heights produced by the single layout formula.
///
/// The foundation surface sizes itself from these values. Later renderers
/// must use the same formula so the reported clearance cannot drift from the
/// painted box. Keyboard insets are intentionally absent: a scaffold moves
/// its bottom slot above the keyboard, and an app that stacks the dock adds
/// the inset itself.
@immutable
class LiquidDockMetrics {
  /// Creates a metrics snapshot.
  const LiquidDockMetrics({
    required this.topSlotExtent,
    required this.clusterExtent,
    required this.trailingExtent,
    required this.bottomGap,
    required this.safeInsetInBox,
    required this.safeInsetInClearance,
    required this.labelLines,
    required this.scaledLabelSize,
  });

  /// Top accessory height including the gap below it. Zero when hidden.
  final double topSlotExtent;

  /// Navigation cluster height.
  final double clusterExtent;

  /// Trailing slot height. Matches [clusterExtent] in this version.
  final double trailingExtent;

  /// Gap under the cluster.
  final double bottomGap;

  /// Safe inset included inside the render box.
  final double safeInsetInBox;

  /// Safe inset added only to content clearance.
  final double safeInsetInClearance;

  /// Label lines reserved in the expanded cluster.
  final int labelLines;

  /// Label font size after the text scaler.
  final double scaledLabelSize;

  /// Height of the dock's render box.
  double get extent =>
      topSlotExtent + clusterExtent + bottomGap + safeInsetInBox;

  /// Bottom padding a scrollable needs when the body draws under the dock.
  double get contentClearance => extent + safeInsetInClearance;

  /// Computes metrics from explicit inputs.
  ///
  /// [keyboardInset] is accepted and ignored. It is part of the signature so
  /// callers can see that the dock does not fold the keyboard into its height.
  static LiquidDockMetrics resolve({
    required LiquidDockTheme theme,
    required LiquidDockClusterPresentation presentation,
    required bool topAccessoryVisible,
    double bottomSafeInset = 0,
    LiquidDockClearance clearance = LiquidDockClearance.reportSafeInset,
    TextScaler textScaler = TextScaler.noScaling,
    double keyboardInset = 0,
    LiquidDockLabelVisibility labelVisibility =
        LiquidDockLabelVisibility.whenExpanded,
  }) {
    if (keyboardInset.isNaN || keyboardInset < 0) {
      throw ArgumentError.value(
        keyboardInset,
        'keyboardInset',
        'Keyboard inset is not added to dock height',
      );
    }
    final scaledLabelSize = textScaler.scale(theme.labelFontSize);
    final labelLines = scaledLabelSize > theme.labelFontSize * 1.3 ? 2 : 1;
    final touchTarget = _touchTarget(theme, textScaler);
    final showLabels = switch (labelVisibility) {
      LiquidDockLabelVisibility.iconsOnly => false,
      LiquidDockLabelVisibility.always =>
        presentation != LiquidDockClusterPresentation.hidden,
      LiquidDockLabelVisibility.whenExpanded =>
        presentation == LiquidDockClusterPresentation.expanded,
    };
    final labelBlock = showLabels
        ? scaledLabelSize * theme.labelHeight * labelLines
        : 0.0;
    final preferredCluster =
        presentation == LiquidDockClusterPresentation.expanded
        ? theme.barHeight
        : (theme.barHeight - theme.collapsedInset).clamp(0, theme.barHeight);
    final clusterExtent = presentation == LiquidDockClusterPresentation.hidden
        ? touchTarget
        : _max(preferredCluster.toDouble(), touchTarget + labelBlock);
    final topSlotExtent = topAccessoryVisible
        ? _max(theme.topAccessoryHeight, touchTarget) + theme.topAccessoryGap
        : 0.0;
    final includeSafe = clearance == LiquidDockClearance.includeSafeInset;
    return LiquidDockMetrics(
      topSlotExtent: topSlotExtent,
      clusterExtent: clusterExtent,
      trailingExtent: clusterExtent,
      bottomGap: theme.bottomGap,
      safeInsetInBox: includeSafe ? bottomSafeInset : 0,
      safeInsetInClearance: includeSafe ? 0 : bottomSafeInset,
      labelLines: labelLines,
      scaledLabelSize: scaledLabelSize,
    );
  }

  static double _touchTarget(LiquidDockTheme theme, TextScaler scaler) {
    final scaled = theme.minTouchTarget * scaler.scale(1);
    if (scaled < theme.minTouchTarget) {
      return theme.minTouchTarget;
    }
    if (scaled > theme.maxTouchTarget) {
      return theme.maxTouchTarget;
    }
    return scaled;
  }

  static double _max(double a, double b) => a > b ? a : b;
}
