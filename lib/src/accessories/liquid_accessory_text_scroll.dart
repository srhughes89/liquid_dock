import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// When accessory title or subtitle text may scroll.
enum LiquidAccessoryTextScrollPolicy {
  /// Keep the current single-line ellipsis. This is the default.
  disabled,

  /// Scroll whenever the text is wider than the space it was given.
  whenOverflowing,

  /// Scroll only while the accessory is active and the text overflows.
  ///
  /// Media pills treat [LiquidMediaPill.playing] as the active state. Generic
  /// pills use [LiquidAccessoryPill.textScrollActive].
  whenActive,
}

/// Speed, delays, and independent title and subtitle policies.
///
/// The default leaves both lines on the existing ellipsis. Applications opt in
/// without creating an animation controller.
@immutable
class LiquidAccessoryTextScroll {
  /// Creates a scrolling configuration.
  const LiquidAccessoryTextScroll({
    this.title = LiquidAccessoryTextScrollPolicy.disabled,
    this.subtitle = LiquidAccessoryTextScrollPolicy.disabled,
    this.speed = 32,
    this.initialDelay = const Duration(milliseconds: 1200),
    this.repeatDelay = const Duration(milliseconds: 1200),
    this.repeatGap = 32,
  });

  /// Recommended behavior: scroll overflowing title and subtitle while active.
  static const LiquidAccessoryTextScroll recommended =
      LiquidAccessoryTextScroll(
        title: LiquidAccessoryTextScrollPolicy.whenActive,
        subtitle: LiquidAccessoryTextScrollPolicy.whenActive,
      );

  /// Title policy.
  final LiquidAccessoryTextScrollPolicy title;

  /// Subtitle policy.
  final LiquidAccessoryTextScrollPolicy subtitle;

  /// Scroll speed in logical pixels per second.
  final double speed;

  /// Pause before the first scroll after the text starts overflowing.
  final Duration initialDelay;

  /// Pause after a cycle returns to the start, before the next scroll.
  final Duration repeatDelay;

  /// Gap between the end of one copy and the start of the next.
  final double repeatGap;

  /// A copy with the given fields replaced.
  LiquidAccessoryTextScroll copyWith({
    LiquidAccessoryTextScrollPolicy? title,
    LiquidAccessoryTextScrollPolicy? subtitle,
    double? speed,
    Duration? initialDelay,
    Duration? repeatDelay,
    double? repeatGap,
  }) {
    return LiquidAccessoryTextScroll(
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      speed: speed ?? this.speed,
      initialDelay: initialDelay ?? this.initialDelay,
      repeatDelay: repeatDelay ?? this.repeatDelay,
      repeatGap: repeatGap ?? this.repeatGap,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is LiquidAccessoryTextScroll &&
        other.title == title &&
        other.subtitle == subtitle &&
        other.speed == speed &&
        other.initialDelay == initialDelay &&
        other.repeatDelay == repeatDelay &&
        other.repeatGap == repeatGap;
  }

  @override
  int get hashCode =>
      Object.hash(title, subtitle, speed, initialDelay, repeatDelay, repeatGap);
}

/// One line that can marquee when it overflows.
///
/// Applications can place this widget in a custom bar. The pills also use it
/// for title and subtitle. The widget owns its ticker. Defaults match
/// [LiquidAccessoryTextScroll]: disabled ellipsis, speed 32, and 1200 ms
/// delays. Reduced motion keeps the ellipsis. Semantics expose [text] unless
/// [excludeSemantics] is true.
class LiquidAccessoryScrollingText extends StatefulWidget {
  /// Creates a scrolling line.
  const LiquidAccessoryScrollingText({
    super.key,
    required this.text,
    required this.style,
    this.policy = LiquidAccessoryTextScrollPolicy.disabled,
    this.active = false,
    this.reduceMotion,
    this.speed = 32,
    this.initialDelay = const Duration(milliseconds: 1200),
    this.repeatDelay = const Duration(milliseconds: 1200),
    this.repeatGap = 32,
    this.excludeSemantics = false,
  });

  /// Full line. Semantics keep this string even while the paint is clipped.
  final String text;

  /// Painted style. The text scaler is applied by [Text].
  final TextStyle style;

  /// When this line may scroll.
  final LiquidAccessoryTextScrollPolicy policy;

  /// Caller or playback active state. Used only by [LiquidAccessoryTextScrollPolicy.whenActive].
  final bool active;

  /// When true, the line uses ellipsis and does not animate.
  ///
  /// Null follows [MediaQueryData.disableAnimations].
  final bool? reduceMotion;

  /// Logical pixels per second.
  final double speed;

  /// Delay before the first cycle.
  final Duration initialDelay;

  /// Delay between cycles.
  final Duration repeatDelay;

  /// Gap between repeated copies.
  final double repeatGap;

  /// When true, this line does not add its own semantics node.
  ///
  /// The pills set this because they already label the complete title.
  final bool excludeSemantics;

  @override
  State<LiquidAccessoryScrollingText> createState() =>
      _LiquidAccessoryScrollingTextState();
}

class _LiquidAccessoryScrollingTextState
    extends State<LiquidAccessoryScrollingText>
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;
  Duration _elapsed = Duration.zero;
  Duration? _lastTick;
  double _textWidth = 0;
  double _textHeight = 0;
  double _viewport = 0;
  bool _overflows = false;
  bool _wantScroll = false;
  bool _syncScheduled = false;

