// Complete example for doc/guides/01-basic-navigation.md
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() => runApp(const BasicNavigationApp());

/// Three destinations and no accessories.
class BasicNavigationApp extends StatefulWidget {
  /// Creates the basic navigation example.
  const BasicNavigationApp({super.key});

  @override
  State<BasicNavigationApp> createState() => _BasicNavigationAppState();
}

class _BasicNavigationAppState extends State<BasicNavigationApp> {
  final LiquidDockController _controller = LiquidDockController(itemCount: 3);
  double _clearance = 0;

  static const _pages = ['Home', 'Library', 'Create'];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        extendBody: true,
        body: ListenableBuilder(
          listenable: _controller,
          builder: (context, _) {
            return ListView(
              padding: EdgeInsets.only(bottom: _clearance),
              children: [
                const SizedBox(height: 24),
                Text(
                  _pages[_controller.selectedIndex],
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                for (var i = 0; i < 20; i++)
                  ListTile(title: Text('Item ${i + 1}')),
              ],
            );
          },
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
          onMetrics: (metrics) {
            if (metrics.contentClearance != _clearance) {
              setState(() => _clearance = metrics.contentClearance);
            }
          },
        ),
      ),
    );
  }
}
