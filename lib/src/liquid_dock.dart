import 'package:flutter/widgets.dart';

import 'liquid_dock_chrome.dart';
import 'liquid_dock_configuration.dart';
import 'liquid_dock_controller.dart';
import 'liquid_dock_item.dart';
import 'liquid_dock_metrics.dart';
import 'liquid_dock_motion.dart';
import 'liquid_dock_theme.dart';
import 'accessories/accessory_glyphs.dart';
import 'accessories/liquid_search_pill.dart';
import 'rendering/dock_cluster.dart';
import 'rendering/dock_plate.dart';
import 'rendering/dock_row.dart';
import 'rendering/traditional_bar.dart';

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
    this.hideClusterWhenKeyboardOpen = true,
    this.hideTopAccessoryWhenKeyboardOpen = false,
    this.hidePlainNavigationWhenKeyboardOpen = true,
    this.keyboardDismissLabel = 'Dismiss keyboard',
    this.keyboardDismissIcon,
    this.keyboardDismissColor,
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
  ///
  /// The slot stays in the row at width zero while this is null, so showing
  /// or hiding it animates inside the row instead of inserting a full-width
  /// child beside the cluster.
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

  /// Hides the previous destination while the software keyboard is open.
  ///
  /// The destination returns with the collapsing keyboard inset, including
  /// before that inset reaches zero. Search stays selected.
  final bool hideClusterWhenKeyboardOpen;

  /// Hides the top accessory while the software keyboard is open.
  ///
  /// The accessory stays mounted, so its state is kept. It returns with the
  /// collapsing keyboard inset.
  final bool hideTopAccessoryWhenKeyboardOpen;

  /// Hides Plain navigation and its accessory while the software keyboard is open.
  ///
  /// The bar stays mounted, so the selected destination and accessory state
  /// remain. A focused field inside the dock keeps the bar visible, because
  /// hiding that field would drop the keyboard. Liquid navigation is unchanged.
  /// Set this false when the application wants to lift the Plain bar itself.
  final bool hidePlainNavigationWhenKeyboardOpen;

  /// Spoken label for the control that closes the software keyboard.
  final String keyboardDismissLabel;

  /// Replaces the default keyboard-hide glyph. Null draws that glyph.
  final Widget? keyboardDismissIcon;

  /// Foreground for the default keyboard-hide glyph.
  ///
  /// Null uses [LiquidDockTheme.labelColor], the same content foreground a
  /// search control uses when it does not set its own color. This is not the
  /// navigation selection color. A custom [keyboardDismissIcon] keeps whatever
  /// color it was given.
  final Color? keyboardDismissColor;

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
  int? _indexAtBuild;
  Object? _idAtBuild;
  bool _applyingIdentity = false;
  bool _deferNotification = false;
  bool _deferredNotification = false;
  double _lastKeyboardInset = 0;
  double _keyboardSessionPeak = 0;
  bool _keyboardClosing = false;
  bool _keyboardSettleScheduled = false;
  bool _keyboardOpenedFromClosed = true;
  double _keyboardSettleCandidate = 0;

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
    _controller.setMinimizationSuspended(widget.style == LiquidDockStyle.plain);
    _bind(_controller);
    _applyConfiguration(force: true);
    FocusManager.instance.addListener(_handleFocus);
  }

  void _handleFocus() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void didUpdateWidget(LiquidDock oldWidget) {
    super.didUpdateWidget(oldWidget);
    _deferNotification = true;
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
    if (oldWidget.style != widget.style) {
      _controller.setMinimizationSuspended(
        widget.style == LiquidDockStyle.plain,
      );
    }
    _realignIdentity();
    _deferNotification = false;
    if (_deferredNotification) {
      _deferredNotification = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        setState(() {});
        widget.onChanged?.call(_controller.selection);
      });
    }
  }

  /// Keeps the selected destination when a new list reorders items that have
  /// ids. An index change made by the application since the last build wins.
  void _realignIdentity() {
    final previousIndex = _indexAtBuild;
    final id = _idAtBuild;
    if (previousIndex == null || id == null) {
      return;
    }
    if (_controller.selectedIndex != previousIndex) {
      return;
    }
    final next = widget.items.indexWhere((item) => item.id == id);
    if (next < 0) {
      return;
    }
    if (next == _controller.selectedIndex &&
        widget.items.length == _controller.itemCount) {
      return;
    }
    _applyingIdentity = true;
    _controller.retainIndex(next, itemCount: widget.items.length);
    _applyingIdentity = false;
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_handleFocus);
    _unbind(_controller, disposeOwned: _owned != null);
    super.dispose();
  }

  /// Keyboard openness as a fraction of the current session height.
  ///
  /// The peak belongs to this opening only. While the inset is rising, the
  /// peak follows it, so progress stays 1 and the row can animate with its
  /// own clock. While the inset is falling, progress follows the inset,
  /// including before it reaches zero. A rebuild at the same inset keeps the
  /// same fraction. A later keyboard does not reuse the previous height.
  double _keyboardProgressFor(double inset) {
    final previous = _lastKeyboardInset;
    _lastKeyboardInset = inset;
    if ((inset - previous).abs() > 0.5) {
      _keyboardSettleCandidate = 0;
    }
    if (inset <= 0) {
      _keyboardSessionPeak = 0;
      _keyboardClosing = false;
      _keyboardOpenedFromClosed = true;
      return 0;
    }
    if (inset + 0.5 < previous) {
      _keyboardClosing = true;
    } else if (inset > previous + 0.5) {
      _keyboardClosing = false;
    }
    if (_keyboardSessionPeak <= 0) {
      _keyboardOpenedFromClosed = previous <= 0;
    }
    if (inset > _keyboardSessionPeak) {
      _keyboardSessionPeak = inset;
    }
    _scheduleKeyboardSettle(inset);
    final height = _keyboardSessionPeak;
    if (height <= 0) {
      return 1;
    }
    return (inset / height).clamp(0.0, 1.0);
  }

  void _scheduleKeyboardSettle(double inset) {
    if (_keyboardSettleScheduled) {
      return;
    }
    _keyboardSettleScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _keyboardSettleScheduled = false;
      if (!mounted || _keyboardClosing) {
        return;
      }
      final current = MediaQuery.maybeOf(context)?.viewInsets.bottom ?? 0;
      if (current <= 0 || (current - inset).abs() > 0.5) {
        return;
      }
      if ((_keyboardSettleCandidate - current).abs() > 0.5) {
        _keyboardSettleCandidate = current;
        _scheduleKeyboardSettle(current);
        WidgetsBinding.instance.scheduleFrame();
        return;
      }
      final shorter = current + 0.5 < _keyboardSessionPeak;
      if (shorter && !_keyboardOpenedFromClosed) {
        return;
      }
      if (_keyboardSessionPeak != current) {
        _keyboardSessionPeak = current;
        _keyboardOpenedFromClosed = false;
        setState(() {});
      } else {
        _keyboardOpenedFromClosed = false;
      }
    });
  }

  bool _primaryFocusInsideDock() {
    final focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext is! Element || !focusContext.mounted) {
      return false;
    }
    var inside = false;
    focusContext.visitAncestorElements((element) {
      if (element == context) {
        inside = true;
        return false;
      }
      return true;
    });
    return inside;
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
    if (!mounted || _applyingIdentity) {
      return;
    }
    if (_deferNotification) {
      _deferredNotification = true;
      return;
    }
    setState(() {});
    widget.onChanged?.call(_controller.selection);
  }

  @override
  Widget build(BuildContext context) {
    _indexAtBuild = _controller.selectedIndex;
    _idAtBuild = _controller.selectedIndex < widget.items.length
        ? widget.items[_controller.selectedIndex].id
        : null;
    final brightness =
        MediaQuery.maybePlatformBrightnessOf(context) ?? Brightness.light;
    final theme = widget.theme ?? LiquidDockTheme.forBrightness(brightness);
    final textScaler =
        MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
    final safeInset = MediaQuery.maybePaddingOf(context)?.bottom ?? 0;
    final plain = widget.style == LiquidDockStyle.plain;
    final themeForLayout = plain
        ? theme.copyWith(topAccessoryHeight: theme.plainAccessoryHeight)
        : theme;
    final keyboardInset = MediaQuery.maybeOf(context)?.viewInsets.bottom ?? 0;
    final keyboardProgress = _keyboardProgressFor(keyboardInset);
    final keyboardOpen = keyboardInset > 0;
    final hidePlainNavigation =
        plain &&
        keyboardOpen &&
        widget.hidePlainNavigationWhenKeyboardOpen &&
        !_primaryFocusInsideDock();
    final hideTop =
        keyboardProgress > 0 &&
        widget.hideTopAccessoryWhenKeyboardOpen &&
        widget.topAccessory != null;
    final topReveal = hideTop ? (1 - keyboardProgress).clamp(0.0, 1.0) : 1.0;
    final topBetween =
        widget.topAccessory != null &&
        !plain &&
        !hideTop &&
        _controller.clusterPresentation ==
            LiquidDockClusterPresentation.compact &&
        !_controller.trailingExpanded;
    final metrics = hidePlainNavigation
        ? LiquidDockMetrics(
            topSlotExtent: 0,
            clusterExtent: 0,
            trailingExtent: 0,
            bottomGap: 0,
            safeInsetInBox: 0,
            safeInsetInClearance: 0,
            labelLines: 1,
            scaledLabelSize: theme.labelFontSize,
          )
        : LiquidDockMetrics.resolve(
            theme: themeForLayout,
            presentation: plain
                ? LiquidDockClusterPresentation.expanded
                : _controller.clusterPresentation,
            topAccessoryVisible:
                widget.topAccessory != null && !topBetween && topReveal > 0,
            bottomSafeInset: safeInset,
            clearance: widget.clearance,
            textScaler: textScaler,
            labelVisibility: widget.labelVisibility,
          );
    final revealed = hideTop && topReveal < 1
        ? LiquidDockMetrics(
            topSlotExtent: metrics.topSlotExtent * topReveal,
            clusterExtent: metrics.clusterExtent,
            trailingExtent: metrics.trailingExtent,
            bottomGap: metrics.bottomGap,
            safeInsetInBox: metrics.safeInsetInBox,
            safeInsetInClearance: metrics.safeInsetInClearance,
            labelLines: metrics.labelLines,
            scaledLabelSize: metrics.scaledLabelSize,
          )
        : metrics;
    if (_lastMetrics?.extent != revealed.extent ||
        _lastMetrics?.contentClearance != revealed.contentClearance) {
      _lastMetrics = revealed;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          widget.onMetrics?.call(revealed);
        }
      });
    }
    final motion = LiquidDockMotion.resolve(context, theme);
    final surface = _FoundationSurface(
      items: widget.items,
      controller: _controller,
      style: widget.style,
      theme: themeForLayout,
      metrics: revealed,
      motion: motion,
      trailing: widget.trailing,
      topAccessory: widget.topAccessory,
      plainBuilder: widget.plainBuilder,
      labelVisibility: widget.labelVisibility,
      keyboardProgress: plain ? (keyboardOpen ? 1 : 0) : keyboardProgress,
      hideTop: hideTop && topReveal <= 0,
      hideClusterWhenKeyboardOpen: widget.hideClusterWhenKeyboardOpen,
      keyboardDismissLabel: widget.keyboardDismissLabel,
      keyboardDismissIcon: widget.keyboardDismissIcon,
      keyboardDismissColor: widget.keyboardDismissColor,
    );
    return _LiquidDockScope(
      controller: _controller,
      child: LiquidDockChrome(
        style: widget.style,
        child: LiquidDockThemeHost(
          theme: theme,
          child: hidePlainNavigation ? Offstage(child: surface) : surface,
        ),
      ),
    );
  }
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
    required this.keyboardProgress,
    required this.hideTop,
    required this.hideClusterWhenKeyboardOpen,
    required this.keyboardDismissLabel,
    required this.keyboardDismissIcon,
    required this.keyboardDismissColor,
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
  final double keyboardProgress;
  final bool hideTop;
  final bool hideClusterWhenKeyboardOpen;
  final String keyboardDismissLabel;
  final Widget? keyboardDismissIcon;
  final Color? keyboardDismissColor;

  @override
  Widget build(BuildContext context) {
    final plain = style == LiquidDockStyle.plain;
    final presentation = controller.clusterPresentation;
    final direction = Directionality.of(context);
    final keyboardSplit =
        !plain &&
        keyboardProgress > 0 &&
        hideClusterWhenKeyboardOpen &&
        controller.trailingSelected &&
        controller.trailingExpanded &&
        trailing != null;
    final dismissExtent = theme.minTouchTarget.clamp(
      44.0,
      metrics.clusterExtent <= 0 ? 44.0 : metrics.clusterExtent,
    );
    final body = plain
        ? TraditionalBar(
            items: items,
            controller: controller,
            theme: theme,
            metrics: metrics,
            labelVisibility: labelVisibility,
            background: theme.resolvedPlainBackground,
            safeInset: metrics.safeInsetInBox,
            trailing: trailing,
            trailingPaintsDestinationCell: trailing is LiquidSearchPill,
            top: null,
            destinations: plainBuilder == null
                ? null
                : plainBuilder!(
                    context,
                    LiquidDockPlainScope(
                      items: items,
                      selection: controller.selection,
                      presentation: LiquidDockClusterPresentation.expanded,
                      motion: motion,
                      onItemSelected: controller.selectItem,
                    ),
                  ),
          )
        : _liquidBody(
            context,
            presentation,
            direction,
            keyboardSplit,
            dismissExtent,
            keyboardProgress,
          );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: plain ? 'Plain dock' : 'Liquid dock',
      child: Align(
        alignment: plain ? Alignment.bottomCenter : theme.dockAlignment,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: plain
                ? double.infinity
                : theme.maxWidth ?? double.infinity,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              plain ? 0 : theme.horizontalMargin,
              0,
              plain ? 0 : theme.horizontalMargin,
              plain ? 0 : metrics.safeInsetInBox,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (plain && topAccessory != null)
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth.isFinite
                          ? constraints.maxWidth
                          : MediaQuery.sizeOf(context).width;
                      return ClipRect(
                        child: SizedBox(
                          height: hideTop ? 0 : theme.topAccessoryHeight,
                          width: double.infinity,
                          child: OverflowBox(
                            alignment: Alignment.topCenter,
                            minWidth: width,
                            maxWidth: width,
                            minHeight: theme.topAccessoryHeight,
                            maxHeight: theme.topAccessoryHeight,
                            child: Offstage(
                              offstage: hideTop,
                              child: _hostedSlot(
                                context,
                                plain: true,
                                compact: false,
                                between: false,
                                height: theme.topAccessoryHeight,
                                child: topAccessory!,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                body,
                if (!plain) SizedBox(height: metrics.bottomGap),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _hosted(Widget child, {required bool plain}) {
    final explicit = child is LiquidDockAccessory;
    final plate = explicit ? child.useDockSurface : !plain;
    if (!plate) {
      return child;
    }
    if (plain) {
      return _PlainAccessorySurface(theme: theme, child: child);
    }
    return _AccessoryPlate(
      style: style,
      theme: theme,
      surface: theme.topSurface,
      sigma: theme.topSurface?.blurSigma ?? theme.topAccessoryBlurSigma,
      child: child,
    );
  }

  Widget _hostedSlot(
    BuildContext context, {
    required bool plain,
    required bool compact,
    required bool between,
    required double height,
    required Widget child,
  }) {
    final media = MediaQuery.maybeOf(context);
    return LiquidDockSlot(
      compact: compact,
      betweenControls: between,
      style: plain ? LiquidDockStyle.plain : LiquidDockStyle.glass,
      keyboardVisible: (media?.viewInsets.bottom ?? 0) > 0,
      reduceMotion: media?.disableAnimations ?? false,
      maxWidth: MediaQuery.sizeOf(context).width,
      maxHeight: height,
      theme: theme,
      child: _hosted(child, plain: plain),
    );
  }

  Widget _liquidBody(
    BuildContext context,
    LiquidDockClusterPresentation presentation,
    TextDirection direction,
    bool keyboardSplit,
    double dismissExtent,
    double keyboardProgress,
  ) {
    final clusterSurface = theme.clusterSurface;
    final cluster = DockCluster(
      items: items,
      controller: controller,
      theme: theme,
      metrics: metrics,
      labelVisibility: labelVisibility,
      sigma: clusterSurface?.blurSigma ?? theme.blurSigma,
      fill: clusterSurface?.fillFor(theme) ?? theme.resolvedFill,
      borderColor: clusterSurface?.borderColor,
      borderWidth: clusterSurface?.borderWidth,
      shadowBlur: clusterSurface?.shadowBlur,
      motion: motion,
    );
    final trailingPlate = trailing == null
        ? null
        : _AccessoryPlate(
            style: style,
            theme: theme,
            surface: theme.trailingSurface,
            sigma: theme.trailingSurface?.blurSigma ?? theme.trailingBlurSigma,
            child: Semantics(
              selected: controller.trailingSelected,
              container: true,
              child: trailing,
            ),
          );
    final topChild = topAccessory == null
        ? null
        : _hosted(topAccessory!, plain: false);
    return DockRow(
      cluster: cluster,
      trailing: trailingPlate,
      top: topChild,
      topHidden: hideTop,
      end: keyboardSplit
          ? Opacity(
              opacity: keyboardProgress.clamp(0.0, 1.0),
              child: Center(
                child: SizedBox.square(
                  dimension: dismissExtent,
                  child: DockPlate(
                    theme: theme,
                    sigma: theme.opaque
                        ? 0
                        : theme.trailingSurface?.blurSigma ??
                              theme.trailingBlurSigma,
                    color:
                        theme.trailingSurface?.fillFor(theme) ??
                        theme.resolvedFill,
                    borderColor: theme.trailingSurface?.borderColor,
                    borderWidth: theme.trailingSurface?.borderWidth,
                    shadowBlur: theme.trailingSurface?.shadowBlur,
                    child: _KeyboardDismiss(
                      label: keyboardDismissLabel,
                      color: keyboardDismissColor ?? theme.labelColor,
                      icon: keyboardDismissIcon,
                      onPressed: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                      },
                    ),
                  ),
                ),
              ),
            )
          : null,
      keyboardProgress: keyboardSplit ? keyboardProgress : 0,
      keyboardDismissExtent: keyboardSplit ? dismissExtent : 0,
      presentation: presentation,
      trailingExpanded: controller.trailingExpanded,
      liquid: true,
      direction: direction,
      theme: theme,
      metrics: metrics,
      motion: motion,
    );
  }
}

class _KeyboardDismiss extends StatelessWidget {
  const _KeyboardDismiss({
    required this.label,
    required this.color,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      container: true,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Center(
          child: icon ?? AccessoryGlyph.keyboardDismiss(color: color, size: 24),
        ),
      ),
    );
  }
}

class _PlainAccessorySurface extends StatelessWidget {
  const _PlainAccessorySurface({required this.theme, required this.child});

  final LiquidDockTheme theme;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      key: const Key('liquid-dock-plain-accessory-surface'),
      decoration: BoxDecoration(
        color: theme.resolvedPlainBackground,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        child: SizedBox.expand(
          child: Align(alignment: Alignment.centerLeft, child: child),
        ),
      ),
    );
  }
}

class _AccessoryPlate extends StatelessWidget {
  const _AccessoryPlate({
    required this.style,
    required this.theme,
    required this.surface,
    required this.sigma,
    required this.child,
  });

  final LiquidDockStyle style;
  final LiquidDockTheme theme;
  final LiquidDockSurface? surface;
  final double sigma;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final hosted = child;
    if (surface != null && !surface!.plated) return hosted;
    if (hosted is LiquidDockAccessory && !hosted.useDockSurface) {
      return hosted;
    }
    final glass = style == LiquidDockStyle.glass;
    return DockPlate(
      key: const Key('liquid-dock-accessory-plate'),
      theme: theme,
      sigma: glass && !theme.opaque ? sigma : 0,
      color:
          surface?.fillFor(theme) ??
          (glass ? theme.resolvedFill : theme.fillColor.withValues(alpha: 1)),
      borderColor: surface?.borderColor,
      borderWidth: surface?.borderWidth,
      shadowBlur: surface?.shadowBlur,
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
