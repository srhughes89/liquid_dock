import 'package:flutter/widgets.dart';

import 'liquid_dock_configuration.dart';
import 'liquid_dock_unset.dart';

/// Optional paint overrides for one dock surface.
///
/// Null fields inherit the shared [LiquidDockTheme]. Ordinary docks leave
/// every surface null and keep one fill, one blur family, and one border.
/// [plated] false shows the slot child without a dock plate, which is how an
/// accessory that already paints its own glass avoids a second surface.
@immutable
class LiquidDockSurface {
  /// Creates a surface override.
  const LiquidDockSurface({
    this.fillColor,
    this.fillOpacity,
    this.blurSigma,
    this.borderColor,
    this.borderWidth,
    this.shadowBlur,
    this.plated = true,
  });

  /// Fill color before opacity. Null uses [LiquidDockTheme.fillColor].
  final Color? fillColor;

  /// Fill opacity. Null uses [LiquidDockTheme.fillOpacity].
  final double? fillOpacity;

  /// Backdrop blur. Null uses the surface's theme sigma.
  final double? blurSigma;

  /// Border color. Null uses [LiquidDockTheme.borderColor].
  final Color? borderColor;

  /// Border width. Null uses [LiquidDockTheme.borderWidth].
  final double? borderWidth;

  /// Shadow blur. Null uses [LiquidDockTheme.shadowBlur]. Zero removes it.
  final double? shadowBlur;

  /// Whether this slot draws a dock plate around its child.
  final bool plated;

  /// A copy with the given fields replaced.
  ///
  /// Omit a nullable field to keep it. Pass null to clear it.
  LiquidDockSurface copyWith({
    Object? fillColor = liquidDockUnset,
    Object? fillOpacity = liquidDockUnset,
    Object? blurSigma = liquidDockUnset,
    Object? borderColor = liquidDockUnset,
    Object? borderWidth = liquidDockUnset,
    Object? shadowBlur = liquidDockUnset,
    bool? plated,
  }) {
    return LiquidDockSurface(
      fillColor: liquidDockCopy(fillColor, this.fillColor),
      fillOpacity: liquidDockCopy(fillOpacity, this.fillOpacity),
      blurSigma: liquidDockCopy(blurSigma, this.blurSigma),
      borderColor: liquidDockCopy(borderColor, this.borderColor),
      borderWidth: liquidDockCopy(borderWidth, this.borderWidth),
      shadowBlur: liquidDockCopy(shadowBlur, this.shadowBlur),
      plated: plated ?? this.plated,
    );
  }

  /// Fill painted for this surface.
  Color fillFor(LiquidDockTheme theme) {
    final color = fillColor ?? theme.fillColor;
    if (theme.opaque) return color.withValues(alpha: 1);
    return color.withValues(alpha: fillOpacity ?? theme.fillOpacity);
  }
}

/// Visual and dimensional tokens for a dock.
///
/// Both renderers read these tokens. A zero blur sigma, or [opaque], skips
/// the backdrop filter and paints [fillColor] directly.
@immutable
class LiquidDockTheme {
  /// Creates a theme.
  const LiquidDockTheme({
    required this.brightness,
    required this.fillColor,
    required this.selectedColor,
    required this.unselectedColor,
    required this.borderColor,
    required this.labelColor,
    this.borderWidth = 0.6,
    this.shadowColor = const Color(0x33000000),
    this.shadowBlur = 16,
    this.shadowOffset = const Offset(0, 6),
    this.indicatorColor,
    this.indicatorGradient,
    this.indicatorBorderColor,
    this.indicatorBorderWidth,
    this.indicatorHeight = 80,
    this.indicatorRadius = 28,
    this.indicatorInset = 4,
    this.compactIndicator = LiquidDockCompactIndicator.visible,
    this.compactGap = 8,
    this.minimizeCurve = Curves.easeOutCubic,
    this.indicatorCurve = Curves.easeOutCubic,
    this.fillOpacity = 0.86,
    this.barHeight = 62,
    this.bottomGap = 16,
    this.radius = 36,
    this.horizontalMargin = 8,
    this.trailingGap = 24,
    this.topAccessoryHeight = 48,
    this.plainAccessoryHeight = 64,
    this.topAccessoryGap = 8,
    this.collapsedInset = 14,
    this.iconSize = 24,
    this.selectedIconSize = 28,
    this.iconLabelGap = 2,
    this.labelFontSize = 11,
    this.labelHeight = 1.15,
    this.labelWeight = FontWeight.w600,
    this.minTouchTarget = 48,
    this.maxTouchTarget = 64,
    this.blurSigma = 28,
    this.trailingBlurSigma = 22,
    this.topAccessoryBlurSigma = 28,
    this.maxWidth,
    this.dockAlignment = Alignment.bottomCenter,
    this.minimizeDuration = const Duration(milliseconds: 100),
    this.indicatorDuration = const Duration(milliseconds: 300),
    this.opaque = false,
    this.clusterSurface,
    this.trailingSurface,
    this.topSurface,
    this.plainBackground,
    this.plainBackgroundOpacity = 1,
  });

