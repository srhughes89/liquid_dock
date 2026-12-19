// Complete example for doc/guides/09-summary-tasks.md
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() => runApp(const SummaryTasksApp());

/// Several active tasks collapsed into one summary accessory.
class SummaryTasksApp extends StatefulWidget {
  /// Creates the summary-task example.
  const SummaryTasksApp({super.key});

  @override
  State<SummaryTasksApp> createState() => _SummaryTasksAppState();
}

class _SummaryTasksAppState extends State<SummaryTasksApp> {
  final LiquidDockController _controller = LiquidDockController(itemCount: 3);
  final List<String> _tasks = ['Export mix', 'Sync library', 'Backup notes'];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: ListView(
          children: [
            for (final task in _tasks)
              ListTile(
                title: Text(task),
                trailing: IconButton(
                  tooltip: 'Finish $task',
                  onPressed: () => setState(() => _tasks.remove(task)),
                  icon: const Icon(Icons.check),
                ),
              ),
          ],
        ),
        bottomNavigationBar: LiquidDock(
          controller: _controller,
          items: const [
            LiquidDockItem(label: 'Home', icon: Icon(Icons.home_outlined)),
            LiquidDockItem(
              label: 'Library',
              icon: Icon(Icons.library_music_outlined),
            ),
            LiquidDockItem(label: 'Create', icon: Icon(Icons.add)),
          ],
          topAccessory: _tasks.isEmpty
              ? null
              : LiquidAccessoryPill(
                  title: '${_tasks.length} tasks running',
                  subtitle: _tasks.first,
                  leading: const Icon(Icons.hourglass_top),
                  progressIndicator: LiquidAccessoryProgress(
                    value: 1 - (_tasks.length / 3),
                  ),
                ),
        ),
      ),
    );
  }
}
