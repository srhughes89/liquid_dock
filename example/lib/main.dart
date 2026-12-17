// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() {
  runApp(const LiquidDockExampleApp());
}

/// Foundation shell that exercises controller ownership and both dock styles.
///
/// The painted surface is the solid foundation host. Glass and plain
/// renderers arrive in a later milestone.
class LiquidDockExampleApp extends StatefulWidget {
  /// Creates the example shell.
  const LiquidDockExampleApp({super.key});

  @override
  State<LiquidDockExampleApp> createState() => _LiquidDockExampleAppState();
}

class _LiquidDockExampleAppState extends State<LiquidDockExampleApp> {
  final LiquidDockController _controller = LiquidDockController(itemCount: 3);
  final ScrollController _scroll = ScrollController();
  LiquidDockStyle _style = LiquidDockStyle.glass;
  LiquidDockMinimize _minimize = LiquidDockMinimize.onScrollDown;
  bool _topAccessory = true;
  double _lastOffset = 0;

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final selection = _controller.selection;
          return Scaffold(
            appBar: AppBar(title: const Text('Liquid Dock foundation')),
            body: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification is ScrollUpdateNotification &&
                    notification.metrics.axis == Axis.vertical) {
                  final offset = notification.metrics.pixels;
                  _controller.handleScroll(offset, offset - _lastOffset);
                  _lastOffset = offset;
                }
                return false;
              },
              child: ListView(
                controller: _scroll,
                padding: EdgeInsets.only(
                  bottom: LiquidDockMetrics.resolve(
                    theme: const LiquidDockTheme.light(),
                    presentation: _controller.clusterPresentation,
                    topAccessoryVisible: _topAccessory,
                  ).contentClearance,
                ),
                children: [
                  Text(
                    'Item ${selection.selectedIndex}, '
                    'trailing ${selection.trailingSelected}, '
                    'expanded ${selection.trailingExpanded}, '
                    'collapsed ${selection.scrollCollapsed}',
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      ChoiceChip(
                        label: const Text('Glass'),
                        selected: _style == LiquidDockStyle.glass,
                        onSelected: (_) =>
                            setState(() => _style = LiquidDockStyle.glass),
                      ),
                      ChoiceChip(
                        label: const Text('Plain'),
                        selected: _style == LiquidDockStyle.plain,
                        onSelected: (_) =>
                            setState(() => _style = LiquidDockStyle.plain),
                      ),
                      ChoiceChip(
                        label: const Text('Minimize'),
                        selected: _minimize == LiquidDockMinimize.onScrollDown,
                        onSelected: (_) => setState(() {
                          _minimize =
                              _minimize == LiquidDockMinimize.onScrollDown
                              ? LiquidDockMinimize.disabled
                              : LiquidDockMinimize.onScrollDown;
                        }),
                      ),
                      ChoiceChip(
                        label: const Text('Top slot'),
                        selected: _topAccessory,
                        onSelected: (_) =>
                            setState(() => _topAccessory = !_topAccessory),
                      ),
                      ActionChip(
                        label: const Text('Expand'),
                        onPressed: () => setState(_controller.expand),
                      ),
                      ActionChip(
                        label: const Text('Collapse'),
                        onPressed: () => setState(_controller.collapse),
                      ),
                    ],
                  ),
                  ...List<Widget>.generate(
                    24,
                    (index) => ListTile(title: Text('Row $index')),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: LiquidDock(
              controller: _controller,
              style: _style,
              minimize: _minimize,
              items: const [
                LiquidDockItem(label: 'Home', icon: Icon(Icons.home_outlined)),
                LiquidDockItem(
                  label: 'Library',
                  icon: Icon(Icons.library_books_outlined),
                ),
                LiquidDockItem(label: 'Create', icon: Icon(Icons.add)),
              ],
              topAccessory: _topAccessory
                  ? const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text('Top accessory'),
                    )
                  : null,
              trailing: Builder(
                builder: (context) {
                  return GestureDetector(
                    onTap: () {
                      final dock = LiquidDock.of(context);
                      if (dock.trailingSelected) {
                        dock.clearTrailing();
                      } else {
                        dock.selectTrailing();
                      }
                      setState(() {});
                    },
                    child: const Center(child: Text('Action')),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
