import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// One accessory button owned by the application.
///
/// The icon, callback, and spoken label come from the caller. The package
/// does not decide what the action means. Visibility is separate for Plain,
/// expanded Liquid, and minimized Liquid.
@immutable
class LiquidAccessoryAction {
  /// Creates an action that is hidden while the dock is minimized.
  const LiquidAccessoryAction({
    required this.icon,
    required this.label,
    this.onPressed,
    this.iconSize = 24,
    this.color,
    this.enabled = true,
    this.showInPlain = true,
    this.showWhenExpanded = true,
    this.showWhenMinimized = false,
    this.tooltip,
    this.spacing,
  });

  /// Creates an action that stays available in every presentation.
  const LiquidAccessoryAction.primary({
    required this.icon,
    required this.label,
    this.onPressed,
    this.iconSize = 34,
    this.color,
    this.enabled = true,
    this.showInPlain = true,
    this.showWhenExpanded = true,
    this.tooltip,
    this.spacing,
  }) : showWhenMinimized = true;

  /// Icon or other mark. Its painted size is [iconSize].
  final Widget icon;

  /// Spoken name of the action.
  final String label;

  /// Called when the control is activated. Null leaves it inactive.
  final VoidCallback? onPressed;

  /// Painted glyph extent. The hit target is larger when the slot allows.
  final double iconSize;

  /// Glyph color. Null uses the accessory foreground or accent.
  final Color? color;

  /// Whether the control accepts activation.
  final bool enabled;

  /// Whether Plain mode shows the action.
  final bool showInPlain;

  /// Whether expanded Liquid mode shows the action.
  final bool showWhenExpanded;

  /// Whether minimized Liquid mode shows the action.
  final bool showWhenMinimized;

  /// Optional longer description.
  final String? tooltip;

  /// Gap before this action.
  ///
  /// Null uses [LiquidAccessoryStyle.spacing] for the first visible action
  /// and [LiquidAccessoryStyle.actionSpacing] for each later action.
  final double? spacing;

  /// Whether this presentation should paint the action.
  bool shows({required bool plain, required bool minimized}) {
    if (plain) {
      return showInPlain;
    }
    if (minimized) {
      return showWhenMinimized;
    }
    return showWhenExpanded;
  }
}

/// Paints [LiquidAccessoryAction] with a hit target independent of the glyph.
class LiquidAccessoryActionButton extends StatelessWidget {
  /// Creates a button for [action].
  const LiquidAccessoryActionButton({
    super.key,
    required this.action,
    required this.fallbackColor,
  });

  /// Action to paint.
  final LiquidAccessoryAction action;

  /// Color used when [LiquidAccessoryAction.color] is null.
  final Color fallbackColor;

  @override
  Widget build(BuildContext context) {
    final color = action.color ?? fallbackColor;
    final enabled = action.enabled && action.onPressed != null;
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : 48.0;
        final hit = math.min(48.0, math.max(0.0, available));
        final glyph = math.min(action.iconSize, hit);
        return Semantics(
          button: true,
          enabled: enabled,
          label: action.label,
          tooltip: action.tooltip,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: enabled ? action.onPressed : null,
            child: SizedBox(
              width: hit,
              height: hit,
              child: Center(
                child: IconTheme(
                  data: IconThemeData(color: color, size: glyph),
                  child: SizedBox.square(dimension: glyph, child: action.icon),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
