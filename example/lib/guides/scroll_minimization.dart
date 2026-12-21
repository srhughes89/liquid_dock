// Complete example for doc/guides/03-scroll-minimization.md
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() => runApp(const ScrollMinimizationApp());

/// Forwards list scrolling so Liquid mode can minimize and expand.
class ScrollMinimizationApp extends StatefulWidget {
  /// Creates the scroll-minimization example.
  const ScrollMinimizationApp({super.key});

  @override
  State<ScrollMinimizationApp> createState() => _ScrollMinimizationAppState();
}

class _ScrollMinimizationAppState extends State<ScrollMinimizationApp> {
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
        extendBody: true,
        body: NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification is ScrollUpdateNotification) {
              _controller.handleScroll(
                notification.metrics.pixels,
                notification.scrollDelta ?? 0,
              );
            }
            return false;
          },
          child: ListView.builder(
            itemCount: 40,
            itemBuilder: (context, index) =>
                ListTile(title: Text('Row ${index + 1}')),
          ),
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
        ),
      ),
    );
  }
}
