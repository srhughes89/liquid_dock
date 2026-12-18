import 'package:flutter/widgets.dart';

import 'accessory_glyphs.dart';
import 'liquid_accessory_pill.dart';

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
    this.artworkExtent = 36,
    this.artworkRadius = 8,
    this.style,
    this.playLabel = 'Play',
    this.pauseLabel = 'Pause',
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

  @override
  Widget build(BuildContext context) {
    final color =
        style?.titleColor ??
        DefaultTextStyle.of(context).style.color ??
        const Color(0xFFFFFFFF);
    final mark = artwork == null
        ? null
        : ClipRRect(
            borderRadius: BorderRadius.circular(artworkRadius),
            child: SizedBox.square(dimension: artworkExtent, child: artwork),
          );
    return LiquidAccessoryPill(
      artwork: mark,
      title: title,
      subtitle: subtitle,
      onPressed: onPressed,
      style: style,
      semanticLabel: subtitle == null ? title : '$title, $subtitle',
      actions:
          controls ??
          <Widget>[
            Semantics(
              button: true,
              label: playing ? pauseLabel : playLabel,
              selected: playing,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onPlayPause,
                child: SizedBox(
                  width: 36,
                  height: 36,
                  child: Center(
                    child: playing
                        ? AccessoryGlyph.pause(color: color)
                        : AccessoryGlyph.play(color: color),
                  ),
                ),
              ),
            ),
          ],
    );
  }
}
