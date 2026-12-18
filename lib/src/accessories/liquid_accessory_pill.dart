import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../rendering/dock_row.dart';

/// How much room an accessory has, and whether the dock is minimized.
@immutable
class LiquidAccessoryPresentation {
  /// Creates a presentation snapshot.
  const LiquidAccessoryPresentation({
    required this.compact,
    required this.betweenControls,
    required this.maxWidth,
    required this.maxHeight,
  });

  /// Whether the navigation cluster is compact.
  final bool compact;

  /// Whether this accessory sits between the minimized controls.
  final bool betweenControls;

  /// Width offered to the pill.
  final double maxWidth;

  /// Height offered to the pill.
  final double maxHeight;
}

/// Builds accessory content from the current presentation.
typedef LiquidAccessoryBuilder = Widget Function(
  BuildContext context,
  LiquidAccessoryPresentation presentation,
);

/// Surface tokens for [LiquidAccessoryPill].
///
/// A null style leaves the pill transparent so the dock slot's own plate
/// shows through. Set a fill when the pill should paint its own surface,
/// including when it is used outside a dock.
@immutable
class LiquidAccessoryStyle {
  /// Creates a style.
  const LiquidAccessoryStyle({
    this.fillColor,
    this.fillOpacity = 1,
    this.blurSigma = 0,
    this.borderColor,
    this.borderWidth = 0,
    this.radius = 28,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    this.spacing = 8,
    this.titleSize = 15,
    this.subtitleSize = 12,
    this.titleWeight = FontWeight.w600,
    this.titleColor,
    this.subtitleColor,
    this.progressColor,
  });

  /// Fill. Null skips the pill's own background.
  final Color? fillColor;

  /// Opacity applied to [fillColor].
  final double fillOpacity;

  /// Backdrop blur. Zero skips the filter.
  final double blurSigma;

  /// Border color. Null skips the border.
  final Color? borderColor;

  /// Border width.
  final double borderWidth;

  /// Corner radius of the pill's own surface.
  final double radius;

  /// Padding inside the surface.
  final EdgeInsets padding;

  /// Space between the leading widget, the body, and the actions.
  final double spacing;

  /// Title size before the text scaler.
  final double titleSize;

  /// Subtitle size before the text scaler.
  final double subtitleSize;

  /// Title weight.
  final FontWeight titleWeight;

  /// Title color. Null uses the default text color.
  final Color? titleColor;

  /// Subtitle color. Null uses the title color at lower opacity.
  final Color? subtitleColor;

  /// Progress bar color. Null uses the title color.
  final Color? progressColor;

  /// A copy with the given fields replaced.
  LiquidAccessoryStyle copyWith({
    Color? fillColor,
    double? fillOpacity,
    double? blurSigma,
    Color? borderColor,
    double? borderWidth,
    double? radius,
    EdgeInsets? padding,
    double? spacing,
    double? titleSize,
    double? subtitleSize,
    FontWeight? titleWeight,
    Color? titleColor,
    Color? subtitleColor,
    Color? progressColor,
  }) {
    return LiquidAccessoryStyle(
      fillColor: fillColor ?? this.fillColor,
      fillOpacity: fillOpacity ?? this.fillOpacity,
      blurSigma: blurSigma ?? this.blurSigma,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      radius: radius ?? this.radius,
      padding: padding ?? this.padding,
      spacing: spacing ?? this.spacing,
      titleSize: titleSize ?? this.titleSize,
      subtitleSize: subtitleSize ?? this.subtitleSize,
      titleWeight: titleWeight ?? this.titleWeight,
      titleColor: titleColor ?? this.titleColor,
      subtitleColor: subtitleColor ?? this.subtitleColor,
      progressColor: progressColor ?? this.progressColor,
    );
  }
}

/// General-purpose accessory pill.
///
/// The dock does not interpret the contents. A media session, a game, a
/// mission, a cart, or a timer are all the same pill with different children.
/// Pass [child] or [builder] when the content is not a title and subtitle.
class LiquidAccessoryPill extends StatelessWidget {
  /// Creates a pill.
  const LiquidAccessoryPill({
    super.key,
    this.leading,
    this.artwork,
    this.title,
    this.subtitle,
    this.child,
    this.builder,
    this.actions = const <Widget>[],
    this.progress,
    this.onPressed,
    this.style,
    this.semanticLabel,
  });

  /// Optional widget before the body. [artwork] is used when this is null.
  final Widget? leading;

  /// Optional image or mark. Ignored when [leading] is set.
  final Widget? artwork;

  /// Primary line. Omitted when [child] or [builder] is set.
  final String? title;

  /// Secondary line. Kept whenever the pill has room for it.
  ///
  /// Minimizing the dock does not remove the subtitle. A very short or very
  /// narrow slot does, so the text does not overflow.
  final String? subtitle;

  /// Body that replaces the title and subtitle.
  final Widget? child;

  /// Body that can read the current presentation.
  final LiquidAccessoryBuilder? builder;

  /// Widgets after the body, such as buttons.
  final List<Widget> actions;

  /// Progress from 0 to 1. Null hides the bar.
  final double? progress;

  /// Called when the body is tapped. Action buttons keep their own gestures.
  final VoidCallback? onPressed;

  /// Surface tokens. Null is transparent.
  final LiquidAccessoryStyle? style;

