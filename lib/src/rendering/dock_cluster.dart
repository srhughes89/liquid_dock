import 'package:flutter/widgets.dart';

import '../liquid_dock_configuration.dart';
import '../liquid_dock_controller.dart';
import '../liquid_dock_item.dart';
import '../liquid_dock_metrics.dart';
import '../liquid_dock_theme.dart';
import 'dock_destination.dart';
import 'dock_plate.dart';

/// Navigation cluster shared by the plain and glass renderers.
class DockCluster extends StatelessWidget {
  /// Creates a cluster.
  const DockCluster({
    super.key,
    required this.items,
    required this.controller,
    required this.theme,
    required this.metrics,
    required this.labelVisibility,
    required this.sigma,
    required this.fill,
  });

  /// Destinations in order.
  final List<LiquidDockItem> items;

  /// Selection state for this dock.
  final LiquidDockController controller;

  /// Visual tokens.
  final LiquidDockTheme theme;

  /// Resolved geometry.
  final LiquidDockMetrics metrics;

  /// Which labels are painted.
  final LiquidDockLabelVisibility labelVisibility;

  /// Blur sigma. Plain rendering passes zero.
  final double sigma;

  /// Fill painted on the plate.
  final Color fill;

  /// Key for the selection indicator. Widget tests use this.
  static const indicatorKey = Key('liquid-dock-selection-indicator');

  @override
  Widget build(BuildContext context) {
    final presentation = controller.clusterPresentation;
    if (presentation == LiquidDockClusterPresentation.hidden) {
      return const SizedBox.shrink();
    }
    final showLabel = switch (labelVisibility) {
      LiquidDockLabelVisibility.iconsOnly => false,
      LiquidDockLabelVisibility.always => true,
      LiquidDockLabelVisibility.whenExpanded =>
        presentation == LiquidDockClusterPresentation.expanded,
    };
    final indexes = presentation == LiquidDockClusterPresentation.compact
        ? <int>[controller.selectedIndex]
        : List<int>.generate(items.length, (index) => index);
    final selectedSlot = indexes.indexOf(controller.selectedIndex);
    return DockPlate(
      theme: theme,
      sigma: sigma,
      color: fill,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (selectedSlot >= 0 && !controller.trailingSelected)
            _Indicator(slot: selectedSlot, count: indexes.length, theme: theme),
          Row(
            children: [
              for (final index in indexes)
                Expanded(
                  child: DockDestination(
                    item: items[index],
                    selected:
                        index == controller.selectedIndex &&
                        !controller.trailingSelected,
                    showLabel: showLabel,
                    theme: theme,
                    labelLines: metrics.labelLines,
                    onActivate: () => _activate(index),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _activate(int index) {
    final presentation = controller.clusterPresentation;
    final alreadySelected =
        controller.selectedIndex == index && !controller.trailingSelected;
    if (presentation == LiquidDockClusterPresentation.compact &&
        alreadySelected) {
      controller.expand();
      return;
    }
    controller.selectItem(index);
    if (presentation == LiquidDockClusterPresentation.compact) {
      controller.expand();
    }
  }
}

class _Indicator extends StatelessWidget {
  const _Indicator({
    required this.slot,
    required this.count,
    required this.theme,
  });

  final int slot;
  final int count;
  final LiquidDockTheme theme;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= 0 || constraints.maxHeight <= 0) {
          return const SizedBox.shrink();
        }
        final slotWidth = constraints.maxWidth / count;
        final visualSlot = Directionality.of(context) == TextDirection.rtl
            ? count - 1 - slot
            : slot;
        final verticalInset = constraints.maxHeight > 8 ? 8.0 : 0.0;
        final height = theme.indicatorHeight.clamp(
          0,
          constraints.maxHeight - verticalInset,
        );
        final top = (constraints.maxHeight - height) / 2;
        return Stack(
          children: [
            Positioned(
              key: DockCluster.indicatorKey,
              left: slotWidth * visualSlot + 4,
              width: (slotWidth - 8).clamp(0, slotWidth),
              top: top.toDouble(),
              height: height.toDouble(),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.resolvedIndicatorColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(theme.indicatorRadius),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
