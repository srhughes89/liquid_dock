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
/// tracks, games, or missions. Artwork is drawn in the example.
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
    this.notice,
    this.actions = const [],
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

  /// Application notice, such as a mission the pill opened.
  final String? notice;

  /// Simulation controls owned by this demonstration.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _ground,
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
        child: ListView(
          controller: scroll,
          padding: EdgeInsets.fromLTRB(16, 20, 16, clearance),
          children: [
            Text(
              _heading,
              style: TextStyle(
                color: ink,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _lede,
              style: TextStyle(
                color: ink.withValues(alpha: 0.72),
                fontSize: 14,
              ),
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: actions),
            ],
            if (notice != null) ...[
              const SizedBox(height: 12),
              Text(
                notice!,
                style: const TextStyle(
                  color: Color(0xFFD8C3A5),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 18),
            ..._sections(),
          ],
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

  String get _lede {
    return switch (experience) {
      DockExperience.media => 'A quiet shelf of fictional sessions.',
      DockExperience.game => 'Covers and the one game still on the table.',
      DockExperience.mission =>
        'Projects in motion. Nothing here is a real job.',
      DockExperience.lab => '',
    };
  }

  Color get _ground {
    return switch (experience) {
      DockExperience.media => const Color(0xFF161311),
      DockExperience.game => const Color(0xFF12161B),
      DockExperience.mission => const Color(0xFF141614),
      DockExperience.lab => const Color(0xFF121418),
    };
  }

  List<Widget> _sections() {
    final needle = query.trim().toLowerCase();
    bool matches(_Entry entry) {
      if (needle.isEmpty) {
        return true;
      }
      return entry.title.toLowerCase().contains(needle) ||
          entry.detail.toLowerCase().contains(needle);
    }

    return switch (experience) {
      DockExperience.media => _media(matches),
      DockExperience.game => _games(matches),
      DockExperience.mission => _missions(matches),
      DockExperience.lab => const <Widget>[],
    };
  }

  List<Widget> _media(bool Function(_Entry) matches) {
    final tracks = _tracks.where(matches).toList();
    return [
      if (tracks.isNotEmpty) _FeaturedAlbum(entry: tracks.first),
      const SizedBox(height: 22),
      const _SectionLabel('Recently played'),
      for (final entry in tracks) _MediaRow(entry: entry),
      if (tracks.isEmpty) const _EmptyFilter(label: 'No recordings match.'),
    ];
  }

  List<Widget> _games(bool Function(_Entry) matches) {
    final games = _gameEntries.where(matches).toList();
    return [
      const _SectionLabel('On the table'),
      if (games.isNotEmpty) _GameCard(entry: games.first, featured: true),
      const SizedBox(height: 18),
      const _SectionLabel('Catalog'),
      for (final entry in games.skip(games.isEmpty ? 0 : 1))
        _GameCard(entry: entry),
      if (games.isEmpty) const _EmptyFilter(label: 'No games match.'),
    ];
  }

  List<Widget> _missions(bool Function(_Entry) matches) {
    final tasks = _taskEntries.where(matches).toList();
    return [
      const _SectionLabel('North pier'),
      for (final entry in tasks.where((entry) => entry.group == 'pier'))
        _TaskRow(entry: entry),
      const SizedBox(height: 18),
      const _SectionLabel('West wing'),
      for (final entry in tasks.where((entry) => entry.group == 'wing'))
        _TaskRow(entry: entry),
      const SizedBox(height: 18),
      const _SectionLabel('Closing the season'),
      for (final entry in tasks.where((entry) => entry.group == 'close'))
        _TaskRow(entry: entry),
      if (tasks.isEmpty) const _EmptyFilter(label: 'No missions match.'),
    ];
  }
}

/// One fictional recording and the palette the application supplies.
class DemoTrack {
  /// Creates a recording.
  const DemoTrack({
    required this.title,
    required this.subtitle,
    required this.seed,
    required this.artwork,
  });

  /// Title shown on the accessory.
  final String title;

  /// Subtitle shown on the accessory.
  final String subtitle;

  /// Seed for the drawn cover.
  final int seed;

  /// Colors the application would receive from its content service.
  final LiquidArtworkStyle artwork;
}

/// Three fictional palettes. None of these is copied from a product screenshot.
const demoTracks = <DemoTrack>[
  DemoTrack(
    title: 'Evening session',
    subtitle: 'North hall · live',
    seed: 1,
    artwork: LiquidArtworkStyle(
      background: Color(0xFF8C4A2F),
      foreground: Color(0xFFFFF8F2),
      subtitle: Color(0xE6FFF8F2),
      accent: Color(0xFFFFD7A8),
    ),
  ),
  DemoTrack(
    title: 'Lantern hour',
    subtitle: 'East stair · tape',
    seed: 4,
    artwork: LiquidArtworkStyle(
      background: Color(0xFF1F6F78),
      foreground: Color(0xFFF3FFFE),
      subtitle: Color(0xD9F3FFFE),
      accent: Color(0xFFB7F3EC),
    ),
  ),
  DemoTrack(
    title: 'Field notes',
    subtitle: 'West corridor interview',
    seed: 7,
    artwork: LiquidArtworkStyle(
      background: Color(0xFF5C3D73),
      foreground: Color(0xFFF8F3FF),
      subtitle: Color(0xD9F8F3FF),
      accent: Color(0xFFE4C8FF),
    ),
  ),
];

/// Now Playing built with [LiquidMediaPill].
class MediaAccessory extends StatelessWidget {
  /// Creates the media demonstration accessory.
  const MediaAccessory({
    super.key,
    required this.playing,
    required this.onPlayPause,
    required this.ink,
    required this.track,
    this.artworkAdaptive = false,
    this.showAdd = true,
    this.showRewind = false,
    this.tightCorners = false,
    this.largeActions = false,
  });

  /// Whether the control shows pause.
  final bool playing;

  /// Application playback toggle. There is no player.
  final VoidCallback onPlayPause;

  /// Foreground color used when artwork colors are off.
  final Color ink;

  /// Active recording.
  final DemoTrack track;

  /// Whether Plain mode should use [DemoTrack.artwork].
  final bool artworkAdaptive;

  /// Whether the add action is configured.
  final bool showAdd;

  /// Whether the rewind action is configured.
  final bool showRewind;

  /// Uses a 6-pixel top radius instead of the library default.
  final bool tightCorners;

  /// Uses the larger end of the action-size range.
  final bool largeActions;

  @override
  Widget build(BuildContext context) {
    final actionColor = artworkAdaptive
        ? (track.artwork.foreground ?? ink)
        : ink;
    return LiquidMediaPill(
      title: track.title,
      subtitle: track.subtitle,
      playing: playing,
      onPlayPause: onPlayPause,
      playIconSize: largeActions ? 36 : 34,
      artwork: CoverArt(seed: track.seed, kind: CoverKind.album),
      artworkStyle: artworkAdaptive ? track.artwork : null,
      style: LiquidAccessoryStyle(
        titleColor: ink,
        borderRadius: tightCorners
            ? const BorderRadius.vertical(top: Radius.circular(6))
            : null,
      ),
      accessoryActions: [
        if (showRewind)
          LiquidAccessoryAction(
            icon: Icon(Icons.replay, color: actionColor),
            label: 'Rewind',
            iconSize: largeActions ? 32 : 28,
            color: actionColor,
            onPressed: () {},
          ),
        if (showAdd)
          LiquidAccessoryAction(
            icon: Icon(Icons.add, color: actionColor),
            label: 'Add',
            iconSize: largeActions ? 28 : 26,
            color: actionColor,
            showWhenMinimized: false,
            onPressed: () {},
          ),
      ],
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
      semanticLabel: 'Harbor Raid, 4 players, round 3. Resume game.',
      style: LiquidAccessoryStyle(titleColor: ink),
      artwork: const SizedBox(
        width: 36,
        height: 36,
        child: CoverArt(seed: 11, kind: CoverKind.board),
      ),
      accessoryActions: [
        LiquidAccessoryAction.primary(
          icon: Icon(Icons.play_arrow, color: ink, size: 32),
          label: 'Resume game',
          iconSize: 32,
          color: ink,
          onPressed: onResume,
        ),
      ],
    );
  }
}

/// Active mission built with [LiquidAccessoryPill].
///
/// The example chooses the compact layout. The package still accepts any
/// number of trailing actions.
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
    final percent = (progress * 100).round();
    final status = paused ? 'Paused' : 'In progress';
    return LiquidAccessoryPill(
      semanticLabel:
          'North pier survey. $status. $percent percent. Open mission.',
      progress: progress,
      onPressed: onOpen,
      style: LiquidAccessoryStyle(titleColor: ink, progressColor: ink),
      accessoryActions: [
        LiquidAccessoryAction(
          icon: Icon(Icons.open_in_new, color: ink, size: 24),
          label: 'Open mission',
          iconSize: 24,
          color: ink,
          showWhenMinimized: false,
          onPressed: onOpen,
        ),
        LiquidAccessoryAction.primary(
          icon: Icon(
            paused ? Icons.play_arrow : Icons.pause,
            color: ink,
            size: 32,
          ),
          label: paused ? 'Resume mission' : 'Pause mission',
          iconSize: 32,
          color: ink,
          onPressed: onPause,
        ),
      ],
      builder: (context, presentation) {
        final showStatus = presentation.maxWidth >= 128;
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'North pier survey',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: ink,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 1.1,
              ),
            ),
            if (showStatus) ...[
              const SizedBox(height: 2),
              Text(
                status,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: ink.withValues(alpha: 0.72),
                  fontSize: 12,
                  height: 1.1,
                ),
              ),
            ],
          ],
        );
      },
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