  /// Dark appearance using the approved reference colors.
  const LiquidDockTheme.dark()
    : this(
        brightness: Brightness.dark,
        fillColor: const Color(0xFF1C1C1E),
        fillOpacity: 0.62,
        selectedColor: const Color(0xFF8EC8FF),
        unselectedColor: const Color(0xC7FFFFFF),
        borderColor: const Color(0x55FFFFFF),
        labelColor: const Color(0xFFFFFFFF),
        indicatorColor: const Color(0x38FFFFFF),
        indicatorBorderColor: const Color(0x66FFFFFF),
      );

  /// Light appearance using the approved reference colors.
  const LiquidDockTheme.light()
    : this(
        brightness: Brightness.light,
        fillColor: const Color(0xFFF4F4F2),
        selectedColor: const Color(0xFF0B4F8A),
        unselectedColor: const Color(0xFF3A3A3A),
        borderColor: const Color(0x663A3A3A),
        labelColor: const Color(0xFF111111),
        fillOpacity: 0.78,
        indicatorColor: const Color(0x99FFFFFF),
        indicatorBorderColor: const Color(0x66000000),
      );

  /// Opaque dark appearance for platforms or settings that skip blur.
  const LiquidDockTheme.opaqueDark()
    : this(
        brightness: Brightness.dark,
        fillColor: const Color(0xFF2A2A2A),
        selectedColor: const Color(0xFF0A6BC3),
        unselectedColor: const Color(0xFFFFFFFF),
        borderColor: const Color(0xFFFFFFFF),
        labelColor: const Color(0xFFFFFFFF),
        fillOpacity: 1,
        blurSigma: 0,
        trailingBlurSigma: 0,
        topAccessoryBlurSigma: 0,
        opaque: true,
      );

  /// Opaque light appearance for platforms or settings that skip blur.
  const LiquidDockTheme.opaqueLight()
    : this(
        brightness: Brightness.light,
        fillColor: const Color(0xFFF4F4F2),
        selectedColor: const Color(0xFF0A6BC3),
        unselectedColor: const Color(0xFF111111),
        borderColor: const Color(0xFF111111),
        labelColor: const Color(0xFF111111),
        fillOpacity: 1,
        blurSigma: 0,
        trailingBlurSigma: 0,
        topAccessoryBlurSigma: 0,
        opaque: true,
      );

  /// Brightness this palette was built for.
  final Brightness brightness;

  /// Cluster and accessory fill before [fillOpacity] is applied.
  final Color fillColor;

  /// Opacity of [fillColor] when [opaque] is false.
  final double fillOpacity;

  /// Color for the selected destination.
  final Color selectedColor;

  /// Color for destinations that are not selected.
  final Color unselectedColor;

  /// Border color.
  final Color borderColor;

  /// Border width in logical pixels.
  final double borderWidth;

  /// Shadow color. A zero [shadowBlur] removes the shadow.
  final Color shadowColor;

  /// Shadow blur radius.
  final double shadowBlur;

  /// Shadow offset.
  final Offset shadowOffset;

  /// Selection indicator fill. Null uses a neutral translucent fill.
  ///
  /// The indicator is not painted in [selectedColor]. That color is the
  /// selected icon and label, so the two stay distinguishable.
  final Color? indicatorColor;

  /// Selection indicator border. Null uses a hairline contrast border.
  final Color? indicatorBorderColor;

