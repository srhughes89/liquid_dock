// Complete example for a custom Now Playing bar that reuses
// LiquidAccessoryScrollingText.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() => runApp(const CustomNowPlayingApp());

/// A host-built Now Playing bar. The application keeps its own layout.
class CustomNowPlayingApp extends StatefulWidget {
  /// Creates the custom Now Playing example.
  const CustomNowPlayingApp({super.key});

  @override
  State<CustomNowPlayingApp> createState() => _CustomNowPlayingAppState();
}

class _CustomNowPlayingAppState extends State<CustomNowPlayingApp> {
  final LiquidDockController _controller = LiquidDockController(itemCount: 3);
  bool _playing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text(_playing ? 'Playing archive session' : 'Paused'),
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _CustomNowPlayingBar(
              playing: _playing,
              onPlayPause: () => setState(() => _playing = !_playing),
            ),
            LiquidDock(
              controller: _controller,
              clearance: LiquidDockClearance.includeSafeInset,
              items: const [
                LiquidDockItem(label: 'Home', icon: Icon(Icons.home_outlined)),
                LiquidDockItem(
                  label: 'Library',
                  icon: Icon(Icons.library_music_outlined),
                ),
                LiquidDockItem(label: 'Create', icon: Icon(Icons.add)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomNowPlayingBar extends StatelessWidget {
  const _CustomNowPlayingBar({
    required this.playing,
    required this.onPlayPause,
  });

  final bool playing;
  final VoidCallback onPlayPause;

  static const _title = 'Evening session from the north hall archive';

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF1C1C1E),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Row(
          children: [
            const ColoredBox(
              color: Color(0xFFCC6A32),
              child: SizedBox(width: 36, height: 36),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  LiquidAccessoryScrollingText(
                    text: _title,
                    policy: LiquidAccessoryTextScrollPolicy.whenActive,
                    active: playing,
                    style: const TextStyle(
                      color: Color(0xFFF5F5F7),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Text(
                    'North hall',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: Color(0xB3F5F5F7), fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: playing ? 'Pause' : 'Play',
              onPressed: onPlayPause,
              icon: Icon(
                playing ? Icons.pause : Icons.play_arrow,
                color: const Color(0xFFF5F5F7),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
