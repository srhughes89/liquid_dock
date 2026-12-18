// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:liquid_dock/liquid_dock.dart';

import 'build_info.dart';
import 'experiences.dart';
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
  bool _search = true;
  bool _hideOnKeyboard = false;
  bool _showIndicator = false;
  DockExperience _experience = DockExperience.media;
  AccessoryKind _accessory = AccessoryKind.media;
  bool _playing = false;
  bool _missionPaused = false;
  double _missionProgress = 0.62;
  String? _notice;
  double _compactGap = 8;
  double _opacity = 0;
  final TextEditingController _searchText = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  bool _showControls = true;
  bool _reference = false;
  bool _libraryContent = false;
  bool _centerDock = true;
  int _count = 3;
  double _maxWidth = 0;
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
    _searchFocus.addListener(() {
      if (mounted) {
        setState(() {});
      }
    });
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
    _searchText.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  LiquidDockTheme get _theme {
    final base = _reference
        ? const LiquidDockTheme.referenceDark()
        : _dark
        ? const LiquidDockTheme.dark()
        : const LiquidDockTheme.light();
    final plain = _style == LiquidDockStyle.plain;
    return base.copyWith(
      opaque: _opaque || plain,
      fillOpacity: _opaque || plain
          ? 1
          : (_opacity <= 0 ? base.fillOpacity : _opacity),
      compactIndicator: _showIndicator
          ? LiquidDockCompactIndicator.visible
          : LiquidDockCompactIndicator.hidden,
      compactGap: _compactGap,
      blurSigma: _opaque || plain ? 0 : _blur,
      trailingBlurSigma: _opaque || plain ? 0 : _blur * 0.7,
      topAccessoryBlurSigma: _opaque || plain ? 0 : _blur,
      radius: plain ? 0 : _radius,
      horizontalMargin: plain ? 0 : base.horizontalMargin,
      bottomGap: plain ? 0 : base.bottomGap,
      maxWidth: _maxWidth <= 0 ? null : _maxWidth,
      dockAlignment: _centerDock
          ? Alignment.bottomCenter
          : Alignment.bottomLeft,
      indicatorDuration: Duration(milliseconds: _indicatorMs.round()),
      minimizeDuration: Duration(milliseconds: _minimizeMs.round()),
    );
  }

  List<String> get _experienceLabels {
    return switch (_experience) {
      DockExperience.media => const [
        'Home',
        'Library',
        'Radio',
        'Saved',
        'Activity',
      ],
      DockExperience.game => const [
        'Shelf',
        'Table',
        'Friends',
        'Rules',
        'Activity',
      ],
      DockExperience.mission => const [
        'Inbox',
        'Projects',
        'Archive',
        'Notes',
        'Activity',
      ],
      DockExperience.lab => _labels,
    };
  }

  List<LiquidDockItem> get _items {
    final labels = _experienceLabels;
    return [
      for (var index = 0; index < _count; index++)
        LiquidDockItem(
          label: labels[index],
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
        resizeToAvoidBottomInset: false,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 840;
            final stage = _stage(context);
            return SafeArea(
              bottom: false,
              child: !_showControls
                  ? stage
                  : wide
                  ? Row(
                      children: [
                        SizedBox(width: 320, child: _controls(context)),
                        Expanded(child: stage),
                      ],
                    )
                  : Column(
                      children: [
                        SizedBox(height: 300, child: _controls(context)),
                        Expanded(child: stage),
                      ],
                    ),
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
  Widget _stage(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_experience == DockExperience.lab)
          _libraryContent ? _libraryList() : _panelList()
        else
          ExperiencePage(
            experience: _experience,
            query: _searchText.text,
            scroll: _scroll,
            clearance: _clearance,
            ink: _ink,
            notice: _notice,
            onScroll: (offset, delta) {
              _controller.handleScroll(offset, delta);
              _lastOffset = offset;
            },
          ),
        if (!_showControls)
          Positioned(
            top: 12,
            right: 12,
            child: TextButton(
              onPressed: () => setState(() => _showControls = true),
              child: const Text('Controls'),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          bottom: keyboard,
          child: LiquidDock(
            key: _dockKey,
            controller: _controller,
            style: _style,
            minimize: _minimize,
            theme: _theme,
            clearance: LiquidDockClearance.includeSafeInset,
            items: _items,
            topAccessory: _topAccessory(context),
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
  }

  Widget _panelList() {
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

  Widget _libraryList() {
    const cards = [
      ('Evening session', 'Placeholder program · Studio recording'),
      ('North hall', 'Live gathering · 42 minutes'),
      ('Field notes', 'Interview · West corridor'),
      ('Morning reading', 'Spoken word · 18 minutes'),
      ('Workshop', 'Ensemble practice · Room 3'),
      ('Archive reel', 'Transferred tape · 1964'),
    ];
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
      child: ListView.separated(
        controller: _scroll,
        padding: EdgeInsets.fromLTRB(16, 16, 16, _clearance),
        itemCount: cards.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final card = cards[index];
          return DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                colors: [
                  _panelColors[index % _panelColors.length],
                  _panelColors[(index + 2) % _panelColors.length],
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    card.$1,
                    style: const TextStyle(
                      color: Color(0xFFF7F4EF),
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    card.$2,
                    style: const TextStyle(
                      color: Color(0xE6F7F4EF),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _controls(BuildContext context) {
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
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => const PlaygroundBuildScreen(),
                ),
              );
            },
            child: const Text('Build info'),
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Lab'),
              selected: _experience == DockExperience.lab,
              onSelected: (_) => _selectExperience(DockExperience.lab),
            ),
            ChoiceChip(
              label: const Text('Media'),
              selected: _experience == DockExperience.media,
              onSelected: (_) => _selectExperience(DockExperience.media),
            ),
            ChoiceChip(
              label: const Text('Game'),
              selected: _experience == DockExperience.game,
              onSelected: (_) => _selectExperience(DockExperience.game),
            ),
            ChoiceChip(
              label: const Text('Mission'),
              selected: _experience == DockExperience.mission,
              onSelected: (_) => _selectExperience(DockExperience.mission),
            ),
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
              label: const Text('Reference'),
              selected: _reference,
              onSelected: (_) => setState(() => _reference = !_reference),
            ),
            ChoiceChip(
              label: const Text('Library'),
              selected: _libraryContent,
              onSelected: (_) =>
                  setState(() => _libraryContent = !_libraryContent),
            ),
            ChoiceChip(
              label: const Text('Center'),
              selected: _centerDock,
              onSelected: (_) => setState(() => _centerDock = !_centerDock),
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
              label: const Text('Search'),
              selected: _search,
              onSelected: (_) => setState(() => _search = !_search),
            ),
            ChoiceChip(
              label: const Text('Indicator'),
              selected: _showIndicator,
              onSelected: (_) =>
                  setState(() => _showIndicator = !_showIndicator),
            ),
            ChoiceChip(
              label: const Text('Keyboard hides accessory'),
              selected: _hideOnKeyboard,
              onSelected: (_) =>
                  setState(() => _hideOnKeyboard = !_hideOnKeyboard),
            ),
            ChoiceChip(
              label: const Text('Custom'),
              selected: _customTrailing,
              onSelected: (_) =>
                  setState(() => _customTrailing = !_customTrailing),
            ),
            for (final kind in AccessoryKind.values)
              ChoiceChip(
                label: Text(_accessoryLabel(kind)),
                selected: _accessory == kind,
                onSelected: (_) => setState(() {
                  _accessory = kind;
                  _top = true;
                }),
              ),
            ActionChip(
              label: const Text('Expand'),
              onPressed: () => setState(_controller.expand),
            ),
            ActionChip(
              label: const Text('Collapse'),
              onPressed: () => setState(_controller.collapse),
            ),
            ActionChip(
              label: Text(_playing ? 'Pause playback' : 'Play'),
              onPressed: () => setState(() => _playing = !_playing),
            ),
            ActionChip(
              label: const Text('Advance mission'),
              onPressed: () => setState(() {
                _missionProgress = (_missionProgress + 0.1).clamp(0, 1);
              }),
            ),
            ActionChip(
              label: const Text('Hide controls'),
              onPressed: () => setState(() => _showControls = false),
            ),
          ],
        ),
        Text(
          _maxWidth <= 0
              ? 'Dock width: full'
              : 'Dock width: ${_maxWidth.round()}',
          style: TextStyle(color: _ink),
        ),
        Slider(
          min: 0,
          max: 640,
          value: _maxWidth,
          onChanged: (value) => setState(() => _maxWidth = value),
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
          'Glass opacity: ${_opacity <= 0 ? 'theme' : _opacity.toStringAsFixed(2)}',
          style: TextStyle(color: _ink),
        ),
        Slider(
          min: 0,
          max: 1,
          value: _opacity,
          onChanged: (value) => setState(() => _opacity = value),
        ),
        Text(
          'Accessory gap: ${_compactGap.round()}',
          style: TextStyle(color: _ink),
        ),
        Slider(
          min: 0,
          max: 28,
          value: _compactGap,
          onChanged: (value) => setState(() => _compactGap = value),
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

  void _selectExperience(DockExperience experience) {
    setState(() {
      _experience = experience;
      _notice = null;
      _searchText.clear();
      if (experience == DockExperience.lab) {
        return;
      }
      _top = true;
      _trailing = true;
      _search = true;
      _accessory = switch (experience) {
        DockExperience.media => AccessoryKind.media,
        DockExperience.game => AccessoryKind.game,
        DockExperience.mission => AccessoryKind.mission,
        DockExperience.lab => _accessory,
      };
    });
    _lastOffset = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.jumpTo(0);
      }
    });
  }

  String _accessoryLabel(AccessoryKind kind) {
    return switch (kind) {
      AccessoryKind.media => 'Now playing',
      AccessoryKind.game => 'Active game',
      AccessoryKind.mission => 'Active mission',
      AccessoryKind.custom => 'Custom pill',
      AccessoryKind.bare => 'Bare widget',
    };
  }

  Widget? _topAccessory(BuildContext context) {
    if (!_top) {
      return null;
    }
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    if (_hideOnKeyboard && keyboard && _searchFocus.hasFocus) {
      return null;
    }
    return switch (_accessory) {
      AccessoryKind.media => MediaAccessory(
        playing: _playing,
        ink: _ink,
        onPlayPause: () => setState(() => _playing = !_playing),
      ),
      AccessoryKind.game => GameAccessory(ink: _ink, onResume: () {}),
      AccessoryKind.mission => MissionAccessory(
        progress: _missionProgress,
        paused: _missionPaused,
        ink: _ink,
        onOpen: () => setState(() => _notice = 'Opened North pier survey'),
        onPause: () => setState(() {
          _missionPaused = !_missionPaused;
          if (!_missionPaused) {
            _missionProgress = (_missionProgress + 0.1).clamp(0, 1);
          }
        }),
      ),
      AccessoryKind.custom => CustomPillAccessory(ink: _ink),
      AccessoryKind.bare => _CustomAccessory(color: _ink),
    };
  }

  Widget _trailingChild() {
    final useSearch = _search || _experience != DockExperience.lab;
    if (useSearch && !_customTrailing) {
      return LiquidSearchPill(
        textController: _searchText,
        focusNode: _searchFocus,
        foregroundColor: _ink,
        hint: switch (_experience) {
          DockExperience.media => 'Find a recording',
          DockExperience.game => 'Find a game',
          DockExperience.mission => 'Find a mission',
          DockExperience.lab => 'Search',
        },
        onChanged: (_) => setState(() {}),
        onSubmitted: (_) => _searchFocus.unfocus(),
      );
    }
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
      _search = false;
      _hideOnKeyboard = false;
      _showIndicator = false;
      _experience = scene.experience;
      _accessory = scene.accessory;
      _search = scene.search;
      _playing = false;
      _missionPaused = false;
      _compactGap = 8;
      _opacity = 0;
      _showControls = scene.showControls;
      _count = scene.count;
      _minimize = scene.minimize;
      _reference = scene.reference;
      _libraryContent = scene.libraryContent;
      _maxWidth = scene.maxWidth;
      _centerDock = true;
      _blur = 28;
      _radius = 28;
      _indicatorMs = 300;
      _minimizeMs = 180;
    });
    _controller.setMinimize(scene.minimize);
    _controller.bindItemCount(scene.count);
    _controller.selectItem(0);
    _searchText.clear();
    if (scene.trailingExpanded) {
      _controller.selectTrailing(expanded: true);
      if (scene.search) {
        _searchFocus.requestFocus();
      }
    } else {
      _controller.clearTrailing();
      _searchFocus.unfocus();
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
    if (scene.scrollOffset > 0) {
      await _settle(const Duration(milliseconds: 200));
      if (_scroll.hasClients) {
        final maxExtent = _scroll.position.maxScrollExtent;
        final target = scene.scrollOffset.clamp(0, maxExtent).toDouble();
        _scroll.jumpTo(target);
        _lastOffset = target;
      }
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
      debugPrint('LD-004 evidence $_evidenceRoot');
      await _settle(const Duration(milliseconds: 400));
      for (final scene in reviewScenes) {
        debugPrint('LD-004 capture ${scene.fileName}');
        await _applyScene(scene);
        await _grab(scene.fileName);
      }
      debugPrint('LD-004 capture animations');
      await _recordAnimations();
      await endReviewCapture(0);
    } catch (error, stack) {
      debugPrint('LD-004 capture failed: $error\n$stack');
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
        trailing: true,
        reference: true,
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
        top: true,
        trailing: true,
        reference: true,
      ),
    );
    setState(() => _minimizeMs = 360);
    await _record('rapid-interrupt', () async {
      await Future<void>.delayed(const Duration(milliseconds: 80));
      _controller.collapse();
      await Future<void>.delayed(const Duration(milliseconds: 140));
      _controller.expand();
      await Future<void>.delayed(const Duration(milliseconds: 140));
      _controller.selectTrailing(expanded: true);
      setState(() {});
      await Future<void>.delayed(const Duration(milliseconds: 140));
      _controller.clearTrailing();
      _controller.collapse();
    }, length: const Duration(milliseconds: 1600));

    await _applyScene(
      const ReviewScene(
        fileName: 'unused',
        title: '',
        detail: '',
        size: stage,
        experience: DockExperience.media,
        accessory: AccessoryKind.media,
        search: true,
        top: true,
        trailing: true,
      ),
    );
    setState(() => _minimizeMs = 480);
    await _record('media-minimize', () async {
      await Future<void>.delayed(const Duration(milliseconds: 160));
      _controller.collapse();
      await Future<void>.delayed(const Duration(milliseconds: 900));
      _controller.expand();
    }, length: const Duration(milliseconds: 2000));

    await _applyScene(
      const ReviewScene(
        fileName: 'unused',
        title: '',
        detail: '',
        size: Size(390, 844),
        experience: DockExperience.media,
        accessory: AccessoryKind.media,
        search: true,
        top: true,
        trailing: true,
      ),
    );
    await _record('catalog-scroll', () async {
      await _scroll.animateTo(
        520,
        duration: const Duration(milliseconds: 1400),
        curve: Curves.easeInOut,
      );
    }, length: const Duration(milliseconds: 1800));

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
        child: expanded
            ? Text(
                'Search',
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              )
            : Icon(Icons.search, color: color),
      ),
    );
  }
}
