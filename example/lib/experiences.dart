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
    this.destination = 'home',
    this.savedTitles = const {},
    this.showQueryField = false,
    this.queryController,
    this.queryFocus,
    this.notice,
    this.actions = const [],
  });

  /// Which catalog to show.
  final DockExperience experience;

  /// Destination id owned by the example. The dock does not name pages.
  final String destination;

  /// Recordings the example has marked saved.
  final Set<String> savedTitles;

  /// Whether this page draws its own query field.
  final bool showQueryField;

  /// Field used by the page when [showQueryField] is true.
  final TextEditingController? queryController;

  /// Focus node for the page query field.
  final FocusNode? queryFocus;

  /// Application-owned filter. The dock does not search.
  final String query;

  /// Scroll controller shared with the dock's minimization.
  final ScrollController scroll;

  /// Bottom inset reported by [LiquidDock.onMetrics].
  final double clearance;

  /// Forwards scroll offset and delta to the dock controller.
  final void Function(double offset, double delta) onScroll;

  /// Application notice, such as a mission the pill opened.
  final String? notice;

  /// Simulation controls owned by this demonstration.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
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
                color: scheme.onSurface,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _lede,
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 14),
            ),
            if (showQueryField && queryController != null) ...[
              const SizedBox(height: 12),
              TextField(
                controller: queryController,
                focusNode: queryFocus,
                style: TextStyle(color: scheme.onSurface),
                cursorColor: scheme.primary,
                decoration: InputDecoration(
                  hintStyle: TextStyle(color: scheme.onSurfaceVariant),
                  hintText: switch (experience) {
                    DockExperience.media => 'Find a recording',
                    DockExperience.game => 'Find a game',
                    DockExperience.mission => 'Find a mission',
                    DockExperience.lab => 'Search',
                  },
                ),
              ),
            ],
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: actions),
            ],
            if (notice != null) ...[
              const SizedBox(height: 12),
              Text(
                notice!,
                style: TextStyle(
                  color: scheme.tertiary,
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
      DockExperience.media => switch (destination) {
        'library' => 'Library',
        'radio' => 'Radio',
        'search' => 'Search recordings',
        _ => 'Listening room',
      },
      DockExperience.game => switch (destination) {
        'table' => 'Table',
        'friends' => 'Friends',
        'search' => 'Search games',
        _ => 'Game shelf',
      },
      DockExperience.mission => switch (destination) {
        'projects' => 'Projects',
        'archive' => 'Archive',
        'search' => 'Search missions',
        _ => 'Field desk',
      },
      DockExperience.lab => 'Lab',
    };
  }

  String get _lede {
    return switch (experience) {
      DockExperience.media => switch (destination) {
        'library' => 'Recordings saved on this device.',
        'radio' => 'Fictional stations. Nothing is broadcasting.',
        'search' => 'Filter the fictional catalog.',
        _ => 'A quiet shelf of fictional sessions.',
      },
      DockExperience.game => switch (destination) {
        'table' => 'The session on the table and the ones just finished.',
        'friends' => 'People who might sit down. None of them are real.',
        'search' => 'Filter the fictional shelf.',
        _ => 'Covers and the one game still on the table.',
      },
      DockExperience.mission => switch (destination) {
        'projects' => 'Work still open.',
        'archive' => 'Missions marked finished.',
        'search' => 'Filter the fictional desk.',
        _ => 'Projects in motion. Nothing here is a real job.',
      },
      DockExperience.lab => '',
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
    final tracks = switch (destination) {
      'library' => _tracks.where((entry) => savedTitles.contains(entry.title)),
      'radio' => _stations,
      _ => _tracks,
    }.where(matches).toList();
    if (destination == 'radio') {
      return [
        const _SectionLabel('Stations'),
        for (final entry in tracks) _MediaRow(entry: entry),
        if (tracks.isEmpty) const _EmptyFilter(label: 'No stations match.'),
      ];
    }
    if (destination == 'library') {
      return [
        const _SectionLabel('Saved'),
        for (final entry in tracks) _MediaRow(entry: entry),
        if (tracks.isEmpty)
          const _EmptyFilter(label: 'Nothing saved yet. Add a recording.'),
      ];
    }
    return [
      if (tracks.isNotEmpty) _FeaturedAlbum(entry: tracks.first),
      const SizedBox(height: 22),
      _SectionLabel(destination == 'search' ? 'Catalog' : 'Recently played'),
      for (final entry in tracks) _MediaRow(entry: entry),
      if (tracks.isEmpty) const _EmptyFilter(label: 'No recordings match.'),
    ];
  }

  List<Widget> _games(bool Function(_Entry) matches) {
    if (destination == 'friends') {
      final people = _friends.where(matches).toList();
      return [
        const _SectionLabel('Around the table'),
        for (final entry in people) _GameCard(entry: entry),
        if (people.isEmpty) const _EmptyFilter(label: 'No one matches.'),
      ];
    }
    if (destination == 'table') {
      final sessions = _gameEntries
          .where((entry) => entry.group == 'table')
          .where(matches)
          .toList();
      return [
        const _SectionLabel('Active'),
        for (final entry in sessions.where((entry) => entry.progress > 0))
          _GameCard(entry: entry, featured: true),
        const SizedBox(height: 18),
        const _SectionLabel('Recent'),
        for (final entry in sessions.where((entry) => entry.progress == 0))
          _GameCard(entry: entry),
        if (sessions.isEmpty) const _EmptyFilter(label: 'No sessions match.'),
      ];
    }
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
    final group = switch (destination) {
      'projects' => 'wing',
      'archive' => 'close',
      'search' => '',
      _ => 'pier',
    };
    final tasks = _taskEntries
        .where((entry) => group.isEmpty || entry.group == group)
        .where(matches)
        .toList();
    final label = switch (destination) {
      'projects' => 'West wing',
      'archive' => 'Finished',
      'search' => 'All missions',
      _ => 'North pier',
    };
    return [
      _SectionLabel(label),
      for (final entry in tasks) _TaskRow(entry: entry),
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

/// Long accessory titles used to demonstrate marquee scrolling.
const demoMediaAccessoryTitle = 'Evening session from the north hall archive';

/// Long game name used to demonstrate marquee scrolling.
const demoGameAccessoryTitle =
    'Harbor Raid across the western quay after nightfall';

/// Long mission title used to demonstrate marquee scrolling.
const demoMissionAccessoryTitle = 'North pier survey of the outer breakwater';

/// Playground demonstration default: overflowing titles scroll while paused or playing.
const demoAccessoryTextScroll = LiquidAccessoryTextScroll(
  title: LiquidAccessoryTextScrollPolicy.whenOverflowing,
);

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
    this.saved = false,
    this.placePrimaryLast = true,
    this.textScroll = demoAccessoryTextScroll,
    this.onAdd,
    this.onRewind,
    this.onOpen,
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

  /// Whether the current recording is in the saved set.
  final bool saved;

  /// Puts rewind and add before play.
  final bool placePrimaryLast;

  /// Toggles the saved mark.
  final VoidCallback? onAdd;

  /// Moves the simulated position backward.
  final VoidCallback? onRewind;

  /// Opens the player demonstration.
  final VoidCallback? onOpen;

  /// Title and subtitle scrolling. The playground defaults to overflow title scrolling.
  final LiquidAccessoryTextScroll textScroll;

  @override
  Widget build(BuildContext context) {
    final actionColor = artworkAdaptive
        ? (track.artwork.foreground ?? ink)
        : ink;
    return LiquidMediaPill(
      title: demoMediaAccessoryTitle,
      subtitle: track.subtitle,
      textScroll: textScroll,
      playing: playing,
      onPlayPause: onPlayPause,
      playIconSize: largeActions ? 36 : 34,
      placePrimaryLast: placePrimaryLast,
      onPressed: onOpen,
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
            label: 'Rewind 30 seconds',
            iconSize: largeActions ? 32 : 28,
            color: actionColor,
            onPressed: onRewind,
          ),
        if (showAdd)
          LiquidAccessoryAction(
            icon: Icon(saved ? Icons.check : Icons.add, color: actionColor),
            label: saved ? 'Remove from library' : 'Add to library',
            iconSize: largeActions ? 28 : 26,
            color: actionColor,
            showWhenMinimized: false,
            onPressed: onAdd,
          ),
      ],
    );
  }
}

/// Active game built with [LiquidAccessoryPill].
class GameAccessory extends StatelessWidget {
  /// Creates the game demonstration accessory.
  const GameAccessory({
    super.key,
    required this.onResume,
    required this.onOpen,
    required this.live,
    required this.ink,
    this.textScroll = demoAccessoryTextScroll,
  });

  /// Marks the session active and opens the table.
  final VoidCallback onResume;

  /// Opens the scoreboard and leaves a paused session paused.
  final VoidCallback onOpen;

  /// Whether the playground session is active.
  final bool live;

  /// Foreground color.
  final Color ink;

  /// Title and subtitle scrolling. The playground defaults to overflow title scrolling.
  final LiquidAccessoryTextScroll textScroll;

  @override
  Widget build(BuildContext context) {
    final session = live ? 'Active' : 'Paused';
    return LiquidAccessoryPill(
      title: demoGameAccessoryTitle,
      subtitle: '$session · Round 3 on the western quay',
      onPressed: onOpen,
      textScroll: textScroll,
      textScrollActive: live,
      semanticLabel:
          '$demoGameAccessoryTitle, $session, round 3. Open scoreboard.',
      style: LiquidAccessoryStyle(titleColor: ink),
      artwork: const SizedBox(
        width: 36,
        height: 36,
        child: CoverArt(seed: 11, kind: CoverKind.board),
      ),
      accessoryActions: [
        LiquidAccessoryAction.primary(
          icon: Icon(
            live ? Icons.sports_esports : Icons.play_arrow,
            color: ink,
            size: 32,
          ),
          label: live ? 'Session active' : 'Resume game',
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
    this.circular = true,
    this.textScroll = demoAccessoryTextScroll,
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

  /// Circular ring when true. A horizontal bar when false.
  final bool circular;

  /// Title and subtitle scrolling. The playground defaults to overflow title scrolling.
  final LiquidAccessoryTextScroll textScroll;

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).round();
    final status = paused ? 'Paused' : 'In progress';
    return LiquidAccessoryPill(
      key: const Key('mission-accessory-title'),
      title: demoMissionAccessoryTitle,
      subtitle: '$status on the outer breakwater',
      textScroll: textScroll,
      textScrollActive: !paused,
      semanticLabel:
          '$demoMissionAccessoryTitle. $status. $percent percent. Open mission.',
      progressIndicator: LiquidAccessoryProgress(
        value: progress,
        label: '$percent%',
        kind: circular
            ? LiquidAccessoryProgressKind.circular
            : LiquidAccessoryProgressKind.horizontal,
        color: ink,
      ),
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
    final scheme = Theme.of(context).colorScheme;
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
          style: TextStyle(
            color: scheme.onSurface,
            fontSize: 22,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          entry.detail,
          style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 14),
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
    final scheme = Theme.of(context).colorScheme;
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
                  style: TextStyle(
                    color: scheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  entry.detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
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
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: scheme.outlineVariant),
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
                      style: TextStyle(
                        color: scheme.onSurface,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entry.detail,
                      style: TextStyle(
                        color: scheme.onSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                    if (featured) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Session open',
                        style: TextStyle(
                          color: scheme.tertiary,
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
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: scheme.outlineVariant),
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
                      style: TextStyle(
                        color: scheme.onSurface,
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
                style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: entry.progress,
                  minHeight: 4,
                  backgroundColor: scheme.surfaceContainerHighest,
                  color: scheme.primary,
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
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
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
      child: Text(
        label,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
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

const _stations = <_Entry>[
  _Entry(
    title: 'Morning harbor',
    detail: 'Fictional station · quiet talk',
    seed: 31,
  ),
  _Entry(
    title: 'North band',
    detail: 'Fictional station · ensembles',
    seed: 32,
  ),
  _Entry(
    title: 'Lantern FM',
    detail: 'Fictional station · late sets',
    seed: 33,
  ),
  _Entry(title: 'Glass hour', detail: 'Fictional station · piano', seed: 34),
  _Entry(title: 'South pier', detail: 'Fictional station · weather', seed: 35),
  _Entry(title: 'Paper room', detail: 'Fictional station · readings', seed: 36),
  _Entry(
    title: 'Night ledger',
    detail: 'Fictional station · interviews',
    seed: 37,
  ),
  _Entry(title: 'Low tide', detail: 'Fictional station · field tape', seed: 38),
  _Entry(
    title: 'Upper hall',
    detail: 'Fictional station · ensembles',
    seed: 39,
  ),
];

const _friends = <_Entry>[
  _Entry(title: 'Ada North', detail: 'Usually brings the score pad', seed: 41),
  _Entry(title: 'Jules Ferry', detail: 'Prefers the short games', seed: 42),
  _Entry(title: 'Mina Calder', detail: 'Keeps the round timer', seed: 43),
  _Entry(title: 'Owen Pell', detail: 'Brings the extra dice', seed: 44),
  _Entry(title: 'Ruth Hale', detail: 'Reads the rules aloud', seed: 45),
  _Entry(title: 'Sam Idris', detail: 'Arrives after the first round', seed: 46),
  _Entry(title: 'Tess Okonkwo', detail: 'Tracks the score on paper', seed: 47),
  _Entry(title: 'Uma Voss', detail: 'Prefers cooperative games', seed: 48),
  _Entry(title: 'Will Serra', detail: 'Shuffles between rounds', seed: 49),
  _Entry(title: 'Yara Quinn', detail: 'Keeps the unused cards', seed: 50),
  _Entry(title: 'Ned Alvarez', detail: 'Sits nearest the window', seed: 51),
];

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
  _Entry(
    title: 'Closing bell',
    detail: 'Room tone · after the audience left · 11 minutes',
    seed: 61,
  ),
  _Entry(
    title: 'Stair recording',
    detail: 'Footsteps and a distant piano · 14 minutes',
    seed: 62,
  ),
  _Entry(
    title: 'Map room',
    detail: 'Spoken inventory · afternoon · 22 minutes',
    seed: 63,
  ),
  _Entry(
    title: 'West window',
    detail: 'Wind and a single violin · 19 minutes',
    seed: 64,
  ),
];

const _gameEntries = <_Entry>[
  _Entry(
    title: 'Harbor Raid',
    detail: '4 players · cooperative · round 3 of 6',
    seed: 11,
    group: 'table',
    progress: 1,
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
    group: 'table',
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
  _Entry(
    title: 'Tide Ledger',
    detail: '2–4 players · still on the table',
    seed: 71,
    group: 'table',
  ),
  _Entry(
    title: 'Archive Duel',
    detail: '2 players · just boxed',
    seed: 72,
    group: 'table',
  ),
  _Entry(title: 'Copper Market', detail: '3–6 players · trading', seed: 73),
  _Entry(title: 'Quiet Orchard', detail: 'Solo · puzzle · unopened', seed: 74),
  _Entry(title: 'Ferry Route', detail: '2–4 players · race', seed: 75),
  _Entry(title: 'Lamp District', detail: 'Party · deduction', seed: 76),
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
  _Entry(
    title: 'Sound the channel bell',
    detail: 'Waiting on the tide table',
    seed: 81,
    group: 'pier',
    progress: 0.2,
  ),
  _Entry(
    title: 'Mark the low-water posts',
    detail: 'Not started',
    seed: 82,
    group: 'pier',
    progress: 0,
  ),
  _Entry(
    title: 'Count the loose pilings',
    detail: 'Half the row is logged',
    seed: 83,
    group: 'pier',
    progress: 0.5,
  ),
  _Entry(
    title: 'Sketch the ferry slip',
    detail: 'Pencil draft on the desk',
    seed: 84,
    group: 'pier',
    progress: 0.33,
  ),
  _Entry(
    title: 'Check the north lamp',
    detail: 'Glass is fogged',
    seed: 85,
    group: 'pier',
    progress: 0.12,
  ),
  _Entry(
    title: 'Log the morning boats',
    detail: 'Three names still missing',
    seed: 86,
    group: 'pier',
    progress: 0.44,
  ),
  _Entry(
    title: 'Clear the rope locker',
    detail: 'Scheduled after lunch',
    seed: 87,
    group: 'pier',
    progress: 0.08,
  ),
  _Entry(
    title: 'Note the channel drift',
    detail: 'Compare with last week',
    seed: 88,
    group: 'pier',
    progress: 0.61,
  ),
  _Entry(
    title: 'File the wing photographs',
    detail: 'Two rolls are unlabeled',
    seed: 89,
    group: 'wing',
    progress: 0.22,
  ),
  _Entry(
    title: 'Measure the landing',
    detail: 'Tape is still in the hall',
    seed: 90,
    group: 'wing',
    progress: 0.18,
  ),
  _Entry(
    title: 'Patch the west plaster',
    detail: 'Waiting on a dry day',
    seed: 91,
    group: 'wing',
    progress: 0.05,
  ),
  _Entry(
    title: 'List the spare lamps',
    detail: 'Shelf three is unfinished',
    seed: 92,
    group: 'wing',
    progress: 0.37,
  ),
  _Entry(
    title: 'Copy the stair plan',
    detail: 'Original stays in the archive',
    seed: 93,
    group: 'wing',
    progress: 0.48,
  ),
  _Entry(
    title: 'Oil the landing hinge',
    detail: 'Not started',
    seed: 94,
    group: 'wing',
    progress: 0,
  ),
  _Entry(
    title: 'Tag the closed rooms',
    detail: 'Eight doors remain',
    seed: 95,
    group: 'wing',
    progress: 0.26,
  ),
  _Entry(
    title: 'Review the west inventory',
    detail: 'In review',
    seed: 96,
    group: 'wing',
    progress: 0.8,
  ),
  _Entry(
    title: 'Seal the south lock',
    detail: 'Waiting on the key count',
    seed: 97,
    group: 'close',
    progress: 0.16,
  ),
  _Entry(
    title: 'Box the spare charts',
    detail: 'Half are already wrapped',
    seed: 98,
    group: 'close',
    progress: 0.52,
  ),
  _Entry(
    title: 'Sign the closing ledger',
    detail: 'Last page is blank',
    seed: 99,
    group: 'close',
    progress: 0.09,
  ),
  _Entry(
    title: 'Extinguish the yard lamps',
    detail: 'Scheduled at dusk',
    seed: 100,
    group: 'close',
    progress: 0,
  ),
  _Entry(
    title: 'Store the tide book',
    detail: 'Shelf label is missing',
    seed: 101,
    group: 'close',
    progress: 0.41,
  ),
  _Entry(
    title: 'Confirm the empty rooms',
    detail: 'West wing is still open',
    seed: 102,
    group: 'close',
    progress: 0.63,
  ),
  _Entry(
    title: 'Write the handoff note',
    detail: 'Two sentences left',
    seed: 103,
    group: 'close',
    progress: 0.74,
  ),
  _Entry(
    title: 'Lock the chart drawer',
    detail: 'Not started',
    seed: 104,
    group: 'close',
    progress: 0.02,
  ),
];

/// Full-player demonstration. Playback stays in the example.
class RecordingPlayerPage extends StatelessWidget {
  /// Creates the player page.
  const RecordingPlayerPage({
    super.key,
    required this.title,
    required this.subtitle,
    required this.playing,
    required this.saved,
    required this.positionLabel,
    required this.seed,
    required this.onPlay,
    required this.onSave,
    required this.onRewind,
    required this.onForward,
  });

  /// Recording title.
  final String title;

  /// Recording subtitle.
  final String subtitle;

  /// Whether the control shows pause.
  final bool playing;

  /// Whether the recording is saved.
  final bool saved;

  /// Simulated position, already formatted.
  final String positionLabel;

  /// Cover seed.
  final int seed;

  /// Toggles playback.
  final VoidCallback onPlay;

  /// Toggles the saved mark.
  final VoidCallback onSave;

  /// Moves backward 30 seconds.
  final VoidCallback onRewind;

  /// Moves forward 30 seconds.
  final VoidCallback onForward;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Now playing')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          SizedBox(
            height: 180,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CoverArt(seed: seed, kind: CoverKind.album),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(subtitle),
          const SizedBox(height: 16),
          Text('Position $positionLabel'),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: [
              FilledButton(
                onPressed: onRewind,
                child: const Text('Rewind 30 seconds'),
              ),
              FilledButton(
                onPressed: onPlay,
                child: Text(playing ? 'Pause' : 'Play'),
              ),
              FilledButton(
                onPressed: onForward,
                child: const Text('Forward 30 seconds'),
              ),
              FilledButton(
                onPressed: onSave,
                child: Text(saved ? 'Remove from library' : 'Add to library'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One fictional mission owned by the playground.
class DemoMission {
  /// Creates a mission row.
  const DemoMission(this.title, this.status, this.progress);

  /// Mission name.
  final String title;

  /// Running, Paused, or Review.
  final String status;

  /// This mission's own 0–1 progress. Not an aggregate.
  final double progress;
}

/// Five fictional missions. None of these values is a package type.
const demoMissions = <DemoMission>[
  DemoMission('North pier survey', 'Running', 0.62),
  DemoMission('Archive the west wing', 'Running', 0.41),
  DemoMission('Measure the tide marks', 'Paused', 0.28),
  DemoMission('Chart the lantern route', 'Review', 0.80),
  DemoMission('Close the south lock', 'Running', 0.15),
];

/// Summary accessory for several active missions.
class MissionFleetAccessory extends StatelessWidget {
  /// Creates the multi-mission summary.
  const MissionFleetAccessory({
    super.key,
    required this.missions,
    required this.onOpen,
    required this.ink,
  });

  /// Missions the playground is demonstrating.
  final List<DemoMission> missions;

  /// Opens the mission list. This is not a pause control.
  final VoidCallback onOpen;

  /// Foreground color.
  final Color ink;

  @override
  Widget build(BuildContext context) {
    final running = missions.where((mission) => mission.status == 'Running');
    final paused = missions.where((mission) => mission.status == 'Paused');
    final review = missions.where((mission) => mission.status == 'Review');
    final summary =
        '${running.length} running · ${paused.length} paused · ${review.length} review';
    return LiquidAccessoryPill(
      onPressed: onOpen,
      semanticLabel:
          '${missions.length} active missions. $summary. Open the list.',
      builder: (context, presentation) {
        final wide = presentation.maxWidth >= 160;
        return Row(
          children: [
            Icon(
              Icons.assignment_outlined,
              key: const Key('mission-fleet-icon'),
              color: ink,
              size: 22,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${missions.length} active missions',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w600,
                      height: 1.1,
                    ),
                  ),
                  if (wide)
                    Text(
                      summary,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: ink.withValues(alpha: 0.72),
                        fontSize: 12,
                        height: 1.1,
                      ),
                    ),
                ],
              ),
            ),
            if (review.isNotEmpty)
              Text(
                'Review',
                key: const Key('mission-review-badge'),
                style: TextStyle(
                  color: ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
          ],
        );
      },
    );
  }
}

/// List of the playground's active missions.
class MissionBoardPage extends StatelessWidget {
  /// Creates the mission list.
  const MissionBoardPage({
    super.key,
    required this.missions,
    required this.onOpen,
  });

  /// Missions to list.
  final List<DemoMission> missions;

  /// Opens one mission. The list does not pause the others.
  final ValueChanged<DemoMission> onOpen;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Active missions')),
      body: ListView(
        children: [
          for (final mission in missions)
            ListTile(
              key: Key('mission-${mission.title}'),
              title: Text(mission.title),
              subtitle: Text(
                '${mission.status} · ${(mission.progress * 100).round()}%',
              ),
              onTap: () => onOpen(mission),
            ),
        ],
      ),
    );
  }
}

/// Cart that paints itself from the public slot description.
class CartAccessory extends StatelessWidget {
  /// Creates the cart demonstration.
  const CartAccessory({
    super.key,
    required this.count,
    required this.ink,
    required this.ownSurface,
    required this.onOpen,
    required this.onReview,
  });

  /// Item count owned by the playground.
  final int count;

  /// Foreground color.
  final Color ink;

  /// Whether the cart paints its background instead of the dock.
  final bool ownSurface;

  /// Opens the cart summary.
  final VoidCallback onOpen;

  /// Review action. This does not open the summary.
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final slot = LiquidDockSlot.maybeOf(context);
    final minimized = slot?.minimized ?? false;
    final plain = slot?.style == LiquidDockStyle.plain;
    final background = !ownSurface
        ? null
        : plain
        ? (slot?.theme?.brightness == Brightness.light
              ? const Color(0xFFE4D3BC)
              : const Color(0xFF3C342C))
        : const Color(0xFF2A2622);
    // The caller-owned fill chooses its own ink. The dock theme does not.
    final foreground = background == null
        ? ink
        : background.computeLuminance() > 0.45
        ? const Color(0xFF141210)
        : const Color(0xFFF7F4EF);
    final content = Row(
      children: [
        Expanded(
          child: GestureDetector(
            key: const Key('cart-body'),
            behavior: HitTestBehavior.opaque,
            onTap: onOpen,
            child: Row(
              children: [
                if (minimized) ...[
                  Icon(
                    Icons.shopping_cart_outlined,
                    color: foreground,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    minimized ? '$count' : '$count items in the cart',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (!minimized)
          GestureDetector(
            key: const Key('cart-review'),
            behavior: HitTestBehavior.opaque,
            onTap: onReview,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                'Review',
                style: TextStyle(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
      ],
    );
    final body = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: content,
    );
    if (!ownSurface) {
      return body;
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final filled =
            constraints.hasBoundedWidth && constraints.hasBoundedHeight;
        return DecoratedBox(
          key: const Key('cart-own-surface'),
          decoration: BoxDecoration(
            color: background!,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          ),
          child: filled ? SizedBox.expand(child: body) : body,
        );
      },
    );
  }
}

/// Scoreboard for the active fictional game.
class GameTablePage extends StatelessWidget {
  /// Creates the game page.
  const GameTablePage({super.key, required this.resumed, required this.live});

  /// Whether resume was the control that opened the page.
  final bool resumed;

  /// Session state after this navigation.
  final bool live;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Harbor Raid')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            resumed ? 'Resumed Harbor Raid' : 'Harbor Raid scoreboard',
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(live ? 'Session active' : 'Session paused'),
          const SizedBox(height: 8),
          const Text('Round 3 of 6. The scores are fictional.'),
          const SizedBox(height: 16),
          const Text('Ada North · 12'),
          const Text('Jules Ferry · 9'),
          const Text('Mina Calder · 11'),
          const Text('You · 8'),
        ],
      ),
    );
  }
}

/// Detail page for the active fictional mission.
class MissionDetailPage extends StatelessWidget {
  /// Creates the mission page.
  const MissionDetailPage({
    super.key,
    this.title = 'North pier survey',
    this.status,
    required this.paused,
    required this.progress,
    required this.onPause,
    this.showPause = true,
  });

  /// Mission name.
  final String title;

  /// Status line. Null uses the pause flag.
  final String? status;

  /// Whether the mission is paused.
  final bool paused;

  /// 0–1 progress.
  final double progress;

  /// Toggles pause.
  final VoidCallback onPause;

  /// Whether this page offers a pause control. The mission list does not.
  final bool showPause;

  @override
  Widget build(BuildContext context) {
    final percent = (progress * 100).round();
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            status ?? (paused ? 'Paused' : 'In progress'),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text('$percent percent. The survey is fictional.'),
          if (showPause) ...[
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onPause,
              child: Text(paused ? 'Resume mission' : 'Pause mission'),
            ),
          ],
        ],
      ),
    );
  }
}
