import 'package:flutter/widgets.dart';

import '../liquid_dock_configuration.dart';
import '../liquid_dock_controller.dart';
import '../liquid_dock_metrics.dart';
import '../liquid_dock_motion.dart';
import '../liquid_dock_theme.dart';

/// Tells an accessory how the dock is presenting its slot.
///
/// Custom accessories read this instead of reaching into the dock. [maxWidth]
/// and [maxHeight] are the slot the dock reserved, including while the
/// accessory is temporarily offstage for a transition.
class LiquidDockSlot extends InheritedWidget {
  /// Creates a slot description.
  const LiquidDockSlot({
    super.key,
    required this.compact,
    required this.betweenControls,
    this.style = LiquidDockStyle.glass,
    this.keyboardVisible = false,
    this.reduceMotion = false,
    this.maxWidth = double.infinity,
    this.maxHeight = double.infinity,
    this.theme,
    required super.child,
  });

  /// Whether the navigation cluster is compact.
  final bool compact;

  /// Whether this accessory is sitting between the two minimized controls.
  final bool betweenControls;

  /// Plain or Liquid renderer.
  final LiquidDockStyle style;

  /// Whether the software keyboard is covering the bottom of the screen.
  final bool keyboardVisible;

  /// Whether the platform asked for reduced motion.
  final bool reduceMotion;

  /// Width the dock reserved for this accessory.
  final double maxWidth;

  /// Height the dock reserved for this accessory.
  final double maxHeight;

  /// Theme painting the dock. Null when the slot is built outside one.
  final LiquidDockTheme? theme;

  /// Whether the accessory should use its minimized layout.
  bool get minimized => compact || betweenControls;

  /// The slot above [context], if the dock provided one.
  static LiquidDockSlot? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<LiquidDockSlot>();
  }

  @override
  bool updateShouldNotify(LiquidDockSlot oldWidget) {
    return compact != oldWidget.compact ||
        betweenControls != oldWidget.betweenControls ||
        style != oldWidget.style ||
        keyboardVisible != oldWidget.keyboardVisible ||
        reduceMotion != oldWidget.reduceMotion ||
        maxWidth != oldWidget.maxWidth ||
        maxHeight != oldWidget.maxHeight ||
        theme != oldWidget.theme;
  }
}

/// Hosts a custom accessory and chooses who paints its background.
///
/// The dock plates the child when [useDockSurface] is true: glass in Liquid
/// mode and the opaque Plain accessory container in Plain mode. Set
/// [useDockSurface] false when the child paints its own surface, so the dock
/// does not add a second background. Omitting this widget keeps the historical
/// behavior: Liquid slots are plated and Plain slots are not.
class LiquidDockAccessory extends StatelessWidget {
  /// Creates an accessory host.
  const LiquidDockAccessory({
    super.key,
    this.useDockSurface = true,
    required this.child,
  });

  /// Whether the dock paints the slot background.
  final bool useDockSurface;

  /// Accessory content.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Widths for the cluster, the middle, and the trailing slot.
@immutable
class DockSlots {
  /// Creates slot widths.
  const DockSlots({
    required this.cluster,
    required this.gap,
    required this.trailing,
    this.endGap = 0,
    this.end = 0,
  });

  /// Navigation cluster width.
  final double cluster;

  /// Space between the cluster and the trailing slot.
  final double gap;

  /// Trailing slot width.
  final double trailing;

  /// Space between the trailing slot and [end].
  final double endGap;

  /// Keyboard-dismiss control width. Zero hides it.
  final double end;

  /// Sum of the widths.
  double get sum => cluster + gap + trailing + endGap + end;

  /// Empty slots.
  static const zero = DockSlots(cluster: 0, gap: 0, trailing: 0);

  /// Scales every width so the sum is at most [maxWidth].
  DockSlots fitted(double maxWidth) {
    if (!maxWidth.isFinite || maxWidth <= 0) {
      return zero;
    }
    if (sum <= maxWidth + 0.01) {
      return this;
    }
    final scale = maxWidth / sum;
    return DockSlots(
      cluster: cluster * scale,
      gap: gap * scale,
      trailing: trailing * scale,
      endGap: endGap * scale,
      end: end * scale,
    );
  }

  /// Linear blend. Both ends must already fit [maxWidth].
  static DockSlots lerp(DockSlots a, DockSlots b, double t) {
    return DockSlots(
      cluster: a.cluster + (b.cluster - a.cluster) * t,
      gap: a.gap + (b.gap - a.gap) * t,
      trailing: a.trailing + (b.trailing - a.trailing) * t,
      endGap: a.endGap + (b.endGap - a.endGap) * t,
      end: a.end + (b.end - a.end) * t,
    );
  }

