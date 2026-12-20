// Complete example for the stacked layout in doc/guides/05-keyboard.md
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() => runApp(const StackedKeyboardApp());

/// Stacked dock that owns the keyboard inset once.
class StackedKeyboardApp extends StatefulWidget {
  /// Creates the stacked keyboard example.
  const StackedKeyboardApp({super.key});

  @override
  State<StackedKeyboardApp> createState() => _StackedKeyboardAppState();
}

class _StackedKeyboardAppState extends State<StackedKeyboardApp> {
  final LiquidDockController _controller = LiquidDockController(itemCount: 3);
  final TextEditingController _query = TextEditingController();
  double _clearance = 0;

  @override
  void dispose() {
    _controller.dispose();
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return MaterialApp(
      home: Scaffold(
        // The dock is stacked, so the scaffold must not also lift it.
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            ListView(
              padding: EdgeInsets.only(bottom: _clearance + keyboard),
              children: [
                for (var i = 0; i < 20; i++)
                  ListTile(title: Text('Row ${i + 1}')),
              ],
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: keyboard,
              child: LiquidDock(
                controller: _controller,
                clearance: LiquidDockClearance.includeSafeInset,
                hideClusterWhenKeyboardOpen: true,
                hideTopAccessoryWhenKeyboardOpen: true,
                items: const [
                  LiquidDockItem(
                    label: 'Home',
                    icon: Icon(Icons.home_outlined),
                  ),
                  LiquidDockItem(
                    label: 'Library',
                    icon: Icon(Icons.library_music_outlined),
                  ),
                  LiquidDockItem(label: 'Create', icon: Icon(Icons.add)),
                ],
                trailing: LiquidSearchPill(
                  textController: _query,
                  autofocusOnSelect: true,
                  onChanged: (_) => setState(() {}),
                ),
                onMetrics: (metrics) {
                  if (metrics.contentClearance != _clearance) {
                    setState(() => _clearance = metrics.contentClearance);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
