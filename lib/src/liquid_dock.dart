import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'liquid_dock_configuration.dart';
import 'liquid_dock_controller.dart';
import 'liquid_dock_item.dart';
import 'liquid_dock_metrics.dart';
import 'liquid_dock_motion.dart';
import 'liquid_dock_theme.dart';

/// A bottom dock with one trailing slot and one top accessory slot.
///
/// This version paints a solid foundation surface. Glass and plain renderers
/// replace that surface later without changing this constructor. Pass
/// [controller] when the surrounding scroll view or another widget must read
/// or change selection. Omit it and the dock creates a controller, then
/// disposes that controller.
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
        : _Cluster(
            items: items,
            controller: controller,
            theme: theme,
            presentation: presentation,
            labelLines: metrics.labelLines,
          );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: style == LiquidDockStyle.glass ? 'Liquid dock' : 'Plain dock',
      child: SizedBox(
        height: metrics.extent,
        child: Padding(
          padding: EdgeInsets.only(bottom: metrics.safeInsetInBox),
          child: Column(
            children: [
              if (topAccessory != null)
                SizedBox(
                  height: metrics.topSlotExtent - theme.topAccessoryGap,
                  child: topAccessory,
                ),
              if (topAccessory != null) SizedBox(height: theme.topAccessoryGap),
              SizedBox(
                height: metrics.clusterExtent,
                child: FocusTraversalGroup(
                  policy: ReadingOrderTraversalPolicy(),
                  child: Row(
                    textDirection: direction,
                    children: [
                      if (presentation != LiquidDockClusterPresentation.hidden)
                        Expanded(child: cluster),
                      if (trailing != null) ...[
                        if (presentation !=
                            LiquidDockClusterPresentation.hidden)
                          SizedBox(width: theme.trailingGap),
                        if (presentation ==
                            LiquidDockClusterPresentation.hidden)
                          Expanded(
                            child: Semantics(
                              selected: controller.trailingSelected,
                              container: true,
                              child: trailing,
                            ),
                          )
                        else
                          SizedBox(
                            width: metrics.trailingExtent,
                            height: metrics.trailingExtent,
                            child: Semantics(
                              selected: controller.trailingSelected,
                              container: true,
                              child: trailing,
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(height: metrics.bottomGap),
            ],
          ),
        ),
      ),
    );
  }
}

class _Cluster extends StatelessWidget {
  const _Cluster({
    required this.items,
    required this.controller,
    required this.theme,
    required this.presentation,
    required this.labelLines,
  });

  final List<LiquidDockItem> items;
  final LiquidDockController controller;
  final LiquidDockTheme theme;
  final LiquidDockClusterPresentation presentation;
  final int labelLines;

  @override
  Widget build(BuildContext context) {
    if (presentation == LiquidDockClusterPresentation.hidden) {
      return const SizedBox.expand();
    }
    final indexes = presentation == LiquidDockClusterPresentation.compact
        ? <int>[controller.selectedIndex]
        : List<int>.generate(items.length, (index) => index);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.resolvedFill,
        border: Border.all(color: theme.borderColor, width: 0.5),
        borderRadius: BorderRadius.circular(theme.radius),
      ),
      child: Row(
        children: [
          for (final index in indexes)
            Expanded(
              child: _DestinationControl(
                item: items[index],
                selected:
                    index == controller.selectedIndex &&
                    !controller.trailingSelected,
                showLabel:
                    presentation == LiquidDockClusterPresentation.expanded,
                theme: theme,
                labelLines: labelLines,
                onActivate: () {
                  final alreadySelected =
                      controller.selectedIndex == index &&
                      !controller.trailingSelected;
                  if (presentation == LiquidDockClusterPresentation.compact &&
                      alreadySelected) {
                    controller.expand();
                    return;
                  }
                  controller.selectItem(index);
                  if (presentation == LiquidDockClusterPresentation.compact) {
                    controller.expand();
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _DestinationControl extends StatelessWidget {
  const _DestinationControl({
    required this.item,
    required this.selected,
    required this.showLabel,
    required this.theme,
    required this.labelLines,
    required this.onActivate,
  });

  final LiquidDockItem item;
  final bool selected;
  final bool showLabel;
  final LiquidDockTheme theme;
  final int labelLines;
  final VoidCallback onActivate;

  @override
  Widget build(BuildContext context) {
    final color = selected ? theme.selectedColor : theme.unselectedColor;
    return Semantics(
      button: true,
      selected: selected,
      label: item.semanticsLabel,
      child: Focus(
        onKeyEvent: (node, event) {
          if (event is! KeyDownEvent) {
            return KeyEventResult.ignored;
          }
          final key = event.logicalKey;
          if (key == LogicalKeyboardKey.enter ||
              key == LogicalKeyboardKey.space) {
            onActivate();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onActivate,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: theme.minTouchTarget,
              minHeight: theme.minTouchTarget,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconTheme(
                  data: IconThemeData(color: color, size: theme.iconSize),
                  child: selected
                      ? (item.selectedIcon ?? item.icon)
                      : item.icon,
                ),
                if (showLabel)
                  Text(
                    item.label,
                    maxLines: labelLines,
                    softWrap: true,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: theme.labelColor,
                      fontSize: theme.labelFontSize,
                      height: theme.labelHeight,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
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
