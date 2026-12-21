// Complete example for doc/guides/10-custom-accessory.md
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() => runApp(const CustomAccessoryApp());

/// A host-built accessory that reads LiquidDockSlot.minimized.
class CustomAccessoryApp extends StatefulWidget {
  /// Creates the custom-accessory example.
  const CustomAccessoryApp({super.key});

  @override
  State<CustomAccessoryApp> createState() => _CustomAccessoryAppState();
}

class _CustomAccessoryAppState extends State<CustomAccessoryApp> {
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
        body: const Center(
          child: Text('Scroll or wait for the compact layout.'),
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
          topAccessory: const _RecordingChip(),
        ),
      ),
    );
  }
}

class _RecordingChip extends StatelessWidget {
  const _RecordingChip();

  @override
  Widget build(BuildContext context) {
    final slot = LiquidDockSlot.maybeOf(context);
    final minimized = slot?.minimized ?? false;
    return LiquidDockAccessory(
      useDockSurface: false,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xE61C1C1E),
          borderRadius: BorderRadius.circular(minimized ? 18 : 22),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: minimized ? 10 : 14,
            vertical: minimized ? 6 : 10,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.fiber_manual_record, color: Color(0xFFFF453A)),
              if (!minimized) ...[
                const SizedBox(width: 8),
                const Text(
                  'Recording',
                  style: TextStyle(color: Color(0xFFF5F5F7)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
