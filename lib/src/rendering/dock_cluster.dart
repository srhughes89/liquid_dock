import 'package:flutter/widgets.dart';

import '../liquid_dock_configuration.dart';
import '../liquid_dock_controller.dart';
import '../liquid_dock_item.dart';
import '../liquid_dock_metrics.dart';
import '../liquid_dock_motion.dart';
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
    required this.motion,
    this.borderColor,
    this.borderWidth,
    this.shadowBlur,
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

  /// Border color override. Null uses the theme.
  final Color? borderColor;

  /// Border width override. Null uses the theme.
  final double? borderWidth;

  /// Shadow blur override. Null uses the theme.
  final double? shadowBlur;

  /// Indicator duration after reduced motion is applied.
  final LiquidDockMotion motion;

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
      borderColor: borderColor,
      borderWidth: borderWidth,
      shadowBlur: shadowBlur,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (selectedSlot >= 0 &&
              !controller.trailingSelected &&
              !(presentation == LiquidDockClusterPresentation.compact &&
                  theme.compactIndicator == LiquidDockCompactIndicator.hidden))
            _Indicator(
              slot: selectedSlot,
              count: indexes.length,
              theme: theme,
              duration: motion.indicator,
            ),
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

class _Indicator extends StatefulWidget {
  const _Indicator({
    required this.slot,
    required this.count,
    required this.theme,
    required this.duration,
  });

  final int slot;
  final int count;
  final LiquidDockTheme theme;
  final Duration duration;

  @override
  State<_Indicator> createState() => _IndicatorState();
}

class _IndicatorState extends State<_Indicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late double _from;
  late double _to;

  @override
  void initState() {
    super.initState();
    _from = widget.slot.toDouble();
    _to = _from;
    _controller = AnimationController(
      vsync: this,
      value: 1,
      duration: widget.duration,
    );
  }

  @override
  void didUpdateWidget(_Indicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller.duration = widget.duration;
    if (widget.slot.toDouble() == _to) {
      return;
    }
    _from = _position;
    _to = widget.slot.toDouble();
    if (widget.duration == Duration.zero) {
      _controller.value = 1;
      return;
    }
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double get _position {
    final t = widget.theme.indicatorCurve.transform(_controller.value);
    return _from + (_to - _from) * t;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth <= 0 || constraints.maxHeight <= 0) {
              return const SizedBox.shrink();
            }
            final slotWidth = constraints.maxWidth / widget.count;
            final direction = Directionality.of(context);
            final visual = direction == TextDirection.rtl
                ? widget.count - 1 - _position
                : _position;
            final inset = widget.theme.indicatorInset;
            final availableHeight = (constraints.maxHeight - inset * 2).clamp(
              0.0,
              constraints.maxHeight,
            );
            final height = widget.theme.indicatorHeight.clamp(
              0.0,
              availableHeight,
            );
            final width = (slotWidth - inset * 2).clamp(0.0, slotWidth);
            final top = (constraints.maxHeight - height) / 2;
            return Stack(
              children: [
                Positioned(
                  key: DockCluster.indicatorKey,
                  left: slotWidth * visual + inset,
                  width: width,
                  top: top,
                  height: height,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: widget.theme.indicatorGradient == null
                          ? widget.theme.resolvedIndicatorColor
                          : null,
                      gradient: widget.theme.indicatorGradient,
                      borderRadius: BorderRadius.circular(
                        widget.theme.indicatorRadius,
                      ),
                      border: Border.all(
                        color: widget.theme.resolvedIndicatorBorder,
                        width: widget.theme.resolvedIndicatorBorderWidth,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
