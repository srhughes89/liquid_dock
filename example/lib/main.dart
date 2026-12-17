// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:liquid_dock/liquid_dock.dart';

void main() {
  runApp(const LiquidDockExampleApp());
}

/// Interactive host for the dock renderers.
///
/// The example owns the scroll view, the theme toggle, and the accessory
/// widgets. Liquid Dock owns painting, selection, and minimization.
class LiquidDockExampleApp extends StatefulWidget {
  /// Creates the example.
  const LiquidDockExampleApp({super.key});

  @override
  State<LiquidDockExampleApp> createState() => _LiquidDockExampleAppState();
}

class _LiquidDockExampleAppState extends State<LiquidDockExampleApp> {
  final LiquidDockController _controller = LiquidDockController(itemCount: 3);
  final ScrollController _scroll = ScrollController();
  LiquidDockStyle _style = LiquidDockStyle.glass;
  LiquidDockMinimize _minimize = LiquidDockMinimize.onScrollDown;
  bool _dark = true;
  bool _opaque = false;
  bool _top = true;
  bool _trailing = true;
  bool _customTrailing = false;
  int _count = 3;
  double _blur = 28;
  double _radius = 28;
  double _indicatorMs = 300;
  double _minimizeMs = 180;
  double _clearance = 240;
  double _lastOffset = 0;

  static const _labels = ['Home', 'Library', 'Create', 'Search', 'Activity'];
  static const _icons = [
    Icons.home_outlined,
    Icons.library_books_outlined,
    Icons.add_circle_outline,
    Icons.search,
    Icons.bolt_outlined,
  ];

  @override
  void dispose() {
    _controller.dispose();
    _scroll.dispose();
    super.dispose();
  }

  LiquidDockTheme get _theme {
    final base = _dark
        ? const LiquidDockTheme.dark()
        : const LiquidDockTheme.light();
    return base.copyWith(
      opaque: _opaque,
      fillOpacity: _opaque ? 1 : base.fillOpacity,
      blurSigma: _opaque ? 0 : _blur,
      trailingBlurSigma: _opaque ? 0 : _blur * 0.7,
      topAccessoryBlurSigma: _opaque ? 0 : _blur,
      radius: _radius,
      indicatorDuration: Duration(milliseconds: _indicatorMs.round()),
      minimizeDuration: Duration(milliseconds: _minimizeMs.round()),
    );
  }

