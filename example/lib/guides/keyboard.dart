// Complete example for doc/guides/05-keyboard.md
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() => runApp(const KeyboardGuideApp());

/// Search focus, dismissal, reopening, and query handling.
class KeyboardGuideApp extends StatefulWidget {
  /// Creates the keyboard example.
  const KeyboardGuideApp({super.key});

  @override
  State<KeyboardGuideApp> createState() => _KeyboardGuideAppState();
}

class _KeyboardGuideAppState extends State<KeyboardGuideApp> {
  final LiquidDockController _controller = LiquidDockController(itemCount: 3);
  final TextEditingController _query = TextEditingController();
  final FocusNode _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        // Scaffold already lifts bottomNavigationBar above the keyboard.
        // Do not add MediaQuery.viewInsets yourself.
        body: ListenableBuilder(
          listenable: _query,
          builder: (context, _) {
            return Center(
              child: Text(
                _query.text.isEmpty ? 'No query' : 'Results for ${_query.text}',
              ),
            );
          },
        ),
        bottomNavigationBar: LiquidDock(
          controller: _controller,
          hideClusterWhenKeyboardOpen: true,
          hideTopAccessoryWhenKeyboardOpen: true,
          items: const [
            LiquidDockItem(label: 'Home', icon: Icon(Icons.home_outlined)),
            LiquidDockItem(
              label: 'Library',
              icon: Icon(Icons.library_music_outlined),
            ),
            LiquidDockItem(label: 'Create', icon: Icon(Icons.add)),
          ],
          trailing: LiquidSearchPill(
            textController: _query,
            focusNode: _focus,
            autofocusOnSelect: true,
            hint: 'Search',
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) => _focus.unfocus(),
            onClear: () => setState(() {}),
            onDismiss: () => setState(() {}),
          ),
        ),
      ),
    );
  }
}
