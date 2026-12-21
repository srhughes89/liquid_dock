import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/widgets.dart';

import '../liquid_dock_chrome.dart';
import '../liquid_dock_configuration.dart';
import '../liquid_dock_theme.dart';
import '../liquid_dock_unset.dart';
import '../rendering/dock_row.dart';
import 'liquid_accessory_action.dart';
import 'liquid_accessory_progress.dart';
import 'liquid_accessory_text_scroll.dart';
import 'liquid_artwork_style.dart';

/// How much room an accessory has, and whether the dock is minimized.
@immutable
class LiquidAccessoryPresentation {
  /// Creates a presentation snapshot.
  const LiquidAccessoryPresentation({
    required this.compact,
    required this.betweenControls,
    required this.maxWidth,
    required this.maxHeight,
    this.style = LiquidDockStyle.glass,
    this.keyboardVisible = false,
    this.reduceMotion = false,
  });

  /// Whether the navigation cluster is compact.
  final bool compact;

  /// Whether this accessory sits between the minimized controls.
  final bool betweenControls;

  /// Width offered to the pill.
  final double maxWidth;

  /// Height offered to the pill.
  final double maxHeight;

  /// Plain or Liquid renderer.
  final LiquidDockStyle style;

  /// Whether the software keyboard is open.
  final bool keyboardVisible;

  /// Whether the platform asked for reduced motion.
  final bool reduceMotion;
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
    this.actionSpacing,
    this.titleSize = 15,
    this.subtitleSize = 12,
    this.titleWeight = FontWeight.w600,
    this.titleColor,
    this.subtitleColor,
    this.progressColor,
    this.accentColor,
    this.borderRadius,
    this.fillGradient,
    this.margin = EdgeInsets.zero,
    this.shadowColor,
    this.shadowBlur = 0,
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

  /// Space between the leading widget, the body, and the action group.
  final double spacing;

  /// Space between consecutive accessory actions.
  ///
  /// Null uses [spacing], so existing styles keep one gap for the whole pill.
  /// A smaller value tightens the action group without changing the gap from
  /// artwork or title to the first action.
  final double? actionSpacing;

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

  /// Default color for actions that do not set one.
  final Color? accentColor;

  /// Corner radii. Null uses [radius] on every corner.
  final BorderRadius? borderRadius;

  /// Fill gradient. When set, it replaces [fillColor].
  final Gradient? fillGradient;

  /// Space outside the surface.
  final EdgeInsets margin;

  /// Shadow color. Used when [shadowBlur] is positive.
  final Color? shadowColor;

  /// Shadow blur. Zero skips the shadow.
  final double shadowBlur;

