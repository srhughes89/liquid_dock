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
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return MaterialApp(
      home: Scaffold(
        // Scaffold resizes the body. It does not lift bottomNavigationBar.
        // Pad the bar once. Do not also add the inset to the body.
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
        bottomNavigationBar: Padding(
          padding: EdgeInsets.only(bottom: keyboard),
          child: LiquidDock(
            controller: _controller,
            clearance: LiquidDockClearance.includeSafeInset,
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
      ),
    );
  }
}
