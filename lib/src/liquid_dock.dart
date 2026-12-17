import 'package:flutter/widgets.dart';

import 'liquid_dock_configuration.dart';
import 'liquid_dock_controller.dart';
import 'liquid_dock_item.dart';
import 'liquid_dock_metrics.dart';
import 'liquid_dock_motion.dart';
import 'liquid_dock_theme.dart';
import 'rendering/dock_cluster.dart';
import 'rendering/dock_plate.dart';

/// A bottom dock with one trailing slot and one top accessory slot.
///
/// Pass [controller] when the surrounding scroll view or another widget must
/// read or change selection. Omit it and the dock creates a controller, then
/// disposes that controller. Switching [style] does not change the controller's
/// selected destination or scroll collapse.
class LiquidDock extends StatefulWidget {
  /// Creates a dock.
  const LiquidDock({
    super.key,
    required this.items,
    this.controller,
    this.style = LiquidDockStyle.glass,
    this.minimize,
    this.trailingLayout = LiquidDockTrailingLayout.compactWhenSelected,
    this.theme,
    this.trailing,
    this.topAccessory,
    this.plainBuilder,
    this.labelVisibility = LiquidDockLabelVisibility.whenExpanded,
    this.clearance = LiquidDockClearance.reportSafeInset,
    this.scrollPolicy = const LiquidDockScrollPolicy(),
    this.onChanged,
    this.onMetrics,
  });

  /// Destinations, from start to end. Search may be one of these items.
  final List<LiquidDockItem> items;

  /// Selection and scroll state.
  ///
  /// When null, the dock creates and owns a controller. When non-null, the
  /// caller disposes it after removing the dock.
  final LiquidDockController? controller;

  /// Renderer family. Both families share [LiquidDockMetrics] in this version.
  final LiquidDockStyle style;

  /// Scroll-minimization override.
  ///
  /// Null leaves the controller value unchanged after the dock is created.
  /// A change to this field is written through to the controller.
  final LiquidDockMinimize? minimize;

  /// How a selected trailing accessory lays out the cluster.
  final LiquidDockTrailingLayout trailingLayout;

  /// Tokens. Null selects a light or dark preset from the ambient brightness.
  final LiquidDockTheme? theme;

  /// Trailing slot. The widget decides its own gestures and calls
  /// [LiquidDockController.selectTrailing] when it becomes the active control.
  final Widget? trailing;

  /// Slot above the cluster. Hidden when null.
  final Widget? topAccessory;

  /// Cluster replacement used only while [style] is [LiquidDockStyle.plain].
  final LiquidDockPlainBuilder? plainBuilder;

  /// When visual labels are painted. Semantics always use the full label.
  final LiquidDockLabelVisibility labelVisibility;

  /// How the bottom safe inset is split between the box and content clearance.
  final LiquidDockClearance clearance;

  /// Scroll policy copied onto a controller this dock creates.
  ///
  /// Ignored when [controller] is supplied.
  final LiquidDockScrollPolicy scrollPolicy;

  /// Called after controller state changes.
  final ValueChanged<LiquidDockSelection>? onChanged;

  /// Called when the resolved box or clearance changes.
  final ValueChanged<LiquidDockMetrics>? onMetrics;

  /// The controller attached above [context], if any.
  static LiquidDockController? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_LiquidDockScope>()
        ?.controller;
  }

  /// The controller attached above [context].
  static LiquidDockController of(BuildContext context) {
    final controller = maybeOf(context);
    assert(controller != null, 'No LiquidDockController found');
    return controller!;
  }

  @override
  State<LiquidDock> createState() => _LiquidDockState();
}

class _LiquidDockScope extends InheritedWidget {
  const _LiquidDockScope({required this.controller, required super.child});

  final LiquidDockController controller;

  @override
  bool updateShouldNotify(_LiquidDockScope oldWidget) {
    return oldWidget.controller != controller ||
        oldWidget.controller.selection != controller.selection;
  }
}

class _LiquidDockState extends State<LiquidDock> {
  LiquidDockController? _owned;
  LiquidDockMetrics? _lastMetrics;

  LiquidDockController get _controller => widget.controller ?? _owned!;

  @override
  void initState() {
    super.initState();
    assert(
      widget.items.length >= 2 && widget.items.length <= 5,
      'Liquid Dock supports 2 to 5 destinations',
    );
    if (widget.controller == null) {
      _owned = LiquidDockController(
        itemCount: widget.items.length,
        minimize: widget.minimize ?? LiquidDockMinimize.onScrollDown,
        trailingLayout: widget.trailingLayout,
        scrollPolicy: widget.scrollPolicy,
      );
    }
    _bind(_controller);
    _applyConfiguration(force: true);
  }

