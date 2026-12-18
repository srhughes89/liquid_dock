// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

/// Which demonstration the example is showing.
enum DockExperience { lab, media, game, mission }

/// Which top accessory the example builds.
enum AccessoryKind { media, game, mission, custom, bare }

/// Fictional media, game, and mission pages for the example.
///
/// These widgets live in the example. The package does not know about
/// tracks, games, or missions.
class ExperiencePage extends StatelessWidget {
  /// Creates a scrolling demonstration.
  const ExperiencePage({
    super.key,
    required this.experience,
    required this.query,
    required this.scroll,
    required this.clearance,
    required this.onScroll,
    required this.ink,
  });

  /// Which catalog to show.
  final DockExperience experience;

  /// Application-owned filter. The dock does not search.
  final String query;

  /// Scroll controller shared with the dock's minimization.
  final ScrollController scroll;

  /// Bottom inset reported by [LiquidDock.onMetrics].
  final double clearance;

  /// Forwards scroll offset and delta to the dock controller.
  final void Function(double offset, double delta) onScroll;

  /// Foreground color.
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final cards = _cards.where((card) {
      final needle = query.trim().toLowerCase();
      if (needle.isEmpty) {
        return true;
      }
      return card.title.toLowerCase().contains(needle) ||
          card.detail.toLowerCase().contains(needle);
    }).toList();
    return DecoratedBox(
      decoration: BoxDecoration(color: _ground),
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          if (notification is ScrollUpdateNotification &&
              notification.metrics.axis == Axis.vertical) {
            onScroll(
              notification.metrics.pixels,
              notification.scrollDelta ?? 0,
            );
          }
          return false;
        },
        child: ListView.separated(
          controller: scroll,
          padding: EdgeInsets.fromLTRB(16, 20, 16, clearance),
          itemCount: cards.length + 1,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  _heading,
                  style: TextStyle(
                    color: ink,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              );
            }
            final card = cards[index - 1];
            return _CardTile(card: card, ink: ink);
          },
        ),
      ),
    );
  }

  String get _heading {
    return switch (experience) {
      DockExperience.media => 'Listening room',
      DockExperience.game => 'Game shelf',
      DockExperience.mission => 'Field desk',
      DockExperience.lab => 'Lab',
    };
  }

  Color get _ground {
    return switch (experience) {
      DockExperience.media => const Color(0xFF1A1412),
      DockExperience.game => const Color(0xFF14181C),
      DockExperience.mission => const Color(0xFF161614),
      DockExperience.lab => const Color(0xFF121418),
    };
  }

  List<_Card> get _cards {
    return switch (experience) {
      DockExperience.media => _tracks,
      DockExperience.game => _games,
      DockExperience.mission => _missions,
      DockExperience.lab => const [],
    };
  }
}

/// Now Playing built with [LiquidMediaPill].
class MediaAccessory extends StatelessWidget {
  /// Creates the media demonstration accessory.
  const MediaAccessory({
    super.key,
    required this.playing,
    required this.onPlayPause,
    required this.ink,
  });

  /// Whether the control shows pause.
  final bool playing;

  /// Application playback toggle. There is no player.
  final VoidCallback onPlayPause;

  /// Foreground color.
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return LiquidMediaPill(
      title: 'Evening session',
      subtitle: 'North hall · live',
      playing: playing,
      onPlayPause: onPlayPause,
      artwork: const _Swatch(colors: [Color(0xFF3D6D8C), Color(0xFFC45C26)]),
      style: LiquidAccessoryStyle(titleColor: ink),
    );
  }
}

/// Active game built with [LiquidAccessoryPill].
class GameAccessory extends StatelessWidget {
  /// Creates the game demonstration accessory.
  const GameAccessory({super.key, required this.onResume, required this.ink});

  /// Application resume action.
  final VoidCallback onResume;

  /// Foreground color.
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return LiquidAccessoryPill(
      title: 'Harbor Raid',
      subtitle: '4 players · Round 3',
      onPressed: onResume,
      style: LiquidAccessoryStyle(titleColor: ink),
      artwork: const _Swatch(colors: [Color(0xFF1B3A4B), Color(0xFFD8C3A5)]),
      actions: [_TextAction(label: 'Resume', color: ink, onPressed: onResume)],
    );
  }
}

/// Active mission built with [LiquidAccessoryPill].
class MissionAccessory extends StatelessWidget {
  /// Creates the mission demonstration accessory.
  const MissionAccessory({
    super.key,
    required this.progress,
    required this.paused,
    required this.onOpen,
    required this.onPause,
    required this.ink,
  });

