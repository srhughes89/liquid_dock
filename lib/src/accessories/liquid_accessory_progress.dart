import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Which progress shape an accessory draws.
enum LiquidAccessoryProgressKind {
  /// A bar along the bottom of the accessory.
  horizontal,

  /// A ring, optionally with text in the middle.
  circular,
}

/// Application-owned progress for [LiquidAccessoryPill].
///
/// [value] is 0–1. Null is indeterminate. The meaning of the value, including
/// any center text, belongs to the application. The dock does not invent a
/// percentage from other fields.
@immutable
class LiquidAccessoryProgress {
  /// Creates a progress description.
  const LiquidAccessoryProgress({
    this.value,
    this.label,
    this.kind = LiquidAccessoryProgressKind.horizontal,
    this.color,
    this.trackColor,
    this.strokeWidth,
    this.extent,
    this.showInPlain = true,
    this.showWhenExpanded = true,
    this.showWhenMinimized = true,
    this.onPressed,
  });

  /// A determinate horizontal bar. This is what [LiquidAccessoryPill.progress] builds.
  const LiquidAccessoryProgress.bar(double this.value)
    : label = null,
      kind = LiquidAccessoryProgressKind.horizontal,
      color = null,
      trackColor = null,
      strokeWidth = null,
      extent = null,
      showInPlain = true,
      showWhenExpanded = true,
      showWhenMinimized = true,
      onPressed = null;

  /// Fraction complete. Null draws an indeterminate indicator.
  final double? value;

  /// Text drawn in a circular indicator, such as `62%` or `4/12`.
  final String? label;

  /// Bar or ring.
  final LiquidAccessoryProgressKind kind;

  /// Active color. Null uses the accessory accent or title color.
  final Color? color;

  /// Track color. Null uses [color] at low opacity.
  final Color? trackColor;

  /// Ring stroke, or the horizontal bar's thickness when [extent] is null.
  final double? strokeWidth;

  /// Ring diameter, or horizontal bar thickness.
  final double? extent;

  /// Whether Plain mode shows this indicator.
  final bool showInPlain;

  /// Whether an expanded Liquid accessory shows this indicator.
  final bool showWhenExpanded;

  /// Whether a minimized Liquid accessory shows this indicator.
  final bool showWhenMinimized;

  /// Called when the indicator itself is tapped. The accessory body is not.
  final VoidCallback? onPressed;

  /// Whether this presentation should paint the indicator.
  bool shows({required bool plain, required bool minimized}) {
    if (plain) {
      return showInPlain;
    }
    return minimized ? showWhenMinimized : showWhenExpanded;
  }
}

/// Paints [progress] and exposes it to accessibility.
class LiquidAccessoryProgressView extends StatelessWidget {
  /// Creates the painted indicator.
  const LiquidAccessoryProgressView({
    super.key,
    required this.progress,
    required this.color,
    required this.diameter,
    required this.reduceMotion,
  });

  /// What to paint.
  final LiquidAccessoryProgress progress;

  /// Resolved active color.
  final Color color;

  /// Ring diameter. Horizontal thickness uses [LiquidAccessoryProgress.extent].
  final double diameter;

  /// Whether motion should jump instead of animating.
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final value = progress.value;
    final spoken = value == null
        ? 'Indeterminate'
        : '${(value.clamp(0, 1) * 100).round()} percent';
    final indicator = progress.kind == LiquidAccessoryProgressKind.circular
        ? _CircularProgress(
            progress: progress,
            color: color,
            diameter: diameter,
            reduceMotion: reduceMotion,
          )
        : _HorizontalProgress(
            progress: progress,
            color: color,
            reduceMotion: reduceMotion,
          );
    final pressed = progress.onPressed;
    return Semantics(
      key: const Key('liquid-dock-progress'),
      container: true,
      excludeSemantics: true,
      label: progress.label == null ? 'Progress' : 'Progress ${progress.label}',
      value: spoken,
      button: pressed != null,
      onTap: pressed,
      child: pressed == null
          ? indicator
          : GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: pressed,
              child: indicator,
            ),
    );
  }
}

class _HorizontalProgress extends StatelessWidget {
  const _HorizontalProgress({
    required this.progress,
    required this.color,
    required this.reduceMotion,
  });

  final LiquidAccessoryProgress progress;
  final Color color;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final thickness = progress.extent ?? progress.strokeWidth ?? 4;
    final track = progress.trackColor ?? color.withValues(alpha: 0.28);
    final value = progress.value;
    return SizedBox(
      height: math.max(4, thickness),
      child: value == null
          ? _IndeterminateBar(
              color: color,
              track: track,
              reduceMotion: reduceMotion,
            )
          : TweenAnimationBuilder<double>(
              tween: Tween<double>(end: value.clamp(0, 1)),
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              builder: (context, shown, _) {
                return CustomPaint(
                  painter: _BarPainter(
                    value: shown,
                    color: color,
                    track: track,
                  ),
                );
              },
            ),
    );
  }
}

