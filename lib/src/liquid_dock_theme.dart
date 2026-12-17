import 'package:flutter/widgets.dart';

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
    this.indicatorHeight = 36,
    this.indicatorRadius = 18,
    this.minimizeCurve = Curves.easeOutCubic,
    this.indicatorCurve = Curves.easeOutCubic,
    this.fillOpacity = 0.86,
    this.barHeight = 62,
    this.bottomGap = 16,
    this.radius = 36,
    this.horizontalMargin = 8,
    this.trailingGap = 24,
    this.topAccessoryHeight = 48,
    this.topAccessoryGap = 8,
    this.collapsedInset = 14,
    this.iconSize = 28,
    this.labelFontSize = 10,
    this.labelHeight = 1.2,
    this.minTouchTarget = 48,
    this.maxTouchTarget = 64,
    this.blurSigma = 50,
    this.trailingBlurSigma = 30,
    this.topAccessoryBlurSigma = 60,
    this.minimizeDuration = const Duration(milliseconds: 100),
    this.indicatorDuration = const Duration(milliseconds: 300),
    this.opaque = false,
  });

  /// Dark appearance using the approved reference colors.
  const LiquidDockTheme.dark()
    : this(
        brightness: Brightness.dark,
        fillColor: const Color(0xFF2A2A2A),
        selectedColor: const Color(0xFF0A6BC3),
        unselectedColor: const Color(0xB3FFFFFF),
        borderColor: const Color(0x8AFFFFFF),
        labelColor: const Color(0xFFFFFFFF),
      );

  /// Light appearance using the approved reference colors.
  const LiquidDockTheme.light()
    : this(
        brightness: Brightness.light,
        fillColor: const Color(0xFFE6E6E2),
        selectedColor: const Color(0xFF0A6BC3),
        unselectedColor: const Color(0xFF4B4B4B),
        borderColor: const Color(0xFF6A6A6A),
        labelColor: const Color(0xFF111111),
        fillOpacity: 0.92,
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

  /// Selection indicator color. Falls back to [selectedColor].
  final Color? indicatorColor;

  /// Selection indicator thickness.
  final double indicatorHeight;

  /// Selection indicator corner radius.
  final double indicatorRadius;

  /// Curve for collapse and expand.
  final Curve minimizeCurve;

  /// Curve for the selection indicator.
  final Curve indicatorCurve;

  /// Color painted for the selection indicator.
  Color get resolvedIndicatorColor => indicatorColor ?? selectedColor;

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

  /// Height of the top accessory slot.
  final double topAccessoryHeight;

  /// Gap between the top accessory and the cluster.
  final double topAccessoryGap;

  /// How many pixels the compact cluster is shorter than [barHeight].
  final double collapsedInset;

  /// Icon size token.
  final double iconSize;

  /// Label size before the ambient text scaler.
  final double labelFontSize;

  /// Line-height multiplier for labels.
  final double labelHeight;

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

  /// Returns a copy with the given fields replaced.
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
    Color? indicatorColor,
    double? indicatorHeight,
    double? indicatorRadius,
    Curve? minimizeCurve,
    Curve? indicatorCurve,
    Color? labelColor,
    double? barHeight,
    double? bottomGap,
    double? radius,
    double? horizontalMargin,
    double? trailingGap,
    double? topAccessoryHeight,
    double? topAccessoryGap,
    double? collapsedInset,
    double? iconSize,
    double? labelFontSize,
    double? labelHeight,
    double? minTouchTarget,
    double? maxTouchTarget,
    double? blurSigma,
    double? trailingBlurSigma,
    double? topAccessoryBlurSigma,
    Duration? minimizeDuration,
    Duration? indicatorDuration,
    bool? opaque,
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
      indicatorColor: indicatorColor ?? this.indicatorColor,
      indicatorHeight: indicatorHeight ?? this.indicatorHeight,
      indicatorRadius: indicatorRadius ?? this.indicatorRadius,
      minimizeCurve: minimizeCurve ?? this.minimizeCurve,
      indicatorCurve: indicatorCurve ?? this.indicatorCurve,
      labelColor: labelColor ?? this.labelColor,
      barHeight: barHeight ?? this.barHeight,
      bottomGap: bottomGap ?? this.bottomGap,
      radius: radius ?? this.radius,
      horizontalMargin: horizontalMargin ?? this.horizontalMargin,
      trailingGap: trailingGap ?? this.trailingGap,
      topAccessoryHeight: topAccessoryHeight ?? this.topAccessoryHeight,
      topAccessoryGap: topAccessoryGap ?? this.topAccessoryGap,
      collapsedInset: collapsedInset ?? this.collapsedInset,
      iconSize: iconSize ?? this.iconSize,
      labelFontSize: labelFontSize ?? this.labelFontSize,
      labelHeight: labelHeight ?? this.labelHeight,
      minTouchTarget: minTouchTarget ?? this.minTouchTarget,
      maxTouchTarget: maxTouchTarget ?? this.maxTouchTarget,
      blurSigma: blurSigma ?? this.blurSigma,
      trailingBlurSigma: trailingBlurSigma ?? this.trailingBlurSigma,
      topAccessoryBlurSigma:
          topAccessoryBlurSigma ?? this.topAccessoryBlurSigma,
      minimizeDuration: minimizeDuration ?? this.minimizeDuration,
      indicatorDuration: indicatorDuration ?? this.indicatorDuration,
      opaque: opaque ?? this.opaque,
    );
  }
}