  /// Whether two layouts are close enough to skip a new animation.
  bool closeTo(DockSlots other) {
    return (cluster - other.cluster).abs() < 0.5 &&
        (gap - other.gap).abs() < 0.5 &&
        (trailing - other.trailing).abs() < 0.5 &&
        (endGap - other.endGap).abs() < 0.5 &&
        (end - other.end).abs() < 0.5;
  }

  /// Resolves the settled widths for the current row.
  ///
  /// Liquid compact layout puts the destination and trailing circles on
  /// opposite sides. An expanded trailing accessory keeps the compact
  /// destination and takes the remaining width. Plain layout uses that same
  /// split while search is expanded, and otherwise keeps a conventional bar.
  static DockSlots resolve({
    required double maxWidth,
    required bool hasTrailing,
    required bool hidden,
    required bool trailingExpanded,
    required bool liquid,
    required LiquidDockClusterPresentation presentation,
    required LiquidDockTheme theme,
    required LiquidDockMetrics metrics,
    bool keyboardSplit = false,
    double keyboardDismissExtent = 0,
  }) {
    if (!maxWidth.isFinite || maxWidth <= 0) {
      return zero;
    }
    if (keyboardSplit && hasTrailing && keyboardDismissExtent > 0) {
      final end = _min(keyboardDismissExtent, maxWidth);
      final endGap = _min(12, _max(0, maxWidth - end));
      return DockSlots(
        cluster: 0,
        gap: 0,
        trailing: _max(0, maxWidth - end - endGap),
        endGap: endGap,
        end: end,
      );
    }
    final compact = presentation == LiquidDockClusterPresentation.compact;
    final diameter = _min(metrics.clusterExtent, maxWidth);
    if (hidden) {
      return DockSlots(cluster: 0, gap: 0, trailing: maxWidth);
    }
    if (!hasTrailing) {
      if (liquid && compact) {
        return DockSlots(
          cluster: diameter,
          gap: _max(0, maxWidth - diameter),
          trailing: 0,
        );
      }
      return DockSlots(cluster: maxWidth, gap: 0, trailing: 0);
    }
    if (compact && trailingExpanded) {
      final gap = _min(theme.trailingGap, _max(0, maxWidth - diameter));
      return DockSlots(
        cluster: _min(diameter, _max(0, maxWidth - gap)),
        gap: gap,
        trailing: _max(0, maxWidth - _min(diameter, maxWidth) - gap),
      ).fitted(maxWidth);
    }
    if (liquid && compact) {
      final circle = _min(diameter, maxWidth / 2);
      return DockSlots(
        cluster: circle,
        trailing: circle,
        gap: _max(0, maxWidth - circle - circle),
      );
    }
    final trailing = _min(diameter, maxWidth);
    final gap = _min(theme.trailingGap, _max(0, maxWidth - trailing));
    return DockSlots(
      cluster: _max(0, maxWidth - trailing - gap),
      gap: gap,
      trailing: trailing,
    );
  }
}

double _min(double a, double b) => a < b ? a : b;

double _max(double a, double b) => a > b ? a : b;

/// Dock body whose slot widths always fit the current constraint.
///
/// Widths animate in pixels, then each frame is scaled if a parent resize
/// made the previous pixels wider than the row. The trailing slot stays
/// mounted so it cannot appear at full width beside a cluster that has not
/// shrunk yet. A top accessory travels from the band above the row into the
/// gap between the compact controls on the same clock.
class DockRow extends StatefulWidget {
  /// Creates a row.
  const DockRow({
    super.key,
    required this.cluster,
    required this.trailing,
    required this.top,
    required this.presentation,
    required this.trailingExpanded,
    required this.liquid,
    required this.direction,
    required this.theme,
    required this.metrics,
    required this.motion,
    this.topHidden = false,
    this.end,
    this.keyboardProgress = 0,
    this.keyboardDismissExtent = 0,
  });

  /// Navigation cluster.
  final Widget cluster;

  /// Trailing plate, or null when the slot is empty.
  final Widget? trailing;

  /// Top accessory plate. Null leaves the band empty.
  final Widget? top;

  /// Current presentation.
  final LiquidDockClusterPresentation presentation;

  /// Whether the trailing accessory is showing its expanded content.
  final bool trailingExpanded;

  /// Glass and opaque liquid geometry. Plain navigation is a full bar.
  final bool liquid;

  /// Layout direction.
  final TextDirection direction;

  /// Visual tokens.
  final LiquidDockTheme theme;

  /// Settled geometry. The top slot extent is zero when the accessory sits
  /// between the compact controls.
  final LiquidDockMetrics metrics;

  /// Durations after reduced motion.
  final LiquidDockMotion motion;

  /// Keeps [top] mounted while its band height is zero.
  final bool topHidden;

