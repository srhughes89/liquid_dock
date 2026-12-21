// Complete example for doc/guides/08-progress.md
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() => runApp(const ProgressGuideApp());

/// Generic accessory with a progress indicator.
class ProgressGuideApp extends StatefulWidget {
  /// Creates the progress example.
  const ProgressGuideApp({super.key});

  @override
  State<ProgressGuideApp> createState() => _ProgressGuideAppState();
}

class _ProgressGuideAppState extends State<ProgressGuideApp> {
  final LiquidDockController _controller = LiquidDockController(itemCount: 3);
  double _progress = 0.42;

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
          child: TextButton(
            onPressed: () {
              setState(() => _progress = (_progress + 0.1).clamp(0, 1));
            },
            child: const Text('Advance upload'),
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
          topAccessory: LiquidAccessoryPill(
            title: 'Uploading rehearsal',
            subtitle: '${(_progress * 100).round()}%',
            leading: const Icon(Icons.cloud_upload_outlined),
            progressIndicator: LiquidAccessoryProgress(
              value: _progress,
              label: '${(_progress * 100).round()}%',
            ),
            accessoryActions: [
              LiquidAccessoryAction(
                icon: const Icon(Icons.close),
                label: 'Cancel',
                onPressed: () => setState(() => _progress = 0),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
