import 'package:flutter/widgets.dart';

import '../liquid_dock_chrome.dart';
import '../liquid_dock_configuration.dart';
import 'accessory_glyphs.dart';
import 'liquid_accessory_action.dart';
import 'liquid_accessory_pill.dart';
import 'liquid_accessory_text_scroll.dart';
import 'liquid_artwork_style.dart';

/// Media convenience built on [LiquidAccessoryPill].
///
/// The pill does not talk to a player. The application owns playback and
/// passes [playing] plus [onPlayPause]. Artwork, title, and subtitle are
/// display data.
///
/// The subtitle stays visible while the dock is minimized when the slot is
/// tall and wide enough for both lines. A narrow slot drops the subtitle
/// instead of overflowing.
class LiquidMediaPill extends StatelessWidget {
  /// Creates a media pill.
  const LiquidMediaPill({
    super.key,
    this.artwork,
    required this.title,
    this.subtitle,
    this.playing = false,
    this.onPlayPause,
    this.onPressed,
    this.controls,
    this.accessoryActions = const <LiquidAccessoryAction>[],
    this.playIconSize = 34,
    this.placePrimaryLast = false,
    this.artworkStyle,
    this.artworkExtent = 36,
    this.artworkRadius = 8,
    this.style,
    this.playLabel = 'Play',
    this.pauseLabel = 'Pause',
    this.textScroll = const LiquidAccessoryTextScroll(),
  });

  /// Artwork widget. Null leaves the leading slot empty.
  final Widget? artwork;

  /// Primary line.
  final String title;

  /// Secondary line.
  final String? subtitle;

  /// Whether the play control shows pause.
  final bool playing;

  /// Called when the play control is activated.
  final VoidCallback? onPlayPause;

  /// Called when the pill body is tapped.
  final VoidCallback? onPressed;

  /// Replaces the play control when the application draws its own controls.
  final List<Widget>? controls;

  /// Extra actions after play and pause. The package does not name them.
  final List<LiquidAccessoryAction> accessoryActions;

  /// Painted size of the play and pause glyph.
  final double playIconSize;

  /// Places play and pause after [accessoryActions].
  ///
  /// False keeps play first, which is the historical order. True lets the
  /// caller put rewind or add on the leading side of the primary control.
  final bool placePrimaryLast;

  /// Artwork colors. Plain mode uses them. Liquid mode ignores them.
  final LiquidArtworkStyle? artworkStyle;

  /// Artwork square before it is clipped.
  final double artworkExtent;

  /// Artwork corner radius.
  final double artworkRadius;

  /// Surface tokens forwarded to [LiquidAccessoryPill].
  final LiquidAccessoryStyle? style;

  /// Spoken label while paused.
  final String playLabel;

  /// Spoken label while playing.
  final String pauseLabel;

  /// Title and subtitle scrolling. The default keeps the current ellipsis.
  ///
  /// [LiquidAccessoryTextScrollPolicy.whenActive] follows [playing].
  final LiquidAccessoryTextScroll textScroll;

  @override
  Widget build(BuildContext context) {
    final plain = LiquidDockChrome.styleOf(context) == LiquidDockStyle.plain;
    final color = plain
        ? (artworkStyle?.foreground ??
              style?.titleColor ??
              DefaultTextStyle.of(context).style.color ??
              const Color(0xFFFFFFFF))
        : (style?.titleColor ??
              DefaultTextStyle.of(context).style.color ??
              const Color(0xFFFFFFFF));
    final mark = artwork == null
        ? null
        : ClipRRect(
            borderRadius: BorderRadius.circular(artworkRadius),
            child: SizedBox.square(dimension: artworkExtent, child: artwork),
          );
    final play = LiquidAccessoryAction.primary(
      icon: playing
          ? AccessoryGlyph.pause(color: color, size: playIconSize)
          : AccessoryGlyph.play(color: color, size: playIconSize),
      label: playing ? pauseLabel : playLabel,
      onPressed: onPlayPause,
      iconSize: playIconSize,
      color: color,
    );
    return LiquidAccessoryPill(
      artwork: mark,
      title: title,
      subtitle: subtitle,
      onPressed: onPressed,
      style: style,
      artworkStyle: artworkStyle,
      semanticLabel: subtitle == null ? title : '$title, $subtitle',
      textScroll: textScroll,
      textScrollActive: playing,
      accessoryActions: controls == null
          ? (placePrimaryLast
                ? <LiquidAccessoryAction>[...accessoryActions, play]
                : <LiquidAccessoryAction>[play, ...accessoryActions])
          : const <LiquidAccessoryAction>[],
      actions: controls ?? const <Widget>[],
    );
  }
}
