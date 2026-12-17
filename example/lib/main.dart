// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:liquid_dock/liquid_dock.dart';

import 'review_capture.dart';

void main() {
  runApp(const LiquidDockExampleApp());
}

/// Interactive host for the dock renderers.
///
/// The example owns the scroll view, the theme toggle, and the accessory
/// widgets. Liquid Dock owns painting, selection, and minimization.
///
/// Important labels sit in a list whose bottom inset is
/// [LiquidDockMetrics.contentClearance] from [LiquidDock.onMetrics]. The
/// colored panels are a separate layer, so they can keep scrolling under the
/// glass. That split is application layout, not dock behavior.
class LiquidDockExampleApp extends StatefulWidget {
  /// Creates the example.
  const LiquidDockExampleApp({super.key});

  @override
  State<LiquidDockExampleApp> createState() => _LiquidDockExampleAppState();
}

class _LiquidDockExampleAppState extends State<LiquidDockExampleApp> {
  final LiquidDockController _controller = LiquidDockController(itemCount: 3);
  final ScrollController _scroll = ScrollController();
  final GlobalKey _boundaryKey = GlobalKey();
  final GlobalKey _dockKey = GlobalKey();
  LiquidDockStyle _style = LiquidDockStyle.glass;
  LiquidDockMinimize _minimize = LiquidDockMinimize.onScrollDown;
  bool _dark = true;
  bool _opaque = false;
  bool _top = true;
  bool _trailing = true;
  bool _customTrailing = false;
  bool _showControls = true;
  int _count = 3;
  double _blur = 28;
  double _radius = 28;
  double _indicatorMs = 300;
  double _minimizeMs = 180;
  double _clearance = 240;
  double _lastOffset = 0;
  Size _captureSize = const Size(1280, 800);
  String _evidenceRoot = evidenceDirectory;

  static const _labels = ['Home', 'Library', 'Create', 'Search', 'Activity'];
  static const _icons = [
    Icons.home_outlined,
    Icons.library_books_outlined,
    Icons.add_circle_outline,
    Icons.search,
    Icons.bolt_outlined,
  ];
  static const _panelHeight = 140.0;
  static const _panelCount = 12;

