import 'package:flutter/widgets.dart';

import '../liquid_dock_configuration.dart';
import '../liquid_dock_controller.dart';
import '../liquid_dock_item.dart';
import '../liquid_dock_metrics.dart';
import '../liquid_dock_theme.dart';
import 'dock_destination.dart';
import 'dock_row.dart';

/// Full-width traditional navigation bar.
///
/// Plain mode uses this instead of the floating dock. Destinations are even,
/// icons sit above labels, and there is no selection circle or floating pill.
class TraditionalBar extends StatelessWidget {
  /// Creates a traditional bar.
  const TraditionalBar({
    super.key,
    required this.items,
    required this.controller,
    required this.theme,
    required this.metrics,
    required this.labelVisibility,
    required this.background,
    this.safeInset = 0,
    this.trailing,
    this.trailingPaintsDestinationCell = false,
    this.top,
    this.destinations,
  });

  /// Destinations, distributed evenly.
  final List<LiquidDockItem> items;

  /// Selection. Scroll collapse is ignored by this bar.
  final LiquidDockController controller;

  /// Colors and type.
  final LiquidDockTheme theme;

  /// Bar and accessory heights.
  final LiquidDockMetrics metrics;

  /// When labels are painted.
  final LiquidDockLabelVisibility labelVisibility;

  /// Bar fill, including any configured transparency.
  final Color background;

  /// System gesture inset painted inside the bar, below the destinations.
  final double safeInset;

  /// Extra destination cell. Null omits it.
  final Widget? trailing;

  /// True when [trailing] already paints a destination cell, as Search does.
  final bool trailingPaintsDestinationCell;

  /// Rectangular accessory above the bar. Null omits it.
  final Widget? top;

  /// Replaces the destination row when the application supplies one.
  final Widget? destinations;

  @override
  Widget build(BuildContext context) {
    final showLabels = labelVisibility != LiquidDockLabelVisibility.iconsOnly;
    final row =
        destinations ??
        Row(
          key: DockRow.rowKey,
          children: [
            for (var index = 0; index < items.length; index++)
              Expanded(
                child: DockDestination(
                  item: items[index],
                  selected:
                      !controller.trailingSelected &&
                      controller.selectedIndex == index,
                  showLabel: showLabels,
                  theme: theme,
                  labelLines: metrics.labelLines,
                  onActivate: () => controller.selectItem(index),
                ),
              ),
            if (trailing != null)
              Expanded(
                child: trailingPaintsDestinationCell
                    ? trailing!
                    : _PlainTrailingCell(
                        selected: controller.trailingSelected,
                        showLabel: showLabels,
                        theme: theme,
                        labelLines: metrics.labelLines,
                        child: trailing!,
                      ),
              ),
          ],
        );
    return ColoredBox(
      key: const Key('liquid-dock-plain-bar'),
      color: background,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (top != null)
            SizedBox(
              width: double.infinity,
              height: theme.topAccessoryHeight,
              child: top,
            ),
          SizedBox(
            height: metrics.clusterExtent,
            width: double.infinity,
            child: row,
          ),
          if (safeInset > 0) SizedBox(height: safeInset),
        ],
      ),
    );
  }
}

/// Hosts a generic trailing widget as a Plain destination cell.
///
/// Search paints its own cell. Other trailing widgets keep their callbacks and
/// are aligned with the destination icons, spacing, and optional label band.
class _PlainTrailingCell extends StatelessWidget {
  const _PlainTrailingCell({
    required this.selected,
    required this.showLabel,
    required this.theme,
    required this.labelLines,
    required this.child,
  });

  final bool selected;
  final bool showLabel;
  final LiquidDockTheme theme;
  final int labelLines;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final color = selected ? theme.selectedColor : theme.unselectedColor;
    final labelColor = selected ? theme.selectedColor : theme.labelColor;
    final hosted = IconTheme(
      data: IconThemeData(
        color: color,
        size: selected ? theme.selectedIconSize : theme.iconSize,
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(
          color: labelColor,
          fontSize: theme.labelFontSize,
          height: theme.labelHeight,
          fontWeight: selected ? theme.labelWeight : FontWeight.w500,
        ),
        child: child,
      ),
    );
    if (!showLabel) {
      return hosted;
    }
    final labelExtent = theme.labelFontSize * theme.labelHeight * labelLines;
    return Column(
      children: [
        Expanded(child: hosted),
        SizedBox(height: theme.iconLabelGap),
        SizedBox(height: labelExtent),
      ],
    );
  }
}
