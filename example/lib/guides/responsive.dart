// Complete example for doc/guides/11-responsive.md
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() => runApp(const ResponsiveGuideApp());

/// Same dock on phone, tablet, and desktop widths.
class ResponsiveGuideApp extends StatefulWidget {
  /// Creates the responsive example.
  const ResponsiveGuideApp({super.key});

  @override
  State<ResponsiveGuideApp> createState() => _ResponsiveGuideAppState();
}

class _ResponsiveGuideAppState extends State<ResponsiveGuideApp> {
  final LiquidDockController _controller = LiquidDockController(itemCount: 4);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final theme = width >= 900
        ? const LiquidDockTheme.dark().copyWith(maxWidth: 420)
        : width >= 600
        ? const LiquidDockTheme.dark().copyWith(maxWidth: 520)
        : const LiquidDockTheme.dark();

    return MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text(
            width >= 900
                ? 'Desktop'
                : width >= 600
                ? 'Tablet'
                : 'Phone',
          ),
        ),
        bottomNavigationBar: LiquidDock(
          controller: _controller,
          clearance: LiquidDockClearance.includeSafeInset,
          theme: theme,
          items: const [
            LiquidDockItem(label: 'Home', icon: Icon(Icons.home_outlined)),
            LiquidDockItem(
              label: 'Library',
              icon: Icon(Icons.library_music_outlined),
            ),
            LiquidDockItem(label: 'Create', icon: Icon(Icons.add)),
            LiquidDockItem(label: 'Profile', icon: Icon(Icons.person_outline)),
          ],
        ),
      ),
    );
  }
}