class _CircularProgress extends StatelessWidget {
  const _CircularProgress({
    required this.progress,
    required this.color,
    required this.diameter,
    required this.reduceMotion,
  });

  final LiquidAccessoryProgress progress;
  final Color color;
  final double diameter;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final stroke = progress.strokeWidth ?? 3;
    final track = progress.trackColor ?? color.withValues(alpha: 0.28);
    final value = progress.value;
    final ring = value == null
        ? _IndeterminateRing(
            color: color,
            track: track,
            stroke: stroke,
            reduceMotion: reduceMotion,
          )
        : TweenAnimationBuilder<double>(
            tween: Tween<double>(end: value.clamp(0, 1)),
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            builder: (context, shown, _) {
              return CustomPaint(
                painter: _RingPainter(
                  value: shown,
                  color: color,
                  track: track,
                  stroke: stroke,
                ),
                child: const SizedBox.expand(),
              );
            },
          );
    return SizedBox.square(
      dimension: diameter,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(child: ring),
          if (progress.label != null)
            Padding(
              padding: EdgeInsets.all(stroke + 1),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  progress.label!,
                  maxLines: 1,
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    height: 1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _IndeterminateBar extends StatefulWidget {
  const _IndeterminateBar({
    required this.color,
    required this.track,
    required this.reduceMotion,
  });

  final Color color;
  final Color track;
  final bool reduceMotion;

  @override
  State<_IndeterminateBar> createState() => _IndeterminateBarState();
}

class _IndeterminateBarState extends State<_IndeterminateBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (!widget.reduceMotion) {
      _motion.repeat();
    }
  }

  @override
  void didUpdateWidget(_IndeterminateBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reduceMotion) {
      _motion.stop();
    } else if (!_motion.isAnimating) {
      _motion.repeat();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _motion,
      builder: (context, _) {
        final head = widget.reduceMotion ? 0.35 : _motion.value;
        return CustomPaint(
          painter: _BarPainter(
            value: 0.35,
            color: widget.color,
            track: widget.track,
            slide: head,
          ),
        );
      },
    );
  }
}

class _IndeterminateRing extends StatefulWidget {
  const _IndeterminateRing({
    required this.color,
    required this.track,
    required this.stroke,
    required this.reduceMotion,
  });

  final Color color;
  final Color track;
  final double stroke;
  final bool reduceMotion;

  @override
  State<_IndeterminateRing> createState() => _IndeterminateRingState();
}

class _IndeterminateRingState extends State<_IndeterminateRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    if (!widget.reduceMotion) {
      _motion.repeat();
    }
  }

  @override
  void didUpdateWidget(_IndeterminateRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reduceMotion) {
      _motion.stop();
    } else if (!_motion.isAnimating) {
      _motion.repeat();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _motion,
      builder: (context, _) {
        return CustomPaint(
          painter: _RingPainter(
            value: 0.28,
            color: widget.color,
            track: widget.track,
            stroke: widget.stroke,
            rotation: widget.reduceMotion ? 0 : _motion.value * math.pi * 2,
          ),
          child: const SizedBox.expand(),
        );
      },
    );
  }
}

class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.value,
    required this.color,
    required this.track,
    this.slide,
  });

  final double value;
  final Color color;
  final Color track;
  final double? slide;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = Radius.circular(size.height / 2);
    final bounds = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(bounds, radius),
      Paint()..color = track,
    );
    final width = (size.width * value).clamp(0.0, size.width);
    if (width <= 0) {
      return;
    }
    final left = slide == null
        ? 0.0
        : (size.width - width) * slide!.clamp(0.0, 1.0);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, 0, width, size.height),
        radius,
      ),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_BarPainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.color != color ||
        oldDelegate.track != track ||
        oldDelegate.slide != slide;
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.color,
    required this.track,
    required this.stroke,
    this.rotation = -math.pi / 2,
  });

  final double value;
  final Color color;
  final Color track;
  final double stroke;
  final double rotation;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = stroke / 2;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - stroke,
      size.height - stroke,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, paint..color = track);
    if (value <= 0) {
      return;
    }
    canvas.drawArc(
      rect,
      rotation,
      math.pi * 2 * value.clamp(0, 1),
      false,
      paint..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.color != color ||
        oldDelegate.track != track ||
        oldDelegate.stroke != stroke ||
        oldDelegate.rotation != rotation;
  }
}