/// Original cover mark. The seed only changes the composition.
class CoverArt extends StatelessWidget {
  /// Creates a cover.
  const CoverArt({super.key, required this.seed, required this.kind});

  /// Stable mix for this cover.
  final int seed;

  /// Which family of shapes to draw.
  final CoverKind kind;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _CoverPainter(seed: seed, kind: kind),
    );
  }
}

/// Cover families drawn by [CoverArt].
enum CoverKind { album, board, project }

class _CoverPainter extends CustomPainter {
  _CoverPainter({required this.seed, required this.kind});

  final int seed;
  final CoverKind kind;

  static const _palette = <Color>[
    Color(0xFF1B3A4B),
    Color(0xFFC45C26),
    Color(0xFF2F6B4F),
    Color(0xFF6B3FA0),
    Color(0xFFD8C3A5),
    Color(0xFF123C69),
    Color(0xFF3D2B1F),
    Color(0xFF8C3D4A),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final base = _palette[seed % _palette.length];
    final accent = _palette[(seed + 3) % _palette.length];
    canvas.drawRect(Offset.zero & size, Paint()..color = base);
    final band = Paint()..color = accent.withValues(alpha: 0.9);
    switch (kind) {
      case CoverKind.album:
        canvas.drawCircle(
          Offset(size.width * 0.72, size.height * 0.28),
          size.shortestSide * 0.28,
          band,
        );
        canvas.drawCircle(
          Offset(size.width * 0.3, size.height * 0.7),
          size.shortestSide * 0.18,
          Paint()..color = const Color(0xFFF7F4EF).withValues(alpha: 0.85),
        );
      case CoverKind.board:
        final path = Path()
          ..moveTo(size.width * 0.15, size.height * 0.75)
          ..lineTo(size.width * 0.5, size.height * 0.18)
          ..lineTo(size.width * 0.85, size.height * 0.75)
          ..close();
        canvas.drawPath(path, band);
        canvas.drawCircle(
          Offset(size.width * 0.5, size.height * 0.62),
          size.shortestSide * 0.08,
          Paint()..color = const Color(0xFFF7F4EF),
        );
      case CoverKind.project:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              size.width * 0.14,
              size.height * 0.22,
              size.width * 0.72,
              size.height * 0.16,
            ),
            const Radius.circular(4),
          ),
          band,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              size.width * 0.14,
              size.height * 0.48,
              size.width * (0.28 + (seed % 4) * 0.1),
              size.height * 0.16,
            ),
            const Radius.circular(4),
          ),
          Paint()..color = const Color(0xFFF7F4EF).withValues(alpha: 0.9),
        );
    }
  }

  @override
  bool shouldRepaint(_CoverPainter oldDelegate) {
    return oldDelegate.seed != seed || oldDelegate.kind != kind;
  }
}