  @override
  void initState() {
    super.initState();
    if (reviewCaptureEnabled) {
      _showControls = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _runReviewCapture();
      });
    }
  }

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

  Color get _ink => _dark ? const Color(0xFFF7F4EF) : const Color(0xFF141210);

  @override
  Widget build(BuildContext context) {
    final app = _scaffold();
    if (!reviewCaptureEnabled) {
      return app;
    }
    return ColoredBox(
      color: const Color(0xFF101214),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: _captureSize.width,
          height: _captureSize.height,
          child: RepaintBoundary(key: _boundaryKey, child: app),
        ),
      ),
    );
  }

  Widget _scaffold() {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        brightness: Brightness.light,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F1EA),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF121418),
      ),
      home: Scaffold(
        body: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 840;
            final stage = _stage();
            return Stack(
              children: [
                SafeArea(
                  bottom: false,
                  child: !_showControls
                      ? stage
                      : wide
                      ? Row(
                          children: [
                            SizedBox(width: 320, child: _controls()),
                            Expanded(child: stage),
                          ],
                        )
                      : Column(
                          children: [
                            SizedBox(height: 300, child: _controls()),
                            Expanded(child: stage),
                          ],
                        ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: LiquidDock(
                    key: _dockKey,
                    controller: _controller,
                    style: _style,
                    minimize: _minimize,
                    theme: _theme,
                    clearance: LiquidDockClearance.includeSafeInset,
                    items: _items,
                    topAccessory: _top ? _TopAccessory(color: _ink) : null,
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

  /// Colored panels scroll under the dock. Readable labels do not.
  ///
  /// [onMetrics] supplies [contentClearance]. The list's bottom inset is that
  /// value, so a label can scroll fully above the dock. The paint layer is
  /// not inset, which keeps the glass sampled against the page.
  Widget _stage() {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedBuilder(
          animation: _scroll,
          builder: (context, _) {
            final offset = _scroll.hasClients ? _scroll.offset : 0.0;
            return CustomPaint(
              painter: _PanelPainter(offset: offset, panelHeight: _panelHeight),
              child: const SizedBox.expand(),
            );
          },
        ),
        Padding(
          key: const Key('liquid-dock-example-clearance'),
          padding: EdgeInsets.only(bottom: _clearance),
          child: NotificationListener<ScrollNotification>(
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
              itemCount: _panelCount,
              itemBuilder: (context, index) {
                final lightPanel = index % _panelColors.length == 4;
                return SizedBox(
                  height: _panelHeight,
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                      child: Text(
                        'Panel $index',
                        style: TextStyle(
                          color: lightPanel
                              ? const Color(0xFF111111)
                              : const Color(0xFFF7F4EF),
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _controls() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text(
          'Liquid Dock',
          style: TextStyle(
            color: _ink,
            fontSize: 28,
            fontWeight: FontWeight.w700,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Content clearance ${_clearance.round()} px from onMetrics',
          style: TextStyle(color: _ink.withValues(alpha: 0.78), fontSize: 13),
        ),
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
        Text('Destinations: $_count', style: TextStyle(color: _ink)),
        Slider(
          min: 2,
          max: 5,
          divisions: 3,
          value: _count.toDouble(),
          label: '$_count',
          onChanged: (value) => setState(() => _count = value.round()),
        ),
        Text('Blur: ${_blur.round()}', style: TextStyle(color: _ink)),
        Slider(
          min: 0,
          max: 50,
          value: _blur,
          onChanged: (value) => setState(() => _blur = value),
        ),
        Text('Radius: ${_radius.round()}', style: TextStyle(color: _ink)),
        Slider(
          min: 12,
          max: 40,
          value: _radius,
          onChanged: (value) => setState(() => _radius = value),
        ),
        Text(
          'Indicator: ${_indicatorMs.round()} ms',
          style: TextStyle(color: _ink),
        ),
        Slider(
          min: 0,
          max: 600,
          value: _indicatorMs,
          onChanged: (value) => setState(() => _indicatorMs = value),
        ),
        Text(
          'Minimize: ${_minimizeMs.round()} ms',
          style: TextStyle(color: _ink),
        ),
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
      return _CustomAccessory(color: _ink);
    }
    return _TrailingAccessory(
      expanded: _controller.trailingExpanded,
      color: _ink,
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

  Future<void> _applyScene(ReviewScene scene) async {
    setState(() {
      _captureSize = scene.size;
      _style = scene.style;
      _dark = scene.dark;
      _opaque = scene.opaque;
      _top = scene.top;
      _trailing = scene.trailing;
      _customTrailing = false;
      _showControls = scene.showControls;
      _count = scene.count;
      _minimize = scene.minimize;
      _blur = 28;
      _radius = 28;
      _indicatorMs = 300;
      _minimizeMs = 180;
    });
    _controller.setMinimize(scene.minimize);
    _controller.bindItemCount(scene.count);
    _controller.selectItem(0);
    if (scene.trailingExpanded) {
      _controller.selectTrailing(expanded: true);
    } else {
      _controller.clearTrailing();
    }
    if (scene.collapsed) {
      _controller.collapse();
    } else {
      _controller.expand();
    }
    if (_scroll.hasClients) {
      _scroll.jumpTo(0);
      _lastOffset = 0;
    }
    await _settle(const Duration(milliseconds: 500));
  }

  Future<void> _settle(Duration duration) async {
    final stopwatch = Stopwatch()..start();
    while (stopwatch.elapsed < duration) {
      await WidgetsBinding.instance.endOfFrame;
      await Future<void>.delayed(const Duration(milliseconds: 16));
    }
  }

  Future<void> _grab(String relativePath) async {
    await WidgetsBinding.instance.endOfFrame;
    final boundary =
        _boundaryKey.currentContext!.findRenderObject()
            as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1);
    await saveReviewPng(image, '$_evidenceRoot/$relativePath');
  }

  Future<void> _record(
    String name,
    Future<void> Function() action, {
    required Duration length,
  }) async {
    final pending = action();
    final stopwatch = Stopwatch()..start();
    var index = 0;
    while (stopwatch.elapsed < length) {
      await WidgetsBinding.instance.endOfFrame;
      await _grab('frames/$name/${index.toString().padLeft(3, '0')}.png');
      index += 1;
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    await pending;
  }

  Future<void> _tapCompactCluster() async {
    final box = _dockKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) {
      _controller.expand();
      return;
    }
    final position = box.localToGlobal(const Offset(32, 24));
    final binding = WidgetsBinding.instance;
    binding.handlePointerEvent(
      PointerDownEvent(pointer: 1, position: position),
    );
    await Future<void>.delayed(const Duration(milliseconds: 40));
    binding.handlePointerEvent(PointerUpEvent(pointer: 1, position: position));
  }

  Future<void> _runReviewCapture() async {
    if (evidenceDirectory.isEmpty) {
      await endReviewCapture(1);
      return;
    }
    try {
      _evidenceRoot = reviewOutputDirectory(evidenceDirectory);
      debugPrint('LD-003 evidence $_evidenceRoot');
      await _settle(const Duration(milliseconds: 400));
      for (final scene in reviewScenes) {
        debugPrint('LD-003 capture ${scene.fileName}');
        await _applyScene(scene);
        await _grab(scene.fileName);
      }
      debugPrint('LD-003 capture animations');
      await _recordAnimations();
      await endReviewCapture(0);
    } catch (error, stack) {
      debugPrint('LD-003 capture failed: $error\n$stack');
      await endReviewCapture(1);
    }
  }

  Future<void> _recordAnimations() async {
    const stage = Size(1280, 800);

    await _applyScene(
      const ReviewScene(fileName: 'unused', title: '', detail: '', size: stage),
    );
    setState(() => _indicatorMs = 480);
    await _record('selection', () async {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      _controller.selectItem(1);
      await Future<void>.delayed(const Duration(milliseconds: 700));
      _controller.selectItem(2);
    }, length: const Duration(milliseconds: 2200));

    await _applyScene(
      const ReviewScene(fileName: 'unused', title: '', detail: '', size: stage),
    );
    setState(() => _minimizeMs = 480);
    await _settle(const Duration(milliseconds: 1000));
    await _record('scroll-minimize', () async {
      await _scroll.animateTo(
        280,
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeInOut,
      );
    }, length: const Duration(milliseconds: 1600));

    await _applyScene(
      const ReviewScene(
        fileName: 'unused',
        title: '',
        detail: '',
        size: stage,
        collapsed: true,
      ),
    );
    setState(() => _minimizeMs = 480);
    await _record('expand', () async {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      _controller.expand();
    }, length: const Duration(milliseconds: 1200));

    await _applyScene(
      const ReviewScene(
        fileName: 'unused',
        title: '',
        detail: '',
        size: stage,
        collapsed: true,
      ),
    );
    setState(() => _minimizeMs = 480);
    await _record('tap-expand', () async {
      await Future<void>.delayed(const Duration(milliseconds: 160));
      await _tapCompactCluster();
    }, length: const Duration(milliseconds: 1400));

    await _applyScene(
      const ReviewScene(
        fileName: 'unused',
        title: '',
        detail: '',
        size: stage,
        top: true,
        trailing: true,
      ),
    );
    setState(() => _minimizeMs = 480);
    await _record('style-switch', () async {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      setState(() => _style = LiquidDockStyle.plain);
    }, length: const Duration(milliseconds: 1200));

    await _applyScene(
      const ReviewScene(
        fileName: 'unused',
        title: '',
        detail: '',
        size: stage,
        trailing: true,
      ),
    );
    setState(() => _minimizeMs = 480);
    await _record('trailing-expand', () async {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      _controller.selectTrailing(expanded: true);
      setState(() {});
    }, length: const Duration(milliseconds: 1400));

    await _applyScene(
      const ReviewScene(
        fileName: 'unused',
        title: '',
        detail: '',
        size: stage,
        top: true,
      ),
    );
    setState(() => _minimizeMs = 480);
    await _record('top-reposition', () async {
      await Future<void>.delayed(const Duration(milliseconds: 120));
      _controller.collapse();
    }, length: const Duration(milliseconds: 1400));

    await _applyScene(
      const ReviewScene(
        fileName: 'unused',
        title: '',
        detail: '',
        size: stage,
        minimize: LiquidDockMinimize.disabled,
      ),
    );
    await _settle(const Duration(milliseconds: 200));
    await _record('minimize-disabled', () async {
      await _scroll.animateTo(
        320,
        duration: const Duration(milliseconds: 1000),
        curve: Curves.linear,
      );
    }, length: const Duration(milliseconds: 1600));
  }
}

const _panelColors = <Color>[
  Color(0xFF1B3A4B),
  Color(0xFFC45C26),
  Color(0xFF2F6B4F),
  Color(0xFF6B3FA0),
  Color(0xFFD8C3A5),
  Color(0xFF123C69),
];

class _PanelPainter extends CustomPainter {
  const _PanelPainter({required this.offset, required this.panelHeight});

  final double offset;
  final double panelHeight;

  @override
  void paint(Canvas canvas, Size size) {
    final first = offset <= 0 ? 0 : (offset / panelHeight).floor();
    for (var index = first; index < first + 16; index++) {
      final top = index * panelHeight - offset;
      canvas.drawRect(
        Rect.fromLTWH(0, top, size.width, panelHeight),
        Paint()..color = _panelColors[index % _panelColors.length],
      );
    }
  }

  @override
  bool shouldRepaint(_PanelPainter oldDelegate) {
    return oldDelegate.offset != offset ||
        oldDelegate.panelHeight != panelHeight;
  }
}

class _TopAccessory extends StatelessWidget {
  const _TopAccessory({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text('Top accessory', style: TextStyle(color: color)),
      ),
    );
  }
}

class _CustomAccessory extends StatelessWidget {
  const _CustomAccessory({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('Custom', style: TextStyle(color: color)),
    );
  }
}

class _TrailingAccessory extends StatelessWidget {
  const _TrailingAccessory({
    required this.expanded,
    required this.color,
    required this.onPressed,
  });

  final bool expanded;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onPressed,
      child: Center(
        child: Text(
          expanded ? 'Expanded accessory' : 'Action',
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