  @override
  void didUpdateWidget(LiquidDock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      final previousIndex = _controller.selectedIndex;
      final previousCollapsed = _controller.scrollCollapsed;
      final previousTrailing = _controller.trailingSelected;
      final previousExpanded = _controller.trailingExpanded;
      final previousMinimize = _controller.minimize;
      _unbind(oldWidget.controller ?? _owned!, disposeOwned: _owned != null);
      _owned = null;
      if (widget.controller == null) {
        final lastIndex = previousIndex >= widget.items.length
            ? widget.items.length - 1
            : previousIndex;
        _owned = LiquidDockController(
          itemCount: widget.items.length,
          initialIndex: lastIndex,
          initiallyCollapsed: previousCollapsed,
          minimize: widget.minimize ?? previousMinimize,
          trailingLayout: widget.trailingLayout,
          scrollPolicy: widget.scrollPolicy,
        );
        if (previousTrailing) {
          _owned!.selectTrailing(expanded: previousExpanded);
        }
      }
      _bind(_controller);
    }
    _applyConfiguration(force: oldWidget.controller != widget.controller);
    if (oldWidget.minimize != widget.minimize && widget.minimize != null) {
      _controller.setMinimize(widget.minimize!);
    }
    if (oldWidget.trailingLayout != widget.trailingLayout) {
      _controller.setTrailingLayout(widget.trailingLayout);
    }
  }

  @override
  void dispose() {
    _unbind(_controller, disposeOwned: _owned != null);
    super.dispose();
  }

  void _bind(LiquidDockController controller) {
    controller.attach();
    controller.addListener(_handleController);
  }

  void _unbind(LiquidDockController controller, {required bool disposeOwned}) {
    controller.removeListener(_handleController);
    controller.detach();
    if (disposeOwned) {
      controller.dispose();
      _owned = null;
    }
  }

  void _applyConfiguration({required bool force}) {
    _controller.bindItemCount(widget.items.length);
    if (force && widget.minimize != null) {
      _controller.setMinimize(widget.minimize!);
    }
    if (force) {
      _controller.setTrailingLayout(widget.trailingLayout);
    }
  }

  void _handleController() {
    if (!mounted) {
      return;
    }
    setState(() {});
    widget.onChanged?.call(_controller.selection);
  }

  @override
  Widget build(BuildContext context) {
    final brightness =
        MediaQuery.maybePlatformBrightnessOf(context) ?? Brightness.light;
    final theme = widget.theme ?? LiquidDockTheme.forBrightness(brightness);
    final textScaler =
        MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
    final safeInset = MediaQuery.maybePaddingOf(context)?.bottom ?? 0;
    final metrics = LiquidDockMetrics.resolve(
      theme: theme,
      presentation: _controller.clusterPresentation,
      topAccessoryVisible: widget.topAccessory != null,
      bottomSafeInset: safeInset,
      clearance: widget.clearance,
      textScaler: textScaler,
      labelVisibility: widget.labelVisibility,
    );
    if (_lastMetrics?.extent != metrics.extent ||
        _lastMetrics?.contentClearance != metrics.contentClearance) {
      _lastMetrics = metrics;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onMetrics?.call(metrics);
        }
      });
    }
    final motion = LiquidDockMotion.resolve(context, theme);
    final surface = _FoundationSurface(
      items: widget.items,
      controller: _controller,
      style: widget.style,
      theme: theme,
      metrics: metrics,
      motion: motion,
      trailing: widget.trailing,
      topAccessory: widget.topAccessory,
      plainBuilder: widget.plainBuilder,
      labelVisibility: widget.labelVisibility,
    );
    return _LiquidDockScope(
      controller: _controller,
      child: _DockTheme(theme: theme, child: surface),
    );
  }
}

class _DockTheme extends InheritedWidget {
  const _DockTheme({required this.theme, required super.child});

  final LiquidDockTheme theme;

  @override
  bool updateShouldNotify(_DockTheme oldWidget) => oldWidget.theme != theme;
}

class _FoundationSurface extends StatelessWidget {
  const _FoundationSurface({
    required this.items,
    required this.controller,
    required this.style,
    required this.theme,
    required this.metrics,
    required this.motion,
    required this.trailing,
    required this.topAccessory,
    required this.plainBuilder,
    required this.labelVisibility,
  });

  final List<LiquidDockItem> items;
  final LiquidDockController controller;
  final LiquidDockStyle style;
  final LiquidDockTheme theme;
  final LiquidDockMetrics metrics;
  final LiquidDockMotion motion;
  final Widget? trailing;
  final Widget? topAccessory;
  final LiquidDockPlainBuilder? plainBuilder;
  final LiquidDockLabelVisibility labelVisibility;

