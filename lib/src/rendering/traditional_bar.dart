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
            if (trailing != null) Expanded(child: trailing!),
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
