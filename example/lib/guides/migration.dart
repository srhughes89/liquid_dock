// Complete example for doc/guides/12-migration.md
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() => runApp(const MigrationGuideApp());

/// Replaces a Material NavigationBar with Liquid Dock.
///
/// Keep the application's selected index and page switch. Remove the old
/// NavigationBar. Do not render both bars at once.
class MigrationGuideApp extends StatefulWidget {
  /// Creates the migration example.
  const MigrationGuideApp({super.key});

  @override
  State<MigrationGuideApp> createState() => _MigrationGuideAppState();
}

class _MigrationGuideAppState extends State<MigrationGuideApp> {
  final LiquidDockController _controller = LiquidDockController(itemCount: 3);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            return Center(child: Text('Page ${_controller.selectedIndex}'));
          },
        ),
        bottomNavigationBar: LiquidDock(
          controller: _controller,
          clearance: LiquidDockClearance.includeSafeInset,
          onChanged: (selection) {
            // Route only when the destination or trailing Search selection changes.
            // Minimize and expand keep the same selectedIndex.
          },
          items: const [
            LiquidDockItem(label: 'Home', icon: Icon(Icons.home_outlined)),
            LiquidDockItem(
              label: 'Library',
              icon: Icon(Icons.library_music_outlined),
            ),
            LiquidDockItem(label: 'Create', icon: Icon(Icons.add)),
          ],
        ),
      ),
    );
  }
}