  /// Separate control after the trailing slot, used to dismiss the keyboard.
  final Widget? end;

  /// Width of [end] while the keyboard split is active.
  final double keyboardDismissExtent;

  /// How far the software keyboard has opened, from 0 to 1.
  ///
  /// The row follows this value while the keyboard is moving, so the previous
  /// destination and the dismiss control restore with the collapsing inset
  /// instead of waiting for the inset to reach zero.
  final double keyboardProgress;

  /// Key for the row. Tests measure its children.
  static const rowKey = Key('liquid-dock-row');

  /// Key for the trailing slot.
  static const trailingSlotKey = Key('liquid-dock-trailing-slot');

  @override
  State<DockRow> createState() => _DockRowState();
}

class _DockFrame {
  const _DockFrame({
    required this.slots,
    required this.band,
    required this.row,
    required this.between,
  });

  final DockSlots slots;
  final double band;
  final double row;
  final bool between;

  static const zero = _DockFrame(
    slots: DockSlots.zero,
    band: 0,
    row: 0,
    between: false,
  );

  _DockFrame fitted(double maxWidth) {
    return _DockFrame(
      slots: slots.fitted(maxWidth),
      band: band,
      row: row,
      between: between,
    );
  }

  bool closeTo(_DockFrame other) {
    return slots.closeTo(other.slots) &&
        (band - other.band).abs() < 0.5 &&
        (row - other.row).abs() < 0.5 &&
        between == other.between;
  }

