// Complete example for doc/guides/04-search.md
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() => runApp(const SearchGuideApp());

/// Trailing Search plus an optional Search destination.
class SearchGuideApp extends StatefulWidget {
  /// Creates the Search example.
  const SearchGuideApp({super.key});

  @override
  State<SearchGuideApp> createState() => _SearchGuideAppState();
}

class _SearchGuideAppState extends State<SearchGuideApp> {
  final LiquidDockController _controller = LiquidDockController(itemCount: 3);
  final TextEditingController _query = TextEditingController();
  bool _searchAsDestination = false;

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
        appBar: AppBar(
          title: const Text('Search'),
          actions: [
            TextButton(
              onPressed: () {
                setState(() => _searchAsDestination = !_searchAsDestination);
              },
              child: Text(
                _searchAsDestination ? 'Use trailing Search' : 'Use Search tab',
              ),
            ),
          ],
        ),
        body: ListenableBuilder(
          listenable: Listenable.merge([_controller, _query]),
          builder: (context, _) {
            final searching =
                _controller.trailingSelected ||
                (_searchAsDestination && _controller.selectedIndex == 2);
            return Center(
              child: Text(
                searching
                    ? 'Query: ${_query.text.isEmpty ? '—' : _query.text}'
                    : 'Destination ${_controller.selectedIndex}',
              ),
            );
          },
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.only(bottom: keyboard),
          child: LiquidDock(
            controller: _controller,
            clearance: LiquidDockClearance.includeSafeInset,
            items: [
              const LiquidDockItem(
                label: 'Home',
                icon: Icon(Icons.home_outlined),
              ),
              const LiquidDockItem(
                label: 'Library',
                icon: Icon(Icons.library_music_outlined),
              ),
              if (_searchAsDestination)
                const LiquidDockItem(label: 'Search', icon: Icon(Icons.search))
              else
                const LiquidDockItem(label: 'Create', icon: Icon(Icons.add)),
            ],
            trailing: _searchAsDestination
                ? null
                : LiquidSearchPill(
                    textController: _query,
                    hint: 'Find a recording',
                    autofocusOnSelect: true,
                    onChanged: (_) => setState(() {}),
                  ),
          ),
        ),
      ),
    );
  }
}