  /// Spoken label for the body. Falls back to [title].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final slot = LiquidDockSlot.maybeOf(context);
    final resolved = style ?? const LiquidAccessoryStyle();
    return LayoutBuilder(
      builder: (context, constraints) {
        final presentation = LiquidAccessoryPresentation(
          compact: slot?.compact ?? false,
          betweenControls: slot?.betweenControls ?? false,
          maxWidth: constraints.maxWidth,
          maxHeight: constraints.maxHeight,
        );
        final body = _body(context, presentation, resolved);
        final content = Padding(
          padding: _fittedPadding(resolved.padding, constraints),
          child: body,
        );
        final labeled = Semantics(
          container: true,
          explicitChildNodes: actions.isNotEmpty,
          button: onPressed != null,
          label: semanticLabel ?? title,
          onTap: onPressed,
          child: onPressed == null
              ? content
              : GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onPressed,
                  child: content,
                ),
        );
        return _surface(resolved, labeled);
      },
    );
  }

  Widget _body(
    BuildContext context,
    LiquidAccessoryPresentation presentation,
    LiquidAccessoryStyle resolved,
  ) {
    final scaler =
        MediaQuery.maybeTextScalerOf(context) ?? TextScaler.noScaling;
    final titleColor =
        resolved.titleColor ?? DefaultTextStyle.of(context).style.color;
    final titleSize = scaler.scale(resolved.titleSize);
    final subtitleSize = scaler.scale(resolved.subtitleSize);
    final lead = leading ?? artwork;
    final custom = builder?.call(context, presentation) ?? child;
    final padding = _fittedPadding(
      resolved.padding,
      BoxConstraints(
        maxWidth: presentation.maxWidth,
        maxHeight: presentation.maxHeight,
      ),
    );
    final innerHeight = presentation.maxHeight.isFinite
        ? presentation.maxHeight - padding.vertical
        : presentation.maxHeight;
    final showSubtitle =
        subtitle != null &&
        custom == null &&
        presentation.maxWidth >= 88 &&
        (!innerHeight.isFinite ||
            innerHeight >= titleSize * 1.1 + subtitleSize * 1.05);
    final middle =
        custom ??
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null)
              Text(
                title!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: titleColor,
                  fontSize: resolved.titleSize,
                  fontWeight: resolved.titleWeight,
                  height: 1.1,
                ),
              ),
            if (showSubtitle)
              Text(
                subtitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: (resolved.subtitleColor ?? titleColor)?.withValues(
                    alpha: resolved.subtitleColor == null ? 0.72 : 1,
                  ),
                  fontSize: resolved.subtitleSize,
                  height: 1.1,
                ),
              ),
          ],
        );
    final sides = (lead != null ? 1 : 0) + actions.length;
    final inner = presentation.maxWidth.isFinite
        ? math.max(0.0, presentation.maxWidth - padding.horizontal)
        : double.infinity;
    final gap = !inner.isFinite || sides == 0
        ? resolved.spacing
        : math.min(resolved.spacing, inner / (sides * 2));
    final gapTotal = gap * sides;
    final textFloor = inner.isFinite ? math.max(48.0, inner * 0.5) : 0.0;
    final textMin = inner.isFinite
        ? math.min(textFloor, math.max(0.0, inner - gapTotal))
        : 0.0;
    final sideBudget = inner.isFinite
        ? math.max(0.0, inner - gapTotal - textMin)
        : double.infinity;
    final sideMax = sides == 0 || !sideBudget.isFinite
        ? double.infinity
        : sideBudget / sides;
    final text = ClipRect(
      child: OverflowBox(
        alignment: AlignmentDirectional.centerStart,
        minHeight: 0,
        maxHeight: double.infinity,
        child: middle,
      ),
    );
    Widget side(Widget child) {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: sideMax),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: child,
        ),
      );
    }

    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Row(
          children: [
            if (lead != null) ...[side(lead), SizedBox(width: gap)],
            Expanded(child: text),
            for (final action in actions) ...[
              SizedBox(width: gap),
              side(action),
            ],
          ],
        ),
        if (progress != null)
          Align(
            alignment: Alignment.bottomCenter,
            child: _ProgressBar(
              value: progress!.clamp(0, 1),
              color:
                  resolved.progressColor ??
                  titleColor ??
                  const Color(0xFFFFFFFF),
            ),
          ),
      ],
    );
  }

  EdgeInsets _fittedPadding(EdgeInsets padding, BoxConstraints constraints) {
    var left = padding.left;
    var right = padding.right;
    var top = padding.top;
    var bottom = padding.bottom;
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;
    if (width.isFinite && left + right > width && left + right > 0) {
      final scale = math.max(0.0, width) / (left + right);
      left *= scale;
      right *= scale;
    }
    if (height.isFinite && top + bottom > height && top + bottom > 0) {
      final scale = math.max(0.0, height) / (top + bottom);
      top *= scale;
      bottom *= scale;
    }
    return EdgeInsets.fromLTRB(left, top, right, bottom);
  }

  Widget _surface(LiquidAccessoryStyle resolved, Widget child) {
    if (resolved.fillColor == null &&
        resolved.blurSigma <= 0 &&
        resolved.borderColor == null) {
      return child;
    }
    final radius = BorderRadius.circular(resolved.radius);
    final fill = resolved.fillColor?.withValues(alpha: resolved.fillOpacity);
    final decorated = DecoratedBox(
      decoration: BoxDecoration(
        color: fill,
        borderRadius: radius,
        border: resolved.borderColor == null
            ? null
            : Border.all(
                color: resolved.borderColor!,
                width: resolved.borderWidth,
              ),
      ),
      child: child,
    );
    if (resolved.blurSigma <= 0) {
      return decorated;
    }
    return ClipRRect(
      borderRadius: radius,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: resolved.blurSigma,
          sigmaY: resolved.blurSigma,
        ),
        child: decorated,
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 3,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: value,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}