  List<LiquidDockItem> get _items {
    return [
      for (var index = 0; index < _count; index++)
        LiquidDockItem(
          label: _labels[index],
          icon: Icon(_icons[index]),
          selectedIcon: Icon(_icons[index]),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(brightness: Brightness.light, useMaterial3: true),
      darkTheme: ThemeData(brightness: Brightness.dark, useMaterial3: true),
      home: Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 840;
            return Stack(
              children: [
                SafeArea(
                  bottom: false,
                  child: wide
                      ? Row(
                          children: [
                            SizedBox(width: 320, child: _controls()),
                            Expanded(child: _stage()),
                          ],
                        )
                      : Column(
                          children: [
                            SizedBox(height: 280, child: _controls()),
                            Expanded(child: _stage()),
                          ],
                        ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: LiquidDock(
                    controller: _controller,
                    style: _style,
                    minimize: _minimize,
                    theme: _theme,
                    clearance: LiquidDockClearance.includeSafeInset,
                    items: _items,
                    topAccessory: _top ? const _TopAccessory() : null,
                    trailing: _trailing ? _trailingChild() : null,
                    onMetrics: (metrics) {
                      if (metrics.contentClearance != _clearance) {
                        setState(() => _clearance = metrics.contentClearance);
                      }
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _stage() {
    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (notification is ScrollUpdateNotification &&
            notification.metrics.axis == Axis.vertical) {
          final offset = notification.metrics.pixels;
          _controller.handleScroll(offset, offset - _lastOffset);
          _lastOffset = offset;
        }
        return false;
      },
      child: ListView.builder(
        controller: _scroll,
        padding: EdgeInsets.only(bottom: _clearance),
        itemCount: 12,
        itemBuilder: (context, index) {
          const colors = [
            Color(0xFF1B3A4B),
            Color(0xFFC45C26),
            Color(0xFF2F6B4F),
            Color(0xFF6B3FA0),
            Color(0xFFD8C3A5),
            Color(0xFF123C69),
          ];
          return Container(
            height: 140,
            color: colors[index % colors.length],
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.all(20),
            child: Text(
              'Panel $index',
              style: TextStyle(
                color: index % colors.length == 4
                    ? const Color(0xFF111111)
                    : const Color(0xFFF7F4EF),
                fontSize: 22,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _controls() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
      children: [
        Text('Liquid Dock', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Glass'),
              selected: _style == LiquidDockStyle.glass,
              onSelected: (_) => setState(() => _style = LiquidDockStyle.glass),
            ),
            ChoiceChip(
              label: const Text('Plain'),
              selected: _style == LiquidDockStyle.plain,
              onSelected: (_) => setState(() => _style = LiquidDockStyle.plain),
            ),
            ChoiceChip(
              label: const Text('Minimize'),
              selected: _minimize == LiquidDockMinimize.onScrollDown,
              onSelected: (_) => setState(() {
                _minimize = _minimize == LiquidDockMinimize.onScrollDown
                    ? LiquidDockMinimize.disabled
                    : LiquidDockMinimize.onScrollDown;
              }),
            ),
            ChoiceChip(
              label: const Text('Dark'),
              selected: _dark,
              onSelected: (_) => setState(() => _dark = !_dark),
            ),
            ChoiceChip(
              label: const Text('Opaque'),
              selected: _opaque,
              onSelected: (_) => setState(() => _opaque = !_opaque),
            ),
            ChoiceChip(
              label: const Text('Top'),
              selected: _top,
              onSelected: (_) => setState(() => _top = !_top),
            ),
            ChoiceChip(
              label: const Text('Trailing'),
              selected: _trailing,
              onSelected: (_) => setState(() => _trailing = !_trailing),
            ),
            ChoiceChip(
              label: const Text('Custom'),
              selected: _customTrailing,
              onSelected: (_) =>
                  setState(() => _customTrailing = !_customTrailing),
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
        Text('Destinations: $_count'),
        Slider(
          min: 2,
          max: 5,
          divisions: 3,
          value: _count.toDouble(),
          label: '$_count',
          onChanged: (value) => setState(() => _count = value.round()),
        ),
        Text('Blur: ${_blur.round()}'),
        Slider(
          min: 0,
          max: 50,
          value: _blur,
          onChanged: (value) => setState(() => _blur = value),
        ),
        Text('Radius: ${_radius.round()}'),
        Slider(
          min: 12,
          max: 40,
          value: _radius,
          onChanged: (value) => setState(() => _radius = value),
        ),
        Text('Indicator: ${_indicatorMs.round()} ms'),
        Slider(
          min: 0,
          max: 600,
          value: _indicatorMs,
          onChanged: (value) => setState(() => _indicatorMs = value),
        ),
        Text('Minimize: ${_minimizeMs.round()} ms'),
        Slider(
          min: 0,
          max: 400,
          value: _minimizeMs,
          onChanged: (value) => setState(() => _minimizeMs = value),
        ),
      ],
    );
  }

  Widget _trailingChild() {
    if (_customTrailing) {
      return const _CustomAccessory();
    }
    return _TrailingAccessory(
      expanded: _controller.trailingExpanded,
      onPressed: () {
        if (_controller.trailingExpanded) {
          _controller.clearTrailing();
        } else if (_controller.trailingSelected) {
          _controller.setTrailingExpanded(true);
        } else {
          _controller.selectTrailing();
        }
        setState(() {});
      },
    );
  }
}

class _TopAccessory extends StatelessWidget {
  const _TopAccessory();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text('Top accessory'),
      ),
    );
  }
}

class _CustomAccessory extends StatelessWidget {
  const _CustomAccessory();

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Custom'));
  }
}

class _TrailingAccessory extends StatelessWidget {
  const _TrailingAccessory({required this.expanded, required this.onPressed});

  final bool expanded;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Center(child: Text(expanded ? 'Expanded accessory' : 'Action')),
    );
  }
}