  static _DockFrame lerp(_DockFrame a, _DockFrame b, double t) {
    return _DockFrame(
      slots: DockSlots.lerp(a.slots, b.slots, t),
      band: a.band + (b.band - a.band) * t,
      row: a.row + (b.row - a.row) * t,
      between: t >= 1 ? b.between : a.between,
    );
  }
}

class _DockRowState extends State<DockRow> with SingleTickerProviderStateMixin {
  late final AnimationController _motion;
  final GlobalKey _topKey = GlobalKey();
  _DockFrame _from = _DockFrame.zero;
  _DockFrame _to = _DockFrame.zero;
  Rect _fromRect = Rect.zero;
  Rect _toRect = Rect.zero;
  double _width = 0;
  bool _suppress = false;
  Size _slotSize = Size.zero;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      value: 1,
      duration: widget.motion.minimize,
    )..addListener(_onTick);
  }

  void _onTick() {
    if (!_suppress && mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  bool get _between {
    return widget.top != null &&
        !widget.topHidden &&
        widget.liquid &&
        widget.presentation == LiquidDockClusterPresentation.compact &&
        !widget.trailingExpanded;
  }

  _DockFrame _targets(double maxWidth) {
    final closed = DockSlots.resolve(
      maxWidth: maxWidth,
      hasTrailing: widget.trailing != null,
      hidden: widget.presentation == LiquidDockClusterPresentation.hidden,
      trailingExpanded: widget.trailingExpanded,
      liquid: widget.liquid,
      presentation: widget.presentation,
      theme: widget.theme,
      metrics: widget.metrics,
    );
    final progress = widget.keyboardProgress.clamp(0.0, 1.0);
    final slots = progress <= 0 || widget.keyboardDismissExtent <= 0
        ? closed
        : DockSlots.lerp(
            closed,
            DockSlots.resolve(
              maxWidth: maxWidth,
              hasTrailing: widget.trailing != null,
              hidden:
                  widget.presentation == LiquidDockClusterPresentation.hidden,
              trailingExpanded: widget.trailingExpanded,
              liquid: widget.liquid,
              presentation: widget.presentation,
              theme: widget.theme,
              metrics: widget.metrics,
              keyboardSplit: true,
              keyboardDismissExtent: widget.keyboardDismissExtent,
            ),
            progress,
          );
    return _DockFrame(
      slots: slots,
      band: widget.topHidden ? 0 : widget.metrics.topSlotExtent,
      row: widget.metrics.clusterExtent,
      between: _between,
    );
  }

  double get _t => widget.theme.minimizeCurve.transform(_motion.value);

  _DockFrame _shown(double maxWidth) {
    return _DockFrame.lerp(_from, _to, _t).fitted(maxWidth);
  }

  LiquidDockSlot _slot({
    Key? key,
    required bool compact,
    required bool between,
    required double width,
    required double height,
    required Widget child,
  }) {
    final media = MediaQuery.maybeOf(context);
    return LiquidDockSlot(
      key: key,
      compact: compact,
      betweenControls: between,
      style: widget.liquid ? LiquidDockStyle.glass : LiquidDockStyle.plain,
      keyboardVisible: (media?.viewInsets.bottom ?? 0) > 0,
      reduceMotion: media?.disableAnimations ?? false,
      maxWidth: width > 0 ? width : widget.theme.topAccessoryHeight,
      maxHeight: height > 0 ? height : widget.theme.topAccessoryHeight,
      theme: widget.theme,
      child: child,
    );
  }

  Rect _placement(_DockFrame frame, double maxWidth) {
    if (frame.between) {
      final leading = widget.direction == TextDirection.rtl
          ? frame.slots.trailing
          : frame.slots.cluster;
      final inset = _min(widget.theme.compactGap, frame.slots.gap / 2);
      return Rect.fromLTWH(
        leading + inset,
        frame.band,
        _max(0, frame.slots.gap - inset * 2),
        frame.row,
      );
    }
    final plate = _max(0, frame.band - widget.theme.topAccessoryGap);
    return Rect.fromLTWH(0, 0, maxWidth, plate);
  }

  Rect _fitRect(Rect rect, double maxWidth) {
    if (!maxWidth.isFinite || maxWidth <= 0) {
      return Rect.zero;
    }
    final right = rect.right;
    if (right <= maxWidth + 0.01) {
      return rect;
    }
    final scale = maxWidth / right;
    return Rect.fromLTWH(
      rect.left * scale,
      rect.top,
      rect.width * scale,
      rect.height,
    );
  }

  Rect _shownRect(double maxWidth) {
    return _fitRect(Rect.lerp(_fromRect, _toRect, _t) ?? Rect.zero, maxWidth);
  }

  void _hold(VoidCallback update) {
    _suppress = true;
    update();
    _suppress = false;
  }

  void _snap(_DockFrame next, double maxWidth) {
    _hold(() {
      _from = next;
      _to = next;
      _fromRect = _placement(next, maxWidth);
      _toRect = _fromRect;
      _width = maxWidth;
      _motion.value = 1;
    });
  }

  void _begin(double maxWidth, _DockFrame next) {
    final shown = _shown(maxWidth);
    final shownRect = _shownRect(maxWidth);
    _width = maxWidth;
    _hold(() {
      if (shown.closeTo(next) || widget.motion.minimize == Duration.zero) {
        _from = next;
        _to = next;
        _fromRect = _placement(next, maxWidth);
        _toRect = _fromRect;
        _motion.value = 1;
        return;
      }
      _from = shown;
      _to = next;
      _fromRect = shownRect;
      _toRect = _placement(next, maxWidth);
      _motion.duration = widget.motion.minimize;
      _motion.forward(from: 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final next = _targets(maxWidth);
        final followKeyboard =
            widget.keyboardProgress > 0 && widget.keyboardProgress < 1;
        if (_width == 0 && maxWidth > 0) {
          _snap(next, maxWidth);
        } else if (maxWidth > 0 && followKeyboard) {
          _snap(next, maxWidth);
        } else if (maxWidth > 0 &&
            ((maxWidth - _width).abs() > 0.5 || !next.closeTo(_to))) {
          _begin(maxWidth, next);
        }
        final frame = _shown(maxWidth);
        final slots = frame.slots;
        final rect = widget.top == null ? Rect.zero : _shownRect(maxWidth);
        if (rect.width > 0 && rect.height > 0) {
          _slotSize = rect.size;
        }
        final betweenNow = _to.between && _t > 0;
        return FocusTraversalGroup(
          policy: ReadingOrderTraversalPolicy(),
          child: SizedBox(
            height: frame.band + frame.row,
            width: maxWidth,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  top: frame.band,
                  width: maxWidth,
                  height: frame.row,
                  child: Row(
                    key: DockRow.rowKey,
                    textDirection: widget.direction,
                    children: [
                      SizedBox(width: slots.cluster, child: widget.cluster),
                      SizedBox(width: slots.gap),
                      SizedBox(
                        key: DockRow.trailingSlotKey,
                        width: slots.trailing,
                        child: widget.trailing ?? const SizedBox.shrink(),
                      ),
                      if (slots.end > 0) ...[
                        SizedBox(width: slots.endGap),
                        SizedBox(
                          width: slots.end,
                          child: ClipRect(
                            child: widget.end ?? const SizedBox.shrink(),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (widget.top != null && rect.width > 0 && rect.height > 0)
                  Positioned(
                    left: rect.left,
                    top: rect.top,
                    width: rect.width,
                    height: rect.height,
                    child: _slot(
                      key: _topKey,
                      compact: frame.between || betweenNow,
                      between: betweenNow,
                      width: rect.width,
                      height: rect.height,
                      child: widget.top!,
                    ),
                  ),
                if (widget.top != null && (rect.width <= 0 || rect.height <= 0))
                  Offstage(
                    child: _slot(
                      key: _topKey,
                      compact: false,
                      between: false,
                      width: _slotSize.width,
                      height: _slotSize.height,
                      child: widget.top!,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
