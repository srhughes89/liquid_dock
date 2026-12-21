// Complete example for doc/guides/07-artwork-colors.md
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() => runApp(const ArtworkColorsApp());

/// Host-supplied Plain accessory colors. Liquid Dock does not sample pixels.
class ArtworkColorsApp extends StatefulWidget {
  /// Creates the artwork-color example.
  const ArtworkColorsApp({super.key});

  @override
  State<ArtworkColorsApp> createState() => _ArtworkColorsAppState();
}

class _ArtworkColorsAppState extends State<ArtworkColorsApp> {
  final LiquidDockController _controller = LiquidDockController(itemCount: 3);

  // The host extracts or chooses these colors. This example uses fixed values.
  static const _artwork = LiquidArtworkStyle(
    background: Color(0xFF3A2418),
    foreground: Color(0xFFF4E6D8),
    accent: Color(0xFFE8A15A),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: const Center(
          child: Text('Plain mode uses the host-supplied artwork colors.'),
        ),
        bottomNavigationBar: LiquidDock(
          controller: _controller,
          clearance: LiquidDockClearance.includeSafeInset,
          style: LiquidDockStyle.plain,
          items: const [
            LiquidDockItem(label: 'Home', icon: Icon(Icons.home_outlined)),
            LiquidDockItem(
              label: 'Library',
              icon: Icon(Icons.library_music_outlined),
            ),
            LiquidDockItem(label: 'Create', icon: Icon(Icons.add)),
          ],
          topAccessory: const LiquidMediaPill(
            artwork: ColoredBox(color: Color(0xFFCC6A32)),
            title: 'Evening session',
            subtitle: 'North hall',
            artworkStyle: _artwork,
          ),
        ),
      ),
    );
  }
}