  /// Maximum selection-indicator thickness.
  ///
  /// The painted height is the cluster height minus [indicatorInset] on both
  /// sides, capped by this value. The default cap is large enough that the
  /// indicator fills the cluster.
  final double indicatorHeight;

  /// Selection indicator corner radius.
  final double indicatorRadius;

  /// Space between the indicator and the cluster edge.
  final double indicatorInset;

  /// Indicator treatment for a minimized destination circle.
  ///
  /// [LiquidDockCompactIndicator.visible] draws the expanded indicator inside
  /// the minimized circle. [LiquidDockCompactIndicator.hidden] leaves that
  /// circle uniform. The expanded
  /// indicator is unchanged.
  final LiquidDockCompactIndicator compactIndicator;

  /// Space between a minimized circle and the accessory sitting between the
  /// controls. Zero lets that accessory meet the circles.
  final double compactGap;

  /// Curve for collapse and expand.
  final Curve minimizeCurve;

  /// Curve for the selection indicator.
  final Curve indicatorCurve;

  /// Fill painted for the selection indicator.
  ///
  /// Ignored when [indicatorGradient] is set.
  Color get resolvedIndicatorColor =>
      indicatorColor ??
      (brightness == Brightness.dark
          ? const Color(0x38FFFFFF)
          : const Color(0x99FFFFFF));

  /// Optional gradient painted instead of [resolvedIndicatorColor].
  final Gradient? indicatorGradient;

  /// Border width of the selection indicator.
  ///
  /// Null uses [borderWidth].
  final double? indicatorBorderWidth;

  /// Width painted around the selection indicator.
  double get resolvedIndicatorBorderWidth =>
      indicatorBorderWidth ?? borderWidth;

  /// Fill of the traditional bar. Null uses [fillColor].
  final Color? plainBackground;

  /// Opacity of [plainBackground], or of [fillColor] when that is null.
  final double plainBackgroundOpacity;

  /// Resolved traditional-bar fill.
  Color get resolvedPlainBackground {
    final color = plainBackground ?? fillColor;
    return color.withValues(alpha: plainBackgroundOpacity);
  }

  /// Border painted around the selection indicator.
  Color get resolvedIndicatorBorder =>
      indicatorBorderColor ??
      (brightness == Brightness.dark
          ? const Color(0x66FFFFFF)
          : const Color(0x66000000));

  /// Label color.
  final Color labelColor;

  /// Expanded cluster height before text scale and touch-target growth.
  final double barHeight;

  /// Gap between the cluster and the bottom of the dock.
  final double bottomGap;

  /// Corner radius token for the later renderer.
  final double radius;

  /// Horizontal inset token. The scaffold may apply a further margin.
  final double horizontalMargin;

  /// Gap between the cluster and the trailing accessory.
  final double trailingGap;

  /// Height of the top accessory slot in Liquid mode.
  final double topAccessoryHeight;

  /// Height of the accessory above a Plain bar.
  ///
  /// Plain uses this instead of [topAccessoryHeight] so the traditional row
  /// can hold artwork and actions without changing the Liquid slot.
  final double plainAccessoryHeight;

  /// Gap between the top accessory and the cluster.
  final double topAccessoryGap;

  /// How many pixels the compact cluster is shorter than [barHeight].
  final double collapsedInset;

  /// Unselected icon size.
  final double iconSize;

  /// Selected icon size. Larger than [iconSize] so the active destination
  /// stays prominent inside the indicator.
  final double selectedIconSize;

  /// Space between an icon and its label.
  final double iconLabelGap;

  /// Label size before the ambient text scaler.
  final double labelFontSize;

  /// Line-height multiplier for labels.
  final double labelHeight;

  /// Label weight.
  final FontWeight labelWeight;

  /// Maximum dock width. Null lets the parent decide.
  ///
  /// A value here centers or aligns the dock inside a wider slot. It does not
  /// choose where the application mounts the dock.
  final double? maxWidth;

  /// Horizontal alignment used when [maxWidth] is narrower than the parent.
  final Alignment dockAlignment;

  /// Minimum control extent, in logical pixels.
  final double minTouchTarget;

  /// Maximum touch-target growth under large text.
  final double maxTouchTarget;

  /// Cluster blur sigma for the later glass renderer.
  final double blurSigma;