  @override
  Widget build(BuildContext context) {
    final presentation = controller.clusterPresentation;
    final direction = Directionality.of(context);
    final cluster = style == LiquidDockStyle.plain && plainBuilder != null
        ? plainBuilder!(
            context,
            LiquidDockPlainScope(
              items: items,
              selection: controller.selection,
              presentation: presentation,
              motion: motion,
              onItemSelected: controller.selectItem,
            ),
          )
        : DockCluster(
            items: items,
            controller: controller,
            theme: theme,
            metrics: metrics,
            labelVisibility: labelVisibility,
            sigma: style == LiquidDockStyle.glass ? theme.blurSigma : 0,
            fill: style == LiquidDockStyle.plain
                ? theme.fillColor.withValues(alpha: 1)
                : theme.resolvedFill,
            motion: motion,
          );
    final hidden = presentation == LiquidDockClusterPresentation.hidden;
    final trailingPlate = trailing == null
        ? null
        : _AccessoryPlate(
            style: style,
            theme: theme,
            sigma: theme.trailingBlurSigma,
            child: Semantics(
              selected: controller.trailingSelected,
              container: true,
              child: trailing,
            ),
          );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: style == LiquidDockStyle.glass ? 'Liquid dock' : 'Plain dock',
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          theme.horizontalMargin,
          0,
          theme.horizontalMargin,
          metrics.safeInsetInBox,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (topAccessory != null)
              SizedBox(
                height: metrics.topSlotExtent - theme.topAccessoryGap,
                child: _AccessoryPlate(
                  style: style,
                  theme: theme,
                  sigma: theme.topAccessoryBlurSigma,
                  child: topAccessory!,
                ),
              ),
            if (topAccessory != null) SizedBox(height: theme.topAccessoryGap),
            AnimatedContainer(
              duration: motion.minimize,
              curve: theme.minimizeCurve,
              height: metrics.clusterExtent,
              child: _AnimatedDockRow(
                presentation: presentation,
                direction: direction,
                theme: theme,
                metrics: metrics,
                motion: motion,
                cluster: cluster,
                trailing: trailingPlate,
                hidden: hidden,
              ),
            ),
            SizedBox(height: metrics.bottomGap),
          ],
        ),
      ),
    );
  }
}

class _AnimatedDockRow extends StatelessWidget {
  const _AnimatedDockRow({
    required this.presentation,
    required this.direction,
    required this.theme,
    required this.metrics,
    required this.motion,
    required this.cluster,
    required this.trailing,
    required this.hidden,
  });

  final LiquidDockClusterPresentation presentation;
  final TextDirection direction;
  final LiquidDockTheme theme;
  final LiquidDockMetrics metrics;
  final LiquidDockMotion motion;
  final Widget cluster;
  final Widget? trailing;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final gap = trailing != null && !hidden ? theme.trailingGap : 0.0;
        final trailingTarget = trailing == null
            ? 0.0
            : hidden
            ? maxWidth
            : _min(metrics.trailingExtent, maxWidth);
        final available = _max(0, maxWidth - trailingTarget - gap);
        final clusterTarget = hidden
            ? 0.0
            : presentation == LiquidDockClusterPresentation.compact
            ? _min(available, _max(metrics.clusterExtent, theme.minTouchTarget))
            : available;
        return FocusTraversalGroup(
          policy: ReadingOrderTraversalPolicy(),
          child: Row(
            textDirection: direction,
            children: [
              ClipRect(
                child: AnimatedContainer(
                  duration: motion.minimize,
                  curve: theme.minimizeCurve,
                  width: clusterTarget,
                  child: cluster,
                ),
              ),
              AnimatedContainer(
                duration: motion.minimize,
                curve: theme.minimizeCurve,
                width: gap,
              ),
              if (trailing != null)
                AnimatedContainer(
                  duration: motion.minimize,
                  curve: theme.minimizeCurve,
                  width: trailingTarget,
                  child: trailing,
                ),
            ],
          ),
        );
      },
    );
  }
}

double _min(double a, double b) => a < b ? a : b;

double _max(double a, double b) => a > b ? a : b;

class _AccessoryPlate extends StatelessWidget {
  const _AccessoryPlate({
    required this.style,
    required this.theme,
    required this.sigma,
    required this.child,
  });

  final LiquidDockStyle style;
  final LiquidDockTheme theme;
  final double sigma;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final glass = style == LiquidDockStyle.glass;
    return DockPlate(
      theme: theme,
      sigma: glass && !theme.opaque ? sigma : 0,
      color: glass ? theme.resolvedFill : theme.fillColor.withValues(alpha: 1),
      child: child,
    );
  }
}

/// Builds the navigation cluster when [LiquidDockStyle.plain] is active.
///
/// The builder replaces the cluster only. The top and trailing slots stay in
/// the dock layout. The builder is not called for [LiquidDockStyle.glass].
typedef LiquidDockPlainBuilder = Widget Function(
  BuildContext context,
  LiquidDockPlainScope scope,
);

/// Scope passed to [LiquidDockPlainBuilder].
@immutable
class LiquidDockPlainScope {
  /// Creates a scope for one plain cluster build.
  const LiquidDockPlainScope({
    required this.items,
    required this.selection,
    required this.presentation,
    required this.motion,
    required this.onItemSelected,
  });

  /// Destinations, in order.
  final List<LiquidDockItem> items;

  /// Current selection and collapse state.
  final LiquidDockSelection selection;

  /// How the cluster should be presented.
  final LiquidDockClusterPresentation presentation;

  /// Durations after reduced motion is applied.
  final LiquidDockMotion motion;

  /// Selects a destination and clears the trailing accessory.
  final ValueChanged<int> onItemSelected;
}
