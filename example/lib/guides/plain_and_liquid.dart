// Complete example for doc/guides/02-plain-and-liquid.md
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() => runApp(const PlainAndLiquidApp());

/// Switches the same destinations between Liquid and Plain.
class PlainAndLiquidApp extends StatefulWidget {
  /// Creates the style-switch example.
  const PlainAndLiquidApp({super.key});

  @override
  State<PlainAndLiquidApp> createState() => _PlainAndLiquidAppState();
}

class _PlainAndLiquidAppState extends State<PlainAndLiquidApp> {
  final LiquidDockController _controller = LiquidDockController(itemCount: 3);
  LiquidDockStyle _style = LiquidDockStyle.glass;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Plain and Liquid'),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _style = _style == LiquidDockStyle.glass
                      ? LiquidDockStyle.plain
                      : LiquidDockStyle.glass;
                });
              },
              child: Text(
                _style == LiquidDockStyle.glass ? 'Use Plain' : 'Use Liquid',
              ),
            ),
          ],
        ),
        body: const Center(
          child: Text('Selection stays when the style changes.'),
        ),
        bottomNavigationBar: LiquidDock(
          controller: _controller,
          clearance: LiquidDockClearance.includeSafeInset,
          style: _style,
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
