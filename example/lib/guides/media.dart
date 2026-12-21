// Complete example for doc/guides/06-media.md
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() => runApp(const MediaGuideApp());

/// Media accessory with play/pause and an optional Add action.
class MediaGuideApp extends StatefulWidget {
  /// Creates the media example.
  const MediaGuideApp({super.key});

  @override
  State<MediaGuideApp> createState() => _MediaGuideAppState();
}

class _MediaGuideAppState extends State<MediaGuideApp> {
  final LiquidDockController _controller = LiquidDockController(itemCount: 3);
  bool _playing = false;
  bool _saved = false;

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
          child: Text(_playing ? 'Playing Evening session' : 'Paused'),
        ),
        bottomNavigationBar: LiquidDock(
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
          topAccessory: LiquidMediaPill(
            artwork: const ColoredBox(color: Color(0xFFCC6A32)),
            title: 'Evening session',
            subtitle: 'North hall',
            playing: _playing,
            placePrimaryLast: true,
            onPlayPause: () => setState(() => _playing = !_playing),
            onPressed: () {},
            accessoryActions: [
              LiquidAccessoryAction(
                icon: Icon(_saved ? Icons.check : Icons.add),
                label: 'Add',
                onPressed: () => setState(() => _saved = !_saved),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
