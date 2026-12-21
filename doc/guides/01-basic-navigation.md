# Basic navigation

This is the smallest useful dock: three destinations, a controller, and content padding from the dock metrics.

Liquid Dock supports two to five destinations. The application still decides which page is visible.

## Install

Follow the [README install](../../README.md#install). Then copy `example/lib/guides/basic_navigation.dart` over `lib/main.dart`, or paste the example below. If the new project still has the template counter test, replace or delete `test/widget_test.dart` before running `flutter test`.

## What Liquid Dock does

- Paints the destinations and the selection indicator.
- Stores `selectedIndex` on the controller.
- Reports `contentClearance` through `onMetrics`.

## What the application does

- Builds the page for `controller.selectedIndex`.
- Disposes a controller it created.
- Pads the scrollable body with the reported clearance.

## Example

```dart
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() => runApp(const BasicNavigationApp());

class BasicNavigationApp extends StatefulWidget {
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
```

`extendBody: true` lets page color draw under the glass. The list still needs bottom padding so the last row is not hidden.

`Scaffold` places this custom bar at the bottom of the scaffold. It does not lift the bar above the home indicator. Set `clearance: LiquidDockClearance.includeSafeInset` unless an ancestor already reserved that inset. See [Troubleshooting](../troubleshooting.md).

Next: [Plain and Liquid](02-plain-and-liquid.md).
