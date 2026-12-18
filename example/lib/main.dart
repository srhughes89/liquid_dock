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
  bool _hideOnKeyboard = true;
  bool _autofocusSearch = true;
  bool _hidePreviousOnKeyboard = true;
  bool _showIndicator = true;
  bool _liquidSearchTrailing = true;
  DockExperience _experience = DockExperience.media;
  AccessoryKind _accessory = AccessoryKind.media;
  bool _playing = false;
  bool _artworkAdaptive = true;
  bool _addAction = true;
  bool _rewindAction = true;
  bool _tightCorners = false;
  bool _largeActions = false;
  bool _customDismiss = false;
  int _track = 0;
  int _positionSeconds = 135;
  final Set<String> _saved = <String>{};
  final ValueNotifier<int> _demoRevision = ValueNotifier<int>(0);
  String _pageId = 'home';
  String _returnId = 'home';
  final Map<String, double> _scrollOffsets = {};
  bool _missionPaused = false;
  double _missionProgress = 0.62;
  bool _missionCircular = true;
  bool _missionFleet = false;
  bool _gameLive = false;
  bool _cartOwnSurface = false;
  int _cartCount = 3;
  String? _notice;
  double _compactGap = 8;
  double _opacity = 0;
  final TextEditingController _searchText = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  final FocusNode _pageSearchFocus = FocusNode();
  bool _showControls = true;
  bool _settingsOpen = false;
  bool _reference = false;
  bool _libraryContent = false;
  int _align = 1;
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
    _pageSearchFocus.dispose();
    _demoRevision.dispose();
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
      dockAlignment: switch (_align) {
        0 => Alignment.bottomLeft,
        2 => Alignment.bottomRight,
        _ => Alignment.bottomCenter,
      },
      indicatorDuration: Duration(milliseconds: _indicatorMs.round()),
      minimizeDuration: Duration(milliseconds: _minimizeMs.round()),
    );
  }

  bool get _searchInRow {
    if (_experience == DockExperience.lab) {
      return false;
    }
    if (_style == LiquidDockStyle.plain) {
      return _search;
    }
    return _search && !_liquidSearchTrailing;
  }

  bool get _usesTrailingSearch {
    if (_customTrailing) {
      return false;
    }
    if (_experience == DockExperience.lab) {
      return _trailing && _search;
    }
    return _trailing &&
        _search &&
        _style != LiquidDockStyle.plain &&
        _liquidSearchTrailing;
  }

  String? _logicalId() {
    if (_experience == DockExperience.lab) {
      return null;
    }
    if (_usesTrailingSearch && _controller.trailingSelected) {
      return 'search';
    }
    final items = _items;
    if (items.isEmpty) {
      return null;
    }
    final index = _controller.selectedIndex.clamp(0, items.length - 1);
    return items[index].id as String?;
  }

  void _activate(String id) {
    if (_experience == DockExperience.lab) {
      return;
    }
    final items = _items;
    final index = items.indexWhere((item) => item.id == id);
    if (index >= 0) {
      _controller.bindItemCount(items.length);
      _controller.selectItem(index);
      return;
    }
    if (id == 'search' && _usesTrailingSearch) {
      final fallback = items.indexWhere((item) => item.id == _returnId);
      _controller.retainIndex(
        fallback >= 0 ? fallback : 0,
        itemCount: items.length,
      );
      _controller.selectTrailing(expanded: true);
    }
  }

  void _syncPage() {
    if (_experience == DockExperience.lab) {
      return;
    }
    final id = _logicalId();
    if (id == null || id == _pageId) {
      return;
    }
    if (_scroll.hasClients) {
      _scrollOffsets[_pageId] = _scroll.offset;
    }
    if (id == 'search' && _pageId != 'search') {
      _returnId = _pageId;
    }
    _pageId = id;
    if (id == 'search' && _searchInRow && _autofocusSearch) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _pageSearchFocus.requestFocus();
        }
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) {
        return;
      }
      final max = _scroll.position.maxScrollExtent;
      final target = (_scrollOffsets[id] ?? 0).clamp(0, max).toDouble();
      _scroll.jumpTo(target);
    });
  }

  void _leaveSearch() {
    _searchText.clear();
    _searchFocus.unfocus();
    _pageSearchFocus.unfocus();
    final target = _returnId == 'search' ? 'home' : _returnId;
    _activate(target);
    setState(_syncPage);
  }

  List<_Destination> get _destinations {
    _Destination item(
      String id,
      String label,
      IconData icon,
      IconData selected,
    ) {
      return _Destination(id, label, icon, selected);
    }

    final search = item('search', 'Search', Icons.search, Icons.search);
    final includeSearch = _search;
    return switch (_experience) {
      DockExperience.media => _ordered(
        home: item('home', 'Home', Icons.home_outlined, Icons.home),
        second: item(
          'library',
          'Library',
          Icons.library_music_outlined,
          Icons.library_music,
        ),
        third: item('radio', 'Radio', Icons.radio_outlined, Icons.radio),
        search: includeSearch ? search : null,
      ),
      DockExperience.game => _ordered(
        home: item('home', 'Shelf', Icons.grid_view_outlined, Icons.grid_view),
        second: item(
          'table',
          'Table',
          Icons.table_restaurant_outlined,
          Icons.table_restaurant,
        ),
        third: item('friends', 'Friends', Icons.group_outlined, Icons.group),
        search: includeSearch ? search : null,
      ),
      DockExperience.mission => _ordered(
        home: item('home', 'Inbox', Icons.inbox_outlined, Icons.inbox),
        second: item(
          'projects',
          'Projects',
          Icons.folder_outlined,
          Icons.folder,
        ),
        third: item(
          'archive',
          'Archive',
          Icons.inventory_2_outlined,
          Icons.inventory_2,
        ),
        search: includeSearch ? search : null,
      ),
      DockExperience.lab => const <_Destination>[],
    };
  }

  List<_Destination> _ordered({
    required _Destination home,
    required _Destination second,
    required _Destination third,
    required _Destination? search,
  }) {
    if (_style == LiquidDockStyle.plain) {
      return [home, ?search, second, third];
    }
    if (_liquidSearchTrailing || search == null) {
      return [home, second, third];
    }
    return [home, second, search, third];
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
    if (_experience != DockExperience.lab) {
      return [
        for (final destination in _destinations)
          LiquidDockItem(
            id: destination.id,
            label: destination.label,
            icon: Icon(destination.icon),
            selectedIcon: Icon(destination.selectedIcon),
          ),
      ];
    }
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
      home: PopScope(
        canPop: _experience == DockExperience.lab || _logicalId() != 'search',
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            _leaveSearch();
          }
        },
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          body: LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 840;
              final stage = _stage(context);
              return SafeArea(
                bottom: false,
                child: Stack(
                  children: [
                    Column(
                      children: [
                        if (_showControls) _header(context),
                        Expanded(child: stage),
                      ],
                    ),
                    if (_settingsOpen)
                      Positioned(
                        top: 0,
                        bottom: 0,
                        right: 0,
                        width: wide ? 420 : constraints.maxWidth,
                        child: ColoredBox(
                          color: Theme.of(context).colorScheme.surface,
                          child: _controls(context),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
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
          Column(
            children: [
              _labActions(),
              Expanded(child: _libraryContent ? _libraryList() : _panelList()),
            ],
          )
        else
          ExperiencePage(
            experience: _experience,
            destination: _pageId,
            savedTitles: _saved,
            query: _searchText.text,
            showQueryField: _pageId == 'search' && _searchInRow,
            queryController: _searchText,
            queryFocus: _pageSearchFocus,
            scroll: _scroll,
            clearance: _clearance,
            ink: _ink,
            notice: _notice,
            actions: _experienceActions(),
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
            hideClusterWhenKeyboardOpen: _hidePreviousOnKeyboard,
            hideTopAccessoryWhenKeyboardOpen: _hideOnKeyboard,
            keyboardDismissColor: _ink,
            keyboardDismissIcon: _customDismiss
                ? Icon(Icons.keyboard_hide, color: _ink, size: 24)
                : null,
            items: _items,
            onChanged: (_) => setState(_syncPage),
            topAccessory: _topAccessory(context),
            trailing: _dockTrailing(),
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

  Widget _header(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Liquid Dock',
                  style: TextStyle(
                    color: _ink,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Settings',
                onPressed: () => setState(() => _settingsOpen = true),
                icon: const Icon(Icons.settings),
              ),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in const [
                (DockExperience.media, 'Media'),
                (DockExperience.game, 'Games'),
                (DockExperience.mission, 'Mission'),
                (DockExperience.lab, 'Lab'),
              ])
                ChoiceChip(
                  label: Text(entry.$2),
                  selected: _experience == entry.$1,
                  onSelected: (_) => _selectExperience(entry.$1),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _labActions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          Text(
            'Content clearance ${_clearance.round()} px from onMetrics',
            style: TextStyle(color: _ink.withValues(alpha: 0.78)),
          ),
          ActionChip(
            label: const Text('Collapse'),
            onPressed: _style == LiquidDockStyle.plain
                ? null
                : () => setState(_controller.collapse),
          ),
          ActionChip(
            label: const Text('Expand'),
            onPressed: _style == LiquidDockStyle.plain
                ? null
                : () => setState(_controller.expand),
          ),
          ActionChip(
            label: Text(_libraryContent ? 'Show panels' : 'Show library list'),
            onPressed: () => setState(() => _libraryContent = !_libraryContent),
          ),
        ],
      ),
    );
  }

  List<Widget> _experienceActions() {
    return switch (_experience) {
      DockExperience.media => [
        ActionChip(
          label: Text(_playing ? 'Pause playback' : 'Play'),
          onPressed: _togglePlay,
        ),
        ActionChip(
          label: const Text('Next recording'),
          onPressed: () => setState(() {
            _track = (_track + 1) % demoTracks.length;
            _notice = 'Artwork palette ${_track + 1}';
          }),
        ),
      ],
      DockExperience.game => [
        ActionChip(
          label: const Text('Start session'),
          onPressed: () => setState(() => _notice = 'Session started'),
        ),
        ActionChip(
          label: const Text('End session'),
          onPressed: () => setState(() => _notice = 'Session ended'),
        ),
      ],
      DockExperience.mission => [
        ActionChip(
          label: const Text('Advance mission'),
          onPressed: () => setState(() {
            _missionProgress = (_missionProgress + 0.1).clamp(0, 1);
            _notice = 'Simulates progress';
          }),
        ),
      ],
      DockExperience.lab => const [],
    };
  }

  Widget _controls(BuildContext context) {
    final plain = _style == LiquidDockStyle.plain;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Settings',
                style: TextStyle(
                  color: _ink,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Close settings',
              onPressed: () => setState(() => _settingsOpen = false),
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Changes apply immediately and stay in place when this panel closes or the demonstration changes.',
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
        TextButton(
          onPressed: _resetSettings,
          child: const Text('Reset to defaults'),
        ),
        const _Section('Appearance'),
        const Text(
          'Liquid is the floating dock. Plain is a full-width traditional bar and does not minimize. Dark and Opaque change the surface. Reference uses the saturated preset.',
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Liquid'),
              selected: _style == LiquidDockStyle.glass,
              onSelected: (_) {
                final logical = _logicalId();
                setState(() => _style = LiquidDockStyle.glass);
                if (logical != null) {
                  _activate(logical);
                }
              },
            ),
            ChoiceChip(
              label: const Text('Plain'),
              selected: _style == LiquidDockStyle.plain,
              onSelected: (_) {
                final logical = _logicalId();
                setState(() => _style = LiquidDockStyle.plain);
                if (logical != null) {
                  _activate(logical);
                }
              },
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
          ],
        ),
        const _Section('Navigation'),
        const Text(
          'Automatic minimization, alignment, and maximum width apply to Liquid. Plain ignores them and keeps the preference for when you switch back.',
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Minimize'),
              selected: _minimize == LiquidDockMinimize.onScrollDown,
              onSelected: plain
                  ? null
                  : (_) => setState(() {
                      _minimize = _minimize == LiquidDockMinimize.onScrollDown
                          ? LiquidDockMinimize.disabled
                          : LiquidDockMinimize.onScrollDown;
                    }),
            ),
            ChoiceChip(
              label: const Text('Left'),
              selected: _align == 0,
              onSelected: plain ? null : (_) => setState(() => _align = 0),
            ),
            ChoiceChip(
              label: const Text('Center'),
              selected: _align == 1,
              onSelected: plain ? null : (_) => setState(() => _align = 1),
            ),
            ChoiceChip(
              label: const Text('Right'),
              selected: _align == 2,
              onSelected: plain ? null : (_) => setState(() => _align = 2),
            ),
            ChoiceChip(
              label: const Text('Minimized indicator'),
              selected: _showIndicator,
              onSelected: plain
                  ? null
                  : (_) => setState(() => _showIndicator = !_showIndicator),
            ),
          ],
        ),
        const _Section('Accessories'),
        const Text(
          'Plain keeps Search after Home. Liquid can leave Search as a trailing control or place it in the row. Search can focus as soon as it is selected, or wait for a second tap. The keyboard can hide the previous destination and the accessory without clearing the query. Android Back leaves Search and keeps the previous destination.',
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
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
              onSelected: (_) {
                final logical = _logicalId();
                setState(() => _search = !_search);
                if (logical != null) {
                  _activate(logical == 'search' && !_search ? 'home' : logical);
                }
              },
            ),
            ChoiceChip(
              label: const Text('Search trails'),
              selected: _liquidSearchTrailing,
              onSelected: plain
                  ? null
                  : (_) {
                      final logical = _logicalId();
                      setState(() => _liquidSearchTrailing = true);
                      if (logical != null) {
                        _activate(logical);
                      }
                    },
            ),
            ChoiceChip(
              label: const Text('Search in the row'),
              selected: !_liquidSearchTrailing,
              onSelected: plain
                  ? null
                  : (_) {
                      final logical = _logicalId();
                      setState(() => _liquidSearchTrailing = false);
                      if (logical != null) {
                        _activate(logical);
                      }
                    },
            ),
            ChoiceChip(
              label: const Text('Autofocus search'),
              selected: _autofocusSearch,
              onSelected: (_) =>
                  setState(() => _autofocusSearch = !_autofocusSearch),
            ),
            ChoiceChip(
              label: const Text('Keyboard hides accessory'),
              selected: _hideOnKeyboard,
              onSelected: (_) =>
                  setState(() => _hideOnKeyboard = !_hideOnKeyboard),
            ),
            ChoiceChip(
              label: const Text('Keyboard hides previous'),
              selected: _hidePreviousOnKeyboard,
              onSelected: (_) => setState(
                () => _hidePreviousOnKeyboard = !_hidePreviousOnKeyboard,
              ),
            ),
            ChoiceChip(
              label: const Text('Artwork colors'),
              selected: _artworkAdaptive,
              onSelected: plain
                  ? (_) => setState(() => _artworkAdaptive = !_artworkAdaptive)
                  : null,
            ),
            ChoiceChip(
              label: const Text('Add action'),
              selected: _addAction,
              onSelected: (_) => setState(() => _addAction = !_addAction),
            ),
            ChoiceChip(
              label: const Text('Rewind action'),
              selected: _rewindAction,
              onSelected: (_) => setState(() => _rewindAction = !_rewindAction),
            ),
            ChoiceChip(
              label: const Text('Tight corners'),
              selected: _tightCorners,
              onSelected: plain
                  ? (_) => setState(() => _tightCorners = !_tightCorners)
                  : null,
            ),
            ChoiceChip(
              label: const Text('Larger actions'),
              selected: _largeActions,
              onSelected: (_) => setState(() => _largeActions = !_largeActions),
            ),
            ChoiceChip(
              label: const Text('Horizontal progress'),
              selected: !_missionCircular,
              onSelected: (_) =>
                  setState(() => _missionCircular = !_missionCircular),
            ),
            ChoiceChip(
              label: const Text('Several missions'),
              selected: _missionFleet,
              onSelected: (_) => setState(() => _missionFleet = !_missionFleet),
            ),
            ChoiceChip(
              label: const Text('Cart paints surface'),
              selected: _cartOwnSurface,
              onSelected: (_) =>
                  setState(() => _cartOwnSurface = !_cartOwnSurface),
            ),
            ChoiceChip(
              label: const Text('Custom dismiss icon'),
              selected: _customDismiss,
              onSelected: plain
                  ? null
                  : (_) => setState(() => _customDismiss = !_customDismiss),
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
          ],
        ),
        const _Section('Advanced'),
        const Text(
          'Surface blur, opacity, corner radius, indicator timing, and accessory spacing. Plain disables blur, opacity, and width.',
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Library'),
              selected: _libraryContent,
              onSelected: (_) =>
                  setState(() => _libraryContent = !_libraryContent),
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
          onChanged: plain
              ? null
              : (value) => setState(() => _maxWidth = value),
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
          onChanged: plain ? null : (value) => setState(() => _blur = value),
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
          onChanged: plain ? null : (value) => setState(() => _opacity = value),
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

  void _resetSettings() {
    setState(() {
      _style = LiquidDockStyle.glass;
      _minimize = LiquidDockMinimize.onScrollDown;
      _dark = true;
      _opaque = false;
      _top = true;
      _trailing = true;
      _customTrailing = false;
      _search = true;
      _hideOnKeyboard = true;
      _autofocusSearch = true;
      _hidePreviousOnKeyboard = true;
      _artworkAdaptive = true;
      _addAction = true;
      _rewindAction = true;
      _tightCorners = false;
      _largeActions = false;
      _customDismiss = false;
      _missionCircular = true;
      _missionFleet = false;
      _gameLive = false;
      _cartOwnSurface = false;
      _cartCount = 3;
      _track = 0;
      _showIndicator = true;
      _liquidSearchTrailing = true;
      _reference = false;
      _align = 1;
      _count = 3;
      _maxWidth = 0;
      _blur = 28;
      _radius = 28;
      _indicatorMs = 300;
      _minimizeMs = 180;
      _opacity = 0;
      _compactGap = 8;
    });
  }

  void _selectExperience(DockExperience experience) {
    setState(() {
      _experience = experience;
      _notice = null;
      _pageId = 'home';
      _returnId = 'home';
      _searchText.clear();
      _accessory = switch (experience) {
        DockExperience.media => AccessoryKind.media,
        DockExperience.game => AccessoryKind.game,
        DockExperience.mission => AccessoryKind.mission,
        DockExperience.lab => _accessory,
      };
    });
    _controller.bindItemCount(_items.length);
    _controller.selectItem(0);
    _controller.clearTrailing();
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
      AccessoryKind.bare => 'Cart',
    };
  }

  Widget? _dockTrailing() {
    if (_experience == DockExperience.lab) {
      return _trailing ? _trailingChild() : null;
    }
    if (!_usesTrailingSearch) {
      return null;
    }
    return _trailingChild();
  }

  void _bumpDemo() {
    _demoRevision.value++;
  }

  String get _positionLabel {
    final minutes = _positionSeconds ~/ 60;
    final seconds = (_positionSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  void _togglePlay() {
    setState(() {
      _playing = !_playing;
      _notice = _playing ? 'Playing' : 'Paused';
    });
    _bumpDemo();
  }

  void _toggleSaved() {
    final title = demoTracks[_track].title;
    setState(() {
      if (_saved.contains(title)) {
        _saved.remove(title);
        _notice = 'Removed $title';
      } else {
        _saved.add(title);
        _notice = 'Saved $title';
      }
    });
    _bumpDemo();
  }

  void _rewind() {
    setState(() {
      _positionSeconds = (_positionSeconds - 30).clamp(0, 3600);
      _notice = 'Position $_positionLabel';
    });
    _bumpDemo();
  }

  void _forward() {
    setState(() {
      _positionSeconds = (_positionSeconds + 30).clamp(0, 3600);
      _notice = 'Position $_positionLabel';
    });
    _bumpDemo();
  }

  void _toggleMission() {
    setState(() {
      _missionPaused = !_missionPaused;
      if (!_missionPaused) {
        _missionProgress = (_missionProgress + 0.1).clamp(0, 1);
      }
      _notice = _missionPaused ? 'Mission paused' : 'Mission resumed';
    });
    _bumpDemo();
  }

  void _openPlayer(BuildContext context) {
    final track = demoTracks[_track];
    setState(() => _notice = 'Opened ${track.title}');
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) {
          return ValueListenableBuilder<int>(
            valueListenable: _demoRevision,
            builder: (context, _, _) {
              final current = demoTracks[_track];
              return RecordingPlayerPage(
                title: current.title,
                subtitle: current.subtitle,
                playing: _playing,
                saved: _saved.contains(current.title),
                positionLabel: _positionLabel,
                seed: current.seed,
                onPlay: _togglePlay,
                onSave: _toggleSaved,
                onRewind: _rewind,
                onForward: _forward,
              );
            },
          );
        },
      ),
    );
  }

  void _openGame(BuildContext context, {required bool resume}) {
    if (resume) {
      setState(() {
        _gameLive = true;
        _notice = 'Resumed Harbor Raid';
      });
    } else {
      setState(() => _notice = 'Opened Harbor Raid');
    }
    final live = resume || _gameLive;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => GameTablePage(resumed: resume, live: live),
      ),
    );
  }

  void _openMissionBoard(BuildContext context) {
    setState(() => _notice = 'Opened active missions');
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) {
          return MissionBoardPage(
            missions: demoMissions,
            onOpen: (mission) {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => MissionDetailPage(
                    title: mission.title,
                    status: mission.status,
                    paused: mission.status == 'Paused',
                    progress: mission.progress,
                    onPause: () {},
                    showPause: false,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _openCart(BuildContext context) {
    setState(() => _notice = 'Opened cart');
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          appBar: AppBar(title: const Text('Cart')),
          body: Center(child: Text('$_cartCount items in the cart')),
        ),
      ),
    );
  }

  void _reviewCart() {
    setState(() => _notice = 'Review requested');
  }

  void _openMission(BuildContext context) {
    setState(() => _notice = 'Opened North pier survey');
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) {
          return ValueListenableBuilder<int>(
            valueListenable: _demoRevision,
            builder: (context, _, _) {
              return MissionDetailPage(
                paused: _missionPaused,
                progress: _missionProgress,
                onPause: _toggleMission,
              );
            },
          );
        },
      ),
    );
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
        track: demoTracks[_track],
        artworkAdaptive: _artworkAdaptive && _style == LiquidDockStyle.plain,
        showAdd: _addAction,
        showRewind: _rewindAction,
        tightCorners: _tightCorners,
        largeActions: _largeActions,
        saved: _saved.contains(demoTracks[_track].title),
        ink: _ink,
        onPlayPause: _togglePlay,
        onAdd: _toggleSaved,
        onRewind: _rewind,
        onOpen: () => _openPlayer(context),
      ),
      AccessoryKind.game => GameAccessory(
        ink: _ink,
        live: _gameLive,
        onResume: () => _openGame(context, resume: true),
        onOpen: () => _openGame(context, resume: false),
      ),
      AccessoryKind.mission =>
        _missionFleet
            ? MissionFleetAccessory(
                missions: demoMissions,
                ink: _ink,
                onOpen: () => _openMissionBoard(context),
              )
            : MissionAccessory(
                progress: _missionProgress,
                paused: _missionPaused,
                circular: _missionCircular,
                ink: _ink,
                onOpen: () => _openMission(context),
                onPause: _toggleMission,
              ),
      AccessoryKind.custom => CustomPillAccessory(ink: _ink),
      AccessoryKind.bare => CartAccessory(
        count: _cartCount,
        ink: _ink,
        ownSurface: _cartOwnSurface,
        onOpen: () => _openCart(context),
        onReview: _reviewCart,
      ),
    };
  }

  Widget _trailingChild() {
    final useSearch = _search || _experience != DockExperience.lab;
    if (useSearch && !_customTrailing) {
      return LiquidSearchPill(
        textController: _searchText,
        focusNode: _searchFocus,
        autofocusOnSelect: _autofocusSearch,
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
      _align = 1;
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

class _Section extends StatelessWidget {
  const _Section(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Text(
        label,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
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

class _Destination {
  const _Destination(this.id, this.label, this.icon, this.selectedIcon);

  final String id;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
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
