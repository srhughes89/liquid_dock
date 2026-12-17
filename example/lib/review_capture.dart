import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:liquid_dock/liquid_dock.dart';

import 'frame_sink_stub.dart' if (dart.library.io) 'frame_sink_io.dart';

/// True only for the visual-review build (`--dart-define=LD_CAPTURE=true`).
const reviewCaptureEnabled = bool.fromEnvironment('LD_CAPTURE');

/// Directory that receives review stills. Empty unless capture is requested.
const evidenceDirectory = String.fromEnvironment('LD_EVIDENCE');

/// One labeled configuration captured from the running example.
class ReviewScene {
  /// Creates a still scene.
  const ReviewScene({
    required this.fileName,
    required this.title,
    required this.detail,
    required this.size,
    this.style = LiquidDockStyle.glass,
    this.dark = true,
    this.opaque = false,
    this.top = false,
    this.trailing = false,
    this.collapsed = false,
    this.trailingExpanded = false,
    this.count = 3,
    this.showControls = false,
    this.minimize = LiquidDockMinimize.onScrollDown,
    this.reference = false,
    this.libraryContent = false,
    this.maxWidth = 0,
  });

  /// PNG file name inside the evidence directory.
  final String fileName;

  /// Short gallery heading.
  final String title;

  /// Configuration shown under the screenshot.
  final String detail;

  /// Logical viewport for this screenshot.
  final Size size;

  /// Renderer used for the scene.
  final LiquidDockStyle style;

  /// Whether the example uses its dark palette.
  final bool dark;

  /// Whether the opaque fallback is on.
  final bool opaque;

  /// Whether the top slot is filled.
  final bool top;

  /// Whether the trailing slot is filled.
  final bool trailing;

  /// Whether the dock starts collapsed.
  final bool collapsed;

  /// Whether the trailing slot shows its expanded content.
  final bool trailingExpanded;

  /// Destination count, from 2 to 5.
  final int count;

  /// Whether the example control column is visible.
  final bool showControls;

  /// Scroll-minimization mode.
  final LiquidDockMinimize minimize;

  /// Whether the scene uses the reference-matching dark theme.
  final bool reference;

  /// Whether the scene shows placeholder library cards.
  final bool libraryContent;

  /// Maximum dock width. Zero means the dock uses the full slot.
  final double maxWidth;
}