  /// A copy with the given fields replaced.
  ///
  /// Omit a nullable field to keep it. Pass null to clear it. The sentinel
  /// [liquidDockUnset] is the default, so an omitted argument is not a clear.
  LiquidAccessoryStyle copyWith({
    Object? fillColor = liquidDockUnset,
    double? fillOpacity,
    double? blurSigma,
    Object? borderColor = liquidDockUnset,
    double? borderWidth,
    double? radius,
    EdgeInsets? padding,
    double? spacing,
    Object? actionSpacing = liquidDockUnset,
    double? titleSize,
    double? subtitleSize,
    FontWeight? titleWeight,
    Object? titleColor = liquidDockUnset,
    Object? subtitleColor = liquidDockUnset,
    Object? progressColor = liquidDockUnset,
    Object? accentColor = liquidDockUnset,
    Object? borderRadius = liquidDockUnset,
    Object? fillGradient = liquidDockUnset,
    EdgeInsets? margin,
    Object? shadowColor = liquidDockUnset,
    double? shadowBlur,
  }) {
    return LiquidAccessoryStyle(
      fillColor: liquidDockCopy(fillColor, this.fillColor),
      fillOpacity: fillOpacity ?? this.fillOpacity,
      blurSigma: blurSigma ?? this.blurSigma,
      borderColor: liquidDockCopy(borderColor, this.borderColor),
      borderWidth: borderWidth ?? this.borderWidth,
      radius: radius ?? this.radius,
      padding: padding ?? this.padding,
      spacing: spacing ?? this.spacing,
      actionSpacing: liquidDockCopy<double>(actionSpacing, this.actionSpacing),
      titleSize: titleSize ?? this.titleSize,
      subtitleSize: subtitleSize ?? this.subtitleSize,
      titleWeight: titleWeight ?? this.titleWeight,
      titleColor: liquidDockCopy(titleColor, this.titleColor),
      subtitleColor: liquidDockCopy(subtitleColor, this.subtitleColor),
      progressColor: liquidDockCopy(progressColor, this.progressColor),
      accentColor: liquidDockCopy(accentColor, this.accentColor),
      borderRadius: liquidDockCopy(borderRadius, this.borderRadius),
      fillGradient: liquidDockCopy(fillGradient, this.fillGradient),
      margin: margin ?? this.margin,
      shadowColor: liquidDockCopy(shadowColor, this.shadowColor),
      shadowBlur: shadowBlur ?? this.shadowBlur,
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
    this.accessoryActions = const <LiquidAccessoryAction>[],
    this.artworkStyle,
    this.progress,
    this.progressIndicator,
    this.onPressed,
    this.style,
    this.semanticLabel,
    this.textScroll = const LiquidAccessoryTextScroll(),
    this.textScrollActive = false,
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

  /// Structured actions. Each one chooses which presentations show it.
  final List<LiquidAccessoryAction> accessoryActions;

  /// Artwork colors. Applied in Plain mode and ignored in Liquid mode.
  final LiquidArtworkStyle? artworkStyle;

  /// Determinate horizontal progress from 0 to 1. Null hides it.
  ///
  /// Prefer [progressIndicator] when the accessory needs a ring, a label,
  /// indeterminate motion, or its own colors. This value is the historical
  /// bar and is ignored when [progressIndicator] is set.
  final double? progress;

  /// Structured progress. Null falls back to [progress].
  final LiquidAccessoryProgress? progressIndicator;

  /// Called when the body is tapped. Action buttons keep their own gestures.
  final VoidCallback? onPressed;

  /// Surface tokens. Null is transparent.
  final LiquidAccessoryStyle? style;

  /// Spoken label for the body. Falls back to [title].
  final String? semanticLabel;

  /// Title and subtitle scrolling. The default keeps the current ellipsis.
  final LiquidAccessoryTextScroll textScroll;

  /// Active state used by [LiquidAccessoryTextScrollPolicy.whenActive].
  ///
  /// Media pills pass playback here. A game or mission passes its own active
  /// flag. Ignored when the policy is not [LiquidAccessoryTextScrollPolicy.whenActive].
  final bool textScrollActive;

  @override
  Widget build(BuildContext context) {
    final slot = LiquidDockSlot.maybeOf(context);
    final resolved = _resolvedStyle(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final presentation = LiquidAccessoryPresentation(
          compact: slot?.compact ?? false,
          betweenControls: slot?.betweenControls ?? false,
          maxWidth: constraints.maxWidth,
          maxHeight: constraints.maxHeight,
          style: slot?.style ?? LiquidDockChrome.styleOf(context),
          keyboardVisible:
              slot?.keyboardVisible ??
              MediaQuery.viewInsetsOf(context).bottom > 0,
          reduceMotion:
              slot?.reduceMotion ?? MediaQuery.disableAnimationsOf(context),
        );
        final body = _body(context, presentation, resolved);
        final content = Padding(
          padding: _fittedPadding(resolved.padding, constraints),
          child: body,
        );
        final labeled = Semantics(
          container: true,
          explicitChildNodes: actions.isNotEmpty || accessoryActions.isNotEmpty,
          button: onPressed != null,
          label: semanticLabel ?? title,
          onTap: onPressed,
          child: content,
        );
        final painted = _surface(context, resolved, labeled);
        final plain =
            LiquidDockChrome.styleOf(context) == LiquidDockStyle.plain;
        if (!plain || !constraints.maxHeight.isFinite) {
          return painted;
        }
        return SizedBox(
          width: constraints.maxWidth,
          height: constraints.maxHeight,
          child: painted,
        );
      },
    );
  }

  LiquidAccessoryStyle _resolvedStyle(BuildContext context) {
    final base = style ?? const LiquidAccessoryStyle();
    final plain = LiquidDockChrome.styleOf(context) == LiquidDockStyle.plain;
    if (!plain) {
      return base;
    }
    final artwork = artworkStyle;
    final theme = LiquidDockThemeHost.maybeOf(context);
    final fallbackFill =
        theme?.resolvedPlainBackground ?? const Color(0xFF1C1C1E);
    final fill = artwork?.background ?? base.fillColor ?? fallbackFill;
    final foreground =
        artwork?.foreground ?? base.titleColor ?? _contrastOn(fill);
    final corners =
        base.borderRadius ??
        const BorderRadius.vertical(top: Radius.circular(16));
    return base.copyWith(
      fillColor: fill,
      fillOpacity: artwork?.background != null
          ? 1
          : (base.fillColor == null ? fill.a : base.fillOpacity),
      titleColor: foreground,
      subtitleColor: artwork?.subtitle ?? base.subtitleColor,
      accentColor: artwork?.accent ?? base.accentColor ?? foreground,
      progressColor: artwork?.accent ?? base.progressColor,
      fillGradient: artwork?.gradient ?? base.fillGradient,
      borderRadius: corners,
    );
  }

  Color _contrastOn(Color fill) {
    return fill.computeLuminance() > 0.45
        ? const Color(0xFF141210)
        : const Color(0xFFF7F4EF);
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
    final resolvedProgress =
        progressIndicator ??
        (progress == null ? null : LiquidAccessoryProgress.bar(progress!));
    final showProgress =
        resolvedProgress != null &&
        resolvedProgress.shows(
          plain: LiquidDockChrome.styleOf(context) == LiquidDockStyle.plain,
          minimized: presentation.compact || presentation.betweenControls,
        );
    final progressColor =
        resolvedProgress?.color ??
        resolved.progressColor ??
        titleColor ??
        const Color(0xFFFFFFFF);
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
              LiquidAccessoryScrollingText(
                text: title!,
                policy: textScroll.title,
                active: textScrollActive,
                reduceMotion:
                    presentation.reduceMotion ||
                    (MediaQuery.maybeDisableAnimationsOf(context) ?? false),
                speed: textScroll.speed,
                initialDelay: textScroll.initialDelay,
                repeatDelay: textScroll.repeatDelay,
                repeatGap: textScroll.repeatGap,
                excludeSemantics: true,
                style: TextStyle(
                  color: titleColor,
                  fontSize: resolved.titleSize,
                  fontWeight: resolved.titleWeight,
                  height: 1.1,
                ),
              ),
            if (showSubtitle)
              LiquidAccessoryScrollingText(
                text: subtitle!,
                policy: textScroll.subtitle,
                active: textScrollActive,
                reduceMotion:
                    presentation.reduceMotion ||
                    (MediaQuery.maybeDisableAnimationsOf(context) ?? false),
                speed: textScroll.speed,
                initialDelay: textScroll.initialDelay,
                repeatDelay: textScroll.repeatDelay,
                repeatGap: textScroll.repeatGap,
                excludeSemantics: true,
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
    final plain = LiquidDockChrome.styleOf(context) == LiquidDockStyle.plain;
    final minimized = presentation.compact || presentation.betweenControls;
    final trailing = <({Widget child, double? spacing})>[
      for (final action in actions) (child: action, spacing: null),
      for (final action in accessoryActions)
        if (action.shows(plain: plain, minimized: minimized))
          (
            child: LiquidAccessoryActionButton(
              action: action,
              fallbackColor:
                  action.color ??
                  resolved.accentColor ??
                  titleColor ??
                  const Color(0xFFF7F4EF),
            ),
            spacing: action.spacing,
          ),
    ];
    final circular =
        showProgress &&
        resolvedProgress.kind == LiquidAccessoryProgressKind.circular;
    final sides = (lead != null ? 1 : 0) + (circular ? 1 : 0) + trailing.length;
    final inner = presentation.maxWidth.isFinite
        ? math.max(0.0, presentation.maxWidth - padding.horizontal)
        : double.infinity;
    final groupActionSpacing = resolved.actionSpacing ?? resolved.spacing;
    final requestedGaps = <double>[
      if (lead != null) resolved.spacing,
      if (circular) resolved.spacing,
      for (var index = 0; index < trailing.length; index++)
        trailing[index].spacing ??
            (index == 0 ? resolved.spacing : groupActionSpacing),
    ];
    final requestedTotal = requestedGaps.fold<double>(
      0,
      (sum, gap) => sum + gap,
    );
    final scale = !inner.isFinite || requestedTotal <= 0
        ? 1.0
        : math.min(1.0, inner / (requestedTotal * 2));
    final gaps = [for (final gap in requestedGaps) gap * scale];
    final gapTotal = gaps.fold<double>(0, (sum, gap) => sum + gap);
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

    final ring = circular
        ? LiquidAccessoryProgressView(
            progress: resolvedProgress,
            color: progressColor,
            diameter: _ringDiameter(presentation, resolvedProgress, padding),
            reduceMotion:
                presentation.reduceMotion ||
                (MediaQuery.maybeDisableAnimationsOf(context) ?? false),
          )
        : null;
    var gapIndex = 0;
    final bodyChildren = <Widget>[
      if (lead != null) ...[side(lead), SizedBox(width: gaps[gapIndex++])],
      Expanded(child: text),
    ];
    final pressed = onPressed;
    final bodyTap = pressed == null
        ? Row(children: bodyChildren)
        : GestureDetector(
            key: const Key('liquid-dock-accessory-body'),
            behavior: HitTestBehavior.opaque,
            onTap: pressed,
            child: Row(children: bodyChildren),
          );

    final barSpec = showProgress ? resolvedProgress : null;
    final bar = barSpec?.kind == LiquidAccessoryProgressKind.horizontal;
    final barHeight = bar
        ? math.max(4.0, barSpec?.extent ?? barSpec?.strokeWidth ?? 4)
        : 0.0;
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: barHeight == 0 ? 0 : barHeight + 4),
          child: Row(
            children: [
              if (ring != null) ...[ring, SizedBox(width: gaps[gapIndex++])],
              Expanded(child: bodyTap),
              for (final action in trailing) ...[
                SizedBox(width: gaps[gapIndex++]),
                side(action.child),
              ],
            ],
          ),
        ),
        if (bar)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: barHeight,
            child: LiquidAccessoryProgressView(
              progress: barSpec!,
              color: progressColor,
              diameter: barHeight,
              reduceMotion:
                  presentation.reduceMotion ||
                  (MediaQuery.maybeDisableAnimationsOf(context) ?? false),
            ),
          ),
      ],
    );
  }

  double _ringDiameter(
    LiquidAccessoryPresentation presentation,
    LiquidAccessoryProgress progress,
    EdgeInsets padding,
  ) {
    final requested = progress.extent ?? 32;
    if (!presentation.maxHeight.isFinite) {
      return requested;
    }
    final available = math.max(0.0, presentation.maxHeight - padding.vertical);
    if (available <= 0) {
      return requested;
    }
    return math.min(requested, available);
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

  Widget _surface(
    BuildContext context,
    LiquidAccessoryStyle resolved,
    Widget child,
  ) {
    if (resolved.fillColor == null &&
        resolved.fillGradient == null &&
        resolved.blurSigma <= 0 &&
        resolved.borderColor == null &&
        resolved.shadowBlur <= 0) {
      return child;
    }
    final radius =
        resolved.borderRadius ?? BorderRadius.circular(resolved.radius);
    final fill = resolved.fillGradient == null
        ? resolved.fillColor?.withValues(alpha: resolved.fillOpacity)
        : null;
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final decorated = AnimatedContainer(
      duration: reduce ? Duration.zero : const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      margin: resolved.margin,
      decoration: BoxDecoration(
        color: fill,
        gradient: resolved.fillGradient,
        borderRadius: radius,
        border: resolved.borderColor == null
            ? null
            : Border.all(
                color: resolved.borderColor!,
                width: resolved.borderWidth,
              ),
        boxShadow: resolved.shadowBlur <= 0
            ? null
            : [
                BoxShadow(
                  color: resolved.shadowColor ?? const Color(0x33000000),
                  blurRadius: resolved.shadowBlur,
                ),
              ],
      ),
      child: ClipRRect(borderRadius: radius, child: child),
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