  /// 0–1 progress owned by the example.
  final double progress;

  /// Whether the pause control currently reads Resume.
  final bool paused;

  /// Application open action.
  final VoidCallback onOpen;

  /// Application pause or resume action.
  final VoidCallback onPause;

  /// Foreground color.
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return LiquidAccessoryPill(
      title: 'North pier survey',
      subtitle: paused ? 'Paused' : 'In progress',
      progress: progress,
      onPressed: onOpen,
      style: LiquidAccessoryStyle(titleColor: ink, progressColor: ink),
      actions: [
        _TextAction(
          label: paused ? 'Resume' : 'Pause',
          color: ink,
          onPressed: onPause,
        ),
        _TextAction(label: 'Open', color: ink, onPressed: onOpen),
      ],
    );
  }
}

/// Custom content that reads the presentation instead of using title slots.
class CustomPillAccessory extends StatelessWidget {
  /// Creates the custom pill demonstration.
  const CustomPillAccessory({super.key, required this.ink});

  /// Foreground color.
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return LiquidAccessoryPill(
      style: LiquidAccessoryStyle(titleColor: ink),
      builder: (context, presentation) {
        final wide = presentation.maxWidth >= 160;
        return Text(
          wide ? 'Timer · 12 minutes left' : '12 min',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(color: ink, fontWeight: FontWeight.w600),
        );
      },
    );
  }
}

class _TextAction extends StatelessWidget {
  const _TextAction({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: SizedBox(
          height: 36,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                label,
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.colors});

  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
      ),
    );
  }
}

class _Card {
  const _Card(this.title, this.detail, this.colors);

  final String title;
  final String detail;
  final List<Color> colors;
}

class _CardTile extends StatelessWidget {
  const _CardTile({required this.card, required this.ink});

  final _Card card;
  final Color ink;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(colors: card.colors),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              card.title,
              style: const TextStyle(
                color: Color(0xFFF7F4EF),
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              card.detail,
              style: const TextStyle(color: Color(0xE6F7F4EF), fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}

const _tracks = <_Card>[
  _Card('Evening session', 'North hall · live · 42 minutes', [
    Color(0xFF1B3A4B),
    Color(0xFF3D6D8C),
  ]),
  _Card('Field notes', 'West corridor interview', [
    Color(0xFFC45C26),
    Color(0xFF6B3FA0),
  ]),
  _Card('Morning reading', 'Spoken word · 18 minutes', [
    Color(0xFF2F6B4F),
    Color(0xFF1B3A4B),
  ]),
  _Card('Workshop', 'Ensemble practice · Room 3', [
    Color(0xFF6B3FA0),
    Color(0xFF123C69),
  ]),
  _Card('Archive reel', 'Transferred tape · 1964', [
    Color(0xFF123C69),
    Color(0xFFD8C3A5),
  ]),
  _Card('Lantern hour', 'Quiet set · closing', [
    Color(0xFF3D2B1F),
    Color(0xFFC45C26),
  ]),
];

const _games = <_Card>[
  _Card('Harbor Raid', '4 players · cooperative · round 3', [
    Color(0xFF1B3A4B),
    Color(0xFFD8C3A5),
  ]),
  _Card('Paper Kingdom', '2–5 players · map game', [
    Color(0xFF6B3FA0),
    Color(0xFFC45C26),
  ]),
  _Card('Lantern Route', 'Solo · route building', [
    Color(0xFF2F6B4F),
    Color(0xFF123C69),
  ]),
  _Card('Glass Orchard', '3 players · drafting', [
    Color(0xFF3D6D8C),
    Color(0xFF1B3A4B),
  ]),
  _Card('Night Market', 'Party · 6 players', [
    Color(0xFFC45C26),
    Color(0xFF3D2B1F),
  ]),
];

const _missions = <_Card>[
  _Card('North pier survey', 'In progress · 62 percent', [
    Color(0xFF1B3A4B),
    Color(0xFF2F6B4F),
  ]),
  _Card('Archive the west wing', 'Waiting on photos', [
    Color(0xFF6B3FA0),
    Color(0xFF123C69),
  ]),
  _Card('Replace the stair lights', 'Scheduled Thursday', [
    Color(0xFFC45C26),
    Color(0xFFD8C3A5),
  ]),
  _Card('Count the lantern stock', 'Not started', [
    Color(0xFF2F6B4F),
    Color(0xFF1B3A4B),
  ]),
  _Card('Write the closing note', 'Draft', [
    Color(0xFF3D2B1F),
    Color(0xFF6B3FA0),
  ]),
];