/// Stills for the LD-003 visual review. These are example configurations,
/// not package defaults. The example uses radius 28 and blur 28.
const reviewScenes = <ReviewScene>[
  ReviewScene(
    fileName: '01-expanded-glass-light.png',
    title: 'Expanded glass dock — light',
    detail: '1280×800. Glass, light theme, three destinations, no accessories, controls hidden. Example blur 28, radius 28.',
    size: Size(1280, 800),
    dark: false,
  ),
  ReviewScene(
    fileName: '02-expanded-glass-dark.png',
    title: 'Expanded glass dock — dark',
    detail: '1280×800. Glass, dark theme, three destinations, no accessories, controls hidden.',
    size: Size(1280, 800),
  ),
  ReviewScene(
    fileName: '03-collapsed-glass.png',
    title: 'Collapsed glass dock',
    detail: '1280×800. Glass, dark theme, collapsed cluster, three destinations, no accessories.',
    size: Size(1280, 800),
    collapsed: true,
  ),
  ReviewScene(
    fileName: '04-plain-light.png',
    title: 'Plain navigation — light',
    detail: '1280×800. Plain renderer, light theme, three destinations, no accessories.',
    size: Size(1280, 800),
    style: LiquidDockStyle.plain,
    dark: false,
  ),
  ReviewScene(
    fileName: '05-plain-dark.png',
    title: 'Plain navigation — dark',
    detail: '1280×800. Plain renderer, dark theme, three destinations, no accessories.',
    size: Size(1280, 800),
    style: LiquidDockStyle.plain,
  ),
  ReviewScene(
    fileName: '06-trailing-only.png',
    title: 'Trailing accessory only',
    detail: '1280×800. Glass, dark theme, compact trailing Action slot, no top accessory.',
    size: Size(1280, 800),
    trailing: true,
  ),
  ReviewScene(
    fileName: '07-top-only.png',
    title: 'Top accessory only',
    detail: '1280×800. Glass, dark theme, top accessory, no trailing slot.',
    size: Size(1280, 800),
    top: true,
  ),
  ReviewScene(
    fileName: '08-both-accessories.png',
    title: 'Both accessories',
    detail: '1280×800. Glass, dark theme, top accessory and compact trailing slot together.',
    size: Size(1280, 800),
    top: true,
    trailing: true,
  ),
  ReviewScene(
    fileName: '09-expanded-trailing.png',
    title: 'Expanded trailing accessory',
    detail: '1280×800. Glass, dark theme. Expanded trailing content keeps the previous destination as a compact circle.',
    size: Size(1280, 800),
    trailing: true,
    trailingExpanded: true,
  ),
  ReviewScene(
    fileName: '10-opaque-fallback.png',
    title: 'Opaque fallback',
    detail: '1280×800. Dark opaque fallback, blur forced to 0, top and trailing slots visible. No backdrop filter.',
    size: Size(1280, 800),
    opaque: true,
    top: true,
    trailing: true,
  ),
  ReviewScene(
    fileName: '11-two-destinations.png',
    title: 'Two destinations',
    detail: '1280×800. Glass, dark theme, Home and Library only.',
    size: Size(1280, 800),
    count: 2,
  ),
  ReviewScene(
    fileName: '12-five-destinations.png',
    title: 'Five destinations',
    detail: '1280×800. Glass, dark theme. Search is an ordinary destination, not a separate mode.',
    size: Size(1280, 800),
    count: 5,
  ),
  ReviewScene(
    fileName: '13-narrow-phone.png',
    title: 'Narrow phone layout',
    detail: '390×844. Glass, dark theme, both accessories, control header above the scrolling stage. Same layout the phone example uses.',
    size: Size(390, 844),
    top: true,
    trailing: true,
    showControls: true,
  ),
  ReviewScene(
    fileName: '14-tablet.png',
    title: 'Tablet layout',
    detail: '1024×768. Glass, dark theme, both accessories. Width is above the 840 breakpoint, so controls sit in a side column.',
    size: Size(1024, 768),
    top: true,
    trailing: true,
    showControls: true,
  ),
  ReviewScene(
    fileName: '15-wide-desktop.png',
    title: 'Wide desktop layout',
    detail: '1280×800. Glass, dark theme, both accessories, controls in the side column.',
    size: Size(1280, 800),
    top: true,
    trailing: true,
    showControls: true,
  ),
  ReviewScene(
    fileName: '16-interactive-controls.png',
    title: 'Interactive example controls',
    detail: '1280×800. Light theme, plain renderer, five destinations, trailing slot. The side column exposes style, minimization, accessories, destination count, blur, radius, and animation timings. Clearance readout comes from onMetrics.',
    size: Size(1280, 800),
    style: LiquidDockStyle.plain,
    dark: false,
    count: 5,
    trailing: true,
    showControls: true,
  ),
  ReviewScene(
    fileName: '17-reference-home.png',
    title: 'Reference theme — Home selected',
    detail: 'Reference-matching dark theme, not the general-purpose default. Glass, trailing search icon, three destinations.',
    size: Size(390, 844),
    reference: true,
    trailing: true,
    libraryContent: true,
  ),
  ReviewScene(
    fileName: '18-reference-minimized.png',
    title: 'Reference theme — minimized',
    detail: 'Reference-matching theme. Scroll-collapsed destination circle and trailing circle on opposite sides.',
    size: Size(390, 844),
    reference: true,
    trailing: true,
    collapsed: true,
    libraryContent: true,
  ),
  ReviewScene(
    fileName: '19-reference-top.png',
    title: 'Reference theme — top accessory',
    detail: 'Reference-matching theme. Placeholder top accessory spans the dock above the navigation row.',
    size: Size(390, 844),
    reference: true,
    trailing: true,
    top: true,
    libraryContent: true,
  ),
  ReviewScene(
    fileName: '20-reference-top-minimized.png',
    title: 'Reference theme — minimized with top accessory',
    detail: 'Reference-matching theme. The top accessory sits between the destination circle and the trailing circle.',
    size: Size(390, 844),
    reference: true,
    trailing: true,
    top: true,
    collapsed: true,
    libraryContent: true,
  ),
  ReviewScene(
    fileName: '21-reference-search.png',
    title: 'Reference theme — expanded trailing',
    detail: 'Reference-matching theme. The previous destination stays as a circle beside the expanded trailing content.',
    size: Size(390, 844),
    reference: true,
    trailing: true,
    trailingExpanded: true,
    libraryContent: true,
  ),
  ReviewScene(
    fileName: '22-centered-desktop.png',
    title: 'Centered maximum width',
    detail: '1280×800. General-purpose dark theme with a 480 px maximum width, centered in the content slot.',
    size: Size(1280, 800),
    trailing: true,
    top: true,
    maxWidth: 480,
  ),
];

/// Resolves a directory the running example is allowed to write.
String reviewOutputDirectory(String requested) =>
    captureOutputDirectory(requested);

/// Writes a PNG captured from the example's render boundary.
Future<void> saveReviewPng(ui.Image image, String path) {
  return writePng(image, path);
}

/// Stops the capture process.
Future<void> endReviewCapture(int code) {
  return finishCapture(code);
}