  /// Trailing-slot blur sigma for the later glass renderer.
  final double trailingBlurSigma;

  /// Top-accessory blur sigma for the later glass renderer.
  final double topAccessoryBlurSigma;

  /// Collapse and expand duration before reduced motion.
  final Duration minimizeDuration;

  /// Selection indicator duration before reduced motion.
  final Duration indicatorDuration;

  /// Whether blur should be skipped.
  final bool opaque;

  /// Navigation cluster overrides. Null uses the shared theme.
  final LiquidDockSurface? clusterSurface;

  /// Trailing slot overrides. Null uses [trailingBlurSigma] and the shared fill.
  final LiquidDockSurface? trailingSurface;

  /// Top slot overrides. Null uses [topAccessoryBlurSigma] and the shared fill.
  final LiquidDockSurface? topSurface;

  /// Fill actually painted by the foundation surface.
  Color get resolvedFill =>
      fillColor.withValues(alpha: opaque ? 1 : fillOpacity);

  /// Theme for [brightness], or [fallback] when media data is missing.
  static LiquidDockTheme forBrightness(Brightness brightness) {
    return brightness == Brightness.dark
        ? const LiquidDockTheme.dark()
        : const LiquidDockTheme.light();
  }

  /// Light theme used when no brightness is available.
  static const LiquidDockTheme fallback = LiquidDockTheme.light();

  /// Dark appearance matched to the reference navigation screenshots.
  ///
  /// The selected foreground is the reference blue. General-purpose defaults
  /// use a lighter selected color so the indicator and the glyph stay apart.
  const LiquidDockTheme.referenceDark()
    : this(
        brightness: Brightness.dark,
        fillColor: const Color(0xFF1A1A1C),
        fillOpacity: 0.58,
        selectedColor: const Color(0xFF187DBF),
        unselectedColor: const Color(0xC7FFFFFF),
        borderColor: const Color(0x59FFFFFF),
        labelColor: const Color(0xFFFFFFFF),
        indicatorColor: const Color(0x40FFFFFF),
        indicatorBorderColor: const Color(0x73FFFFFF),
        blurSigma: 26,
        trailingBlurSigma: 22,
        topAccessoryBlurSigma: 26,
      );