  bool get _policyAllows {
    switch (widget.policy) {
      case LiquidAccessoryTextScrollPolicy.disabled:
        return false;
      case LiquidAccessoryTextScrollPolicy.whenOverflowing:
        return true;
      case LiquidAccessoryTextScrollPolicy.whenActive:
        return widget.active;
    }
  }

  bool _reduceMotion(BuildContext context) {
    return widget.reduceMotion ??
        (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
  }

  bool _shouldScroll(BuildContext context) =>
      _policyAllows &&
      _overflows &&
      !_reduceMotion(context) &&
      widget.speed > 0;

  double get _gap => widget.repeatGap < 0 ? 0.0 : widget.repeatGap;

  double get _cycle => _textWidth + _gap;

  @override
  void didUpdateWidget(covariant LiquidAccessoryScrollingText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text ||
        oldWidget.policy != widget.policy ||
        oldWidget.speed != widget.speed ||
        oldWidget.initialDelay != widget.initialDelay ||
        oldWidget.repeatDelay != widget.repeatDelay ||
        oldWidget.repeatGap != widget.repeatGap) {
      _elapsed = Duration.zero;
      _lastTick = null;
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final style = DefaultTextStyle.of(context).style.merge(widget.style);
    return LayoutBuilder(
      builder: (context, constraints) {
        _measure(constraints.maxWidth, direction, scaler, style);
        final want = _shouldScroll(context);
        if (want != _wantScroll) {
          _wantScroll = want;
          _scheduleTickerSync();
        }
        final line = !want
            ? Text(
                widget.text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: widget.style,
              )
            : _marquee(constraints.maxWidth, direction);
        final painted = ExcludeSemantics(child: line);
        if (widget.excludeSemantics) {
          return painted;
        }
        return Semantics(label: widget.text, child: painted);
      },
    );
  }

  Widget _marquee(double width, TextDirection direction) {
    final cycle = _cycle <= 0 ? 1.0 : _cycle;
    final offset = _offsetFor(_elapsed) % cycle;
    final dx = direction == TextDirection.rtl ? offset : -offset;
    return ClipRect(
      child: SizedBox(
        width: width.isFinite ? width : _textWidth,
        height: _textHeight > 0 ? _textHeight : null,
        child: OverflowBox(
          alignment: AlignmentDirectional.centerStart,
          minWidth: 0,
          maxWidth: double.infinity,
          minHeight: 0,
          maxHeight: _textHeight > 0 ? _textHeight : double.infinity,
          child: Transform.translate(
            offset: Offset(dx, 0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              textDirection: direction,
              children: [
                Text(widget.text, maxLines: 1, style: widget.style),
                SizedBox(width: _gap),
                Text(widget.text, maxLines: 1, style: widget.style),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _measure(
    double width,
    TextDirection direction,
    TextScaler scaler,
    TextStyle style,
  ) {
    if (!width.isFinite || width <= 0) {
      _viewport = width;
      _overflows = false;
      return;
    }
    final painter = TextPainter(
      text: TextSpan(text: widget.text, style: style),
      maxLines: 1,
      textDirection: direction,
      textScaler: scaler,
    )..layout();
    final nextWidth = painter.width;
    final nextHeight = painter.height;
    painter.dispose();
    final widthChanged = (width - _viewport).abs() > 0.5;
    if (widthChanged && _viewport > 0 && _cycle > 0) {
      final fraction = (_offsetFor(_elapsed) % _cycle) / _cycle;
      _viewport = width;
      _textWidth = nextWidth;
      _textHeight = nextHeight;
      _overflows = nextWidth > width + 0.5;
      _elapsed = _elapsedForOffset(fraction * _cycle);
      return;
    }
    _viewport = width;
    _textWidth = nextWidth;
    _textHeight = nextHeight;
    _overflows = nextWidth > width + 0.5;
  }

  double _offsetFor(Duration elapsed) {
    final speed = widget.speed <= 0 ? 32.0 : widget.speed;
    final cycle = _cycle;
    if (cycle <= 0) {
      return 0;
    }
    final travelMs = (cycle / speed) * 1000;
    final initial = widget.initialDelay.inMilliseconds;
    final repeat = widget.repeatDelay.inMilliseconds;
    final t = elapsed.inMilliseconds;
    if (t <= initial) {
      return 0;
    }
    final afterFirst = t - initial;
    final period = travelMs + repeat;
    if (period <= 0) {
      return 0;
    }
    final pos = afterFirst % period;
    if (pos >= travelMs) {
      return 0;
    }
    return (pos / 1000) * speed;
  }

  Duration _elapsedForOffset(double offset) {
    final speed = widget.speed <= 0 ? 32.0 : widget.speed;
    final travel = ((offset / speed) * 1000).round();
    return Duration(milliseconds: widget.initialDelay.inMilliseconds + travel);
  }

  void _scheduleTickerSync() {
    if (_syncScheduled) {
      return;
    }
    _syncScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncScheduled = false;
      if (!mounted) {
        return;
      }
      _syncTicker();
    });
  }

  void _syncTicker() {
    if (_wantScroll) {
      final ticker = _ticker ??= createTicker(_onTick);
      if (!ticker.isActive) {
        _lastTick = null;
        ticker.start();
      }
      return;
    }
    _elapsed = Duration.zero;
    _lastTick = null;
    _ticker?.stop();
  }

  void _onTick(Duration elapsed) {
    if (!mounted) {
      return;
    }
    final last = _lastTick ?? elapsed;
    _lastTick = elapsed;
    setState(() {
      _elapsed += elapsed - last;
    });
  }
}