class _FeaturedAlbum extends StatelessWidget {
  const _FeaturedAlbum({required this.entry});

  final _Entry entry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _SectionLabel('Now on the table'),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: AspectRatio(
            aspectRatio: 1.6,
            child: CoverArt(seed: entry.seed, kind: CoverKind.album),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          entry.title,
          style: const TextStyle(
            color: Color(0xFFF7F4EF),
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          entry.detail,
          style: const TextStyle(color: Color(0xD9F7F4EF), fontSize: 14),
        ),
      ],
    );
  }
}

class _MediaRow extends StatelessWidget {
  const _MediaRow({required this.entry});

  final _Entry entry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 64,
              height: 64,
              child: CoverArt(seed: entry.seed, kind: CoverKind.album),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFF7F4EF),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  entry.detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xC7F7F4EF),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GameCard extends StatelessWidget {
  const _GameCard({required this.entry, this.featured = false});

  final _Entry entry;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF1C242C),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: featured ? 96 : 72,
                  height: featured ? 96 : 72,
                  child: CoverArt(seed: entry.seed, kind: CoverKind.board),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      style: const TextStyle(
                        color: Color(0xFFF7F4EF),
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entry.detail,
                      style: const TextStyle(
                        color: Color(0xC7F7F4EF),
                        fontSize: 13,
                      ),
                    ),
                    if (featured) ...[
                      const SizedBox(height: 8),
                      const Text(
                        'Session open',
                        style: TextStyle(
                          color: Color(0xFFD8C3A5),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({required this.entry});

  final _Entry entry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xFF1C221C),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: CoverArt(
                        seed: entry.seed,
                        kind: CoverKind.project,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      entry.title,
                      style: const TextStyle(
                        color: Color(0xFFF7F4EF),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                entry.detail,
                style: const TextStyle(color: Color(0xC7F7F4EF), fontSize: 13),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: entry.progress,
                  minHeight: 4,
                  backgroundColor: const Color(0x33F7F4EF),
                  color: const Color(0xFFD8C3A5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xB3F7F4EF),
          fontSize: 13,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _EmptyFilter extends StatelessWidget {
  const _EmptyFilter({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Text(label, style: const TextStyle(color: Color(0xC7F7F4EF))),
    );
  }
}

class _Entry {
  const _Entry({
    required this.title,
    required this.detail,
    required this.seed,
    this.group = '',
    this.progress = 0,
  });

  final String title;
  final String detail;
  final int seed;
  final String group;
  final double progress;
}

const _tracks = <_Entry>[
  _Entry(
    title: 'Evening session',
    detail: 'North hall · live recording · 42 minutes',
    seed: 1,
  ),
  _Entry(
    title: 'Field notes',
    detail: 'West corridor interview · 26 minutes',
    seed: 2,
  ),
  _Entry(
    title: 'Morning reading',
    detail: 'Spoken word · room 2 · 18 minutes',
    seed: 3,
  ),
  _Entry(
    title: 'Workshop',
    detail: 'Ensemble practice · Thursday · 51 minutes',
    seed: 4,
  ),
  _Entry(
    title: 'Archive reel',
    detail: 'Transferred tape · 1964 · 33 minutes',
    seed: 5,
  ),
  _Entry(
    title: 'Lantern hour',
    detail: 'Quiet set · closing night · 24 minutes',
    seed: 6,
  ),
  _Entry(
    title: 'Pier recording',
    detail: 'Wind and footsteps · 12 minutes',
    seed: 7,
  ),
  _Entry(
    title: 'Paper choir',
    detail: 'Unreleased sketch · 9 minutes',
    seed: 8,
  ),
  _Entry(
    title: 'Glass hallway',
    detail: 'Late rehearsal · 37 minutes',
    seed: 9,
  ),
  _Entry(
    title: 'North window',
    detail: 'Solo piano · morning · 15 minutes',
    seed: 10,
  ),
];

const _gameEntries = <_Entry>[
  _Entry(
    title: 'Harbor Raid',
    detail: '4 players · cooperative · round 3 of 6',
    seed: 11,
  ),
  _Entry(
    title: 'Paper Kingdom',
    detail: '2–5 players · map game · boxed',
    seed: 12,
  ),
  _Entry(
    title: 'Lantern Route',
    detail: 'Solo · route building · half played',
    seed: 13,
  ),
  _Entry(
    title: 'Glass Orchard',
    detail: '3 players · drafting · unopened',
    seed: 14,
  ),
  _Entry(title: 'Night Market', detail: 'Party · up to 6 players', seed: 15),
  _Entry(
    title: 'Salt Road',
    detail: '2 players · race · on the shelf',
    seed: 16,
  ),
  _Entry(title: 'Orchard Duel', detail: '2 players · short game', seed: 17),
  _Entry(
    title: 'West Gate',
    detail: '1–4 players · campaign · chapter 2',
    seed: 18,
  ),
];

const _taskEntries = <_Entry>[
  _Entry(
    title: 'North pier survey',
    detail: 'In progress · 62 percent',
    seed: 21,
    group: 'pier',
    progress: 0.62,
  ),
  _Entry(
    title: 'Measure the tide marks',
    detail: 'Waiting on the afternoon reading',
    seed: 22,
    group: 'pier',
    progress: 0.4,
  ),
  _Entry(
    title: 'Photograph the pilings',
    detail: 'Not started',
    seed: 23,
    group: 'pier',
    progress: 0.05,
  ),
  _Entry(
    title: 'Archive the west wing',
    detail: 'Waiting on photos',
    seed: 24,
    group: 'wing',
    progress: 0.28,
  ),
  _Entry(
    title: 'Label the stair drawings',
    detail: 'In review',
    seed: 25,
    group: 'wing',
    progress: 0.7,
  ),
  _Entry(
    title: 'Replace the stair lights',
    detail: 'Scheduled Thursday',
    seed: 26,
    group: 'wing',
    progress: 0.15,
  ),
  _Entry(
    title: 'Count the lantern stock',
    detail: 'Not started',
    seed: 27,
    group: 'close',
    progress: 0,
  ),
  _Entry(
    title: 'Write the closing note',
    detail: 'Draft · two paragraphs left',
    seed: 28,
    group: 'close',
    progress: 0.55,
  ),
  _Entry(
    title: 'Return the borrowed maps',
    detail: 'Due Friday',
    seed: 29,
    group: 'close',
    progress: 0.1,
  ),
];