  /// Returns a copy with the given fields replaced.
  ///
  /// Nullable overrides such as [indicatorColor], [maxWidth], and the surface
  /// slots keep their current value when omitted. Pass null to clear one
  /// without changing the others.
  LiquidDockTheme copyWith({
    Brightness? brightness,
    Color? fillColor,
    double? fillOpacity,
    Color? selectedColor,
    Color? unselectedColor,
    Color? borderColor,
    double? borderWidth,
    Color? shadowColor,
    double? shadowBlur,
    Offset? shadowOffset,
    Object? indicatorColor = liquidDockUnset,
    Object? indicatorGradient = liquidDockUnset,
    Object? indicatorBorderColor = liquidDockUnset,
    Object? indicatorBorderWidth = liquidDockUnset,
    double? indicatorHeight,
    double? indicatorRadius,
    double? indicatorInset,
    LiquidDockCompactIndicator? compactIndicator,
    double? compactGap,
    Curve? minimizeCurve,
    Curve? indicatorCurve,
    Color? labelColor,
    double? barHeight,
    double? bottomGap,
    double? radius,
    double? horizontalMargin,
    double? trailingGap,
    double? topAccessoryHeight,
    double? plainAccessoryHeight,
    double? topAccessoryGap,
    double? collapsedInset,
    double? iconSize,
    double? selectedIconSize,
    double? iconLabelGap,
    double? labelFontSize,
    double? labelHeight,
    FontWeight? labelWeight,
    Object? maxWidth = liquidDockUnset,
    Alignment? dockAlignment,
    double? minTouchTarget,
    double? maxTouchTarget,
    double? blurSigma,
    double? trailingBlurSigma,
    double? topAccessoryBlurSigma,
    Duration? minimizeDuration,
    Duration? indicatorDuration,
    bool? opaque,
    Object? clusterSurface = liquidDockUnset,
    Object? trailingSurface = liquidDockUnset,
    Object? topSurface = liquidDockUnset,
    Object? plainBackground = liquidDockUnset,
    double? plainBackgroundOpacity,
  }) {
    return LiquidDockTheme(
      brightness: brightness ?? this.brightness,
      fillColor: fillColor ?? this.fillColor,
      fillOpacity: fillOpacity ?? this.fillOpacity,
      selectedColor: selectedColor ?? this.selectedColor,
      unselectedColor: unselectedColor ?? this.unselectedColor,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowBlur: shadowBlur ?? this.shadowBlur,
      shadowOffset: shadowOffset ?? this.shadowOffset,
      indicatorColor: liquidDockCopy(indicatorColor, this.indicatorColor),
      indicatorGradient: liquidDockCopy(
        indicatorGradient,
        this.indicatorGradient,
      ),
      indicatorBorderColor: liquidDockCopy(
        indicatorBorderColor,
        this.indicatorBorderColor,
      ),
      indicatorBorderWidth: liquidDockCopy(
        indicatorBorderWidth,
        this.indicatorBorderWidth,
      ),
      indicatorHeight: indicatorHeight ?? this.indicatorHeight,
      indicatorRadius: indicatorRadius ?? this.indicatorRadius,
      indicatorInset: indicatorInset ?? this.indicatorInset,
      compactIndicator: compactIndicator ?? this.compactIndicator,
      compactGap: compactGap ?? this.compactGap,
      minimizeCurve: minimizeCurve ?? this.minimizeCurve,
      indicatorCurve: indicatorCurve ?? this.indicatorCurve,
      labelColor: labelColor ?? this.labelColor,
      barHeight: barHeight ?? this.barHeight,
      bottomGap: bottomGap ?? this.bottomGap,
      radius: radius ?? this.radius,
      horizontalMargin: horizontalMargin ?? this.horizontalMargin,
      trailingGap: trailingGap ?? this.trailingGap,
      topAccessoryHeight: topAccessoryHeight ?? this.topAccessoryHeight,
      plainAccessoryHeight: plainAccessoryHeight ?? this.plainAccessoryHeight,
      topAccessoryGap: topAccessoryGap ?? this.topAccessoryGap,
      collapsedInset: collapsedInset ?? this.collapsedInset,
      iconSize: iconSize ?? this.iconSize,
      selectedIconSize: selectedIconSize ?? this.selectedIconSize,
      iconLabelGap: iconLabelGap ?? this.iconLabelGap,
      labelFontSize: labelFontSize ?? this.labelFontSize,
      labelHeight: labelHeight ?? this.labelHeight,
      labelWeight: labelWeight ?? this.labelWeight,
      maxWidth: liquidDockCopy(maxWidth, this.maxWidth),
      dockAlignment: dockAlignment ?? this.dockAlignment,
      minTouchTarget: minTouchTarget ?? this.minTouchTarget,
      maxTouchTarget: maxTouchTarget ?? this.maxTouchTarget,
      blurSigma: blurSigma ?? this.blurSigma,
      trailingBlurSigma: trailingBlurSigma ?? this.trailingBlurSigma,
      topAccessoryBlurSigma:
          topAccessoryBlurSigma ?? this.topAccessoryBlurSigma,
      minimizeDuration: minimizeDuration ?? this.minimizeDuration,
      indicatorDuration: indicatorDuration ?? this.indicatorDuration,
      opaque: opaque ?? this.opaque,
      clusterSurface: liquidDockCopy(clusterSurface, this.clusterSurface),
      trailingSurface: liquidDockCopy(trailingSurface, this.trailingSurface),
      topSurface: liquidDockCopy(topSurface, this.topSurface),
      plainBackground: liquidDockCopy(plainBackground, this.plainBackground),
      plainBackgroundOpacity:
          plainBackgroundOpacity ?? this.plainBackgroundOpacity,
    );
  }
}

/// Exposes the dock theme to accessories painted inside it.
class LiquidDockThemeHost extends InheritedWidget {
  /// Creates a theme host.
  const LiquidDockThemeHost({
    super.key,
    required this.theme,
    required super.child,
  });

  /// Theme used by the dock that owns this subtree.
  final LiquidDockTheme theme;

  /// The theme above [context], if a dock provided one.
  static LiquidDockTheme? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<LiquidDockThemeHost>()
        ?.theme;
  }

  @override
  bool updateShouldNotify(LiquidDockThemeHost oldWidget) {
    return oldWidget.theme != theme;
  }
}
