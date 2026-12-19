import 'package:flutter/foundation.dart';

import 'liquid_dock_configuration.dart';

/// Scroll thresholds and interaction locks for one dock.
///
/// The defaults collapse after a small downward delta, ignore a very large
/// delta, and expand after a small upward delta at any offset. Returning to
/// the start threshold also expands. Jitter at or below the collapse and
/// expand deltas does not change presentation.
@immutable
class LiquidDockScrollPolicy {
  /// Creates a scroll policy.
  const LiquidDockScrollPolicy({
    this.collapseDelta = 4,
    this.expandDelta = 4,
    this.flingIgnoreDelta = 120,
    this.collapseStartOffset = 0,
    this.selectionLock = const Duration(milliseconds: 1200),
    this.expandLock = const Duration(milliseconds: 800),
  });

  /// Downward delta, in logical pixels, required to collapse.
  final double collapseDelta;

  /// Upward delta, in logical pixels, required to expand away from the start.
  final double expandDelta;

  /// Deltas at least this large are ignored.
  final double flingIgnoreDelta;

  /// Offset at or below which a collapsed dock expands.
  final double collapseStartOffset;

  /// How long a selection ignores scroll.
  final Duration selectionLock;

  /// How long a programmatic expand ignores a new collapse.
  final Duration expandLock;
}

/// Selection and scroll state for one dock.
///
/// [selectedIndex] remains a valid destination index while the trailing
/// accessory is selected. Clearing the accessory returns to that destination.
/// Search is not a special index.
@immutable
class LiquidDockSelection {
  /// Creates a selection snapshot.
  const LiquidDockSelection({
    required this.selectedIndex,
    required this.trailingSelected,
    required this.trailingExpanded,
    required this.scrollCollapsed,
  });

  /// Destination that remains selected, including while the trailing
  /// accessory is active.
  final int selectedIndex;

  /// Whether the trailing accessory is the active control.
  final bool trailingSelected;

  /// Whether the trailing accessory is showing its expanded content.
  final bool trailingExpanded;

  /// Whether scroll or [LiquidDockController.collapse] has collapsed the dock.
  ///
  /// Accessory presentation is separate. See
  /// [LiquidDockController.clusterPresentation].
  final bool scrollCollapsed;

  @override
  bool operator ==(Object other) {
    return other is LiquidDockSelection &&
        other.selectedIndex == selectedIndex &&
        other.trailingSelected == trailingSelected &&
        other.trailingExpanded == trailingExpanded &&
        other.scrollCollapsed == scrollCollapsed;
  }

  @override
  int get hashCode => Object.hash(
    selectedIndex,
    trailingSelected,
    trailingExpanded,
    scrollCollapsed,
  );
}

/// How the navigation cluster is presented for the current state.
enum LiquidDockClusterPresentation {
  /// Labels and every destination are visible.
  expanded,

  /// A single compact control is visible.
  compact,

  /// The cluster is hidden because expanded trailing content takes the row.
  ///
  /// [LiquidDockTrailingLayout.compactWhenSelected] does not use this state.
  /// The compact destination stays beside the expanded accessory.
  hidden,
}

/// State and scroll behavior for one [LiquidDock].
///
/// Create one controller per dock. The controller is not a global singleton.
/// A dock either creates a controller and disposes it, or uses the controller
/// you pass and leaves disposal to you.
class LiquidDockController extends ChangeNotifier {
  /// Creates a controller for [itemCount] destinations.
  LiquidDockController({
    this.itemCount = 3,
    int initialIndex = 0,
    bool initiallyCollapsed = false,
    LiquidDockMinimize minimize = LiquidDockMinimize.onScrollDown,
    LiquidDockTrailingLayout trailingLayout =
        LiquidDockTrailingLayout.compactWhenSelected,
    this.scrollPolicy = const LiquidDockScrollPolicy(),
    DateTime Function()? clock,
  }) : _selectedIndex = initialIndex,
       _scrollCollapsed = initiallyCollapsed,
       // Public parameter names stay stable; the stored fields are private.
       // ignore: prefer_initializing_formals
       _minimize = minimize,
       // ignore: prefer_initializing_formals
       _trailingLayout = trailingLayout,
       _clock = clock ?? DateTime.now {
    if (itemCount < 2 || itemCount > 5) {
      throw ArgumentError.value(
        itemCount,
        'itemCount',
        'Liquid Dock supports 2 to 5 destinations',
      );
    }
    if (initialIndex < 0 || initialIndex >= itemCount) {
      throw RangeError.index(initialIndex, [], 'initialIndex');
    }
  }

  /// Policy consulted by [handleScroll].
  final LiquidDockScrollPolicy scrollPolicy;

  final DateTime Function() _clock;

  /// Number of destinations.
  int itemCount;

  int _selectedIndex;
  bool _trailingSelected = false;
  bool _trailingExpanded = false;
  bool _scrollCollapsed;
  bool _minimizationSuspended = false;
  LiquidDockMinimize _minimize;
  LiquidDockTrailingLayout _trailingLayout;
  DateTime _ignoreScrollUntil = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _expandedLockUntil = DateTime.fromMillisecondsSinceEpoch(0);
  int _attachments = 0;
  bool _disposed = false;

  /// Whether this controller is disposed.
  bool get isDisposed => _disposed;

  /// Destination index retained while a trailing accessory is selected.
  int get selectedIndex => _selectedIndex;

  /// Whether the trailing accessory is selected.
  bool get trailingSelected => _trailingSelected;

  /// Whether the trailing accessory content is expanded.
  bool get trailingExpanded => _trailingExpanded;

  /// Whether the dock was collapsed by scroll or by [collapse].
  ///
  /// Plain mode can suspend minimization without clearing this value, so
  /// returning to Liquid restores the same collapsed state.
  bool get scrollCollapsed => _scrollCollapsed;

  /// Whether Plain mode is ignoring scroll and manual minimization.
  ///
  /// This does not change [minimize].
  bool get minimizationSuspended => _minimizationSuspended;

  /// Scroll minimization mode.
  LiquidDockMinimize get minimize => _minimize;

  /// Accessory layout mode.
  LiquidDockTrailingLayout get trailingLayout => _trailingLayout;

  /// Current selection snapshot.
  LiquidDockSelection get selection => LiquidDockSelection(
    selectedIndex: _selectedIndex,
    trailingSelected: _trailingSelected,
    trailingExpanded: _trailingExpanded,
    scrollCollapsed: _scrollCollapsed,
  );

  /// Cluster presentation after both scroll and accessory rules.
  LiquidDockClusterPresentation get clusterPresentation {
    if (_trailingSelected &&
        _trailingExpanded &&
        _trailingLayout != LiquidDockTrailingLayout.compactWhenSelected) {
      return LiquidDockClusterPresentation.hidden;
    }
    if (_scrollCollapsed) {
      return LiquidDockClusterPresentation.compact;
    }
    if (_trailingSelected &&
        _trailingLayout == LiquidDockTrailingLayout.compactWhenSelected) {
      return LiquidDockClusterPresentation.compact;
    }
    return LiquidDockClusterPresentation.expanded;
  }

  /// Marks this controller as attached to one dock.
  ///
  /// A second attachment throws. The dock calls this. Applications do not.
  void attach() {
    _ensureActive();
    if (_attachments > 0) {
      throw StateError(
        'A LiquidDockController can be attached to only one LiquidDock.',
      );
    }
    _attachments += 1;
  }

  /// Clears an attachment created by [attach].
  void detach() {
    if (_attachments == 0) {
      return;
    }
    _attachments -= 1;
  }

  /// Updates [itemCount] and clamps the selected destination if needed.
  void bindItemCount(int count) {
    _ensureActive();
    if (count < 2 || count > 5) {
      throw ArgumentError.value(
        count,
        'count',
        'Liquid Dock supports 2 to 5 destinations',
      );
    }
    if (count == itemCount) {
      return;
    }
    itemCount = count;
    if (_selectedIndex >= count) {
      _selectedIndex = count - 1;
      _trailingSelected = false;
      _trailingExpanded = false;
    }
    notifyListeners();
  }

  /// Moves the retained destination without clearing a trailing selection.
  ///
  /// Use this when the same destination changes index. [itemCount] updates the
  /// destination count in the same step, so a longer list is not clamped
  /// before the new index is applied.
  void retainIndex(int index, {int? itemCount}) {
    _ensureActive();
    final count = itemCount ?? this.itemCount;
    if (count < 2 || count > 5) {
      throw ArgumentError.value(
        count,
        'itemCount',
        'Liquid Dock supports 2 to 5 destinations',
      );
    }
    if (index < 0 || index >= count) {
      throw RangeError.index(index, [], 'index');
    }
    final changed = this.itemCount != count || _selectedIndex != index;
    this.itemCount = count;
    _selectedIndex = index;
    if (changed) {
      notifyListeners();
    }
  }

  /// Selects a destination and clears the trailing accessory.
  void selectItem(int index) {
    _ensureActive();
    if (index < 0 || index >= itemCount) {
      throw RangeError.index(index, [], 'index', 'Index out of range');
    }
    _selectedIndex = index;
    _trailingSelected = false;
    _trailingExpanded = false;
    _lockSelection();
    notifyListeners();
  }

  /// Selects the trailing accessory without changing [selectedIndex].
  void selectTrailing({bool expanded = false}) {
    _ensureActive();
    _trailingSelected = true;
    _trailingExpanded = expanded;
    _lockSelection();
    notifyListeners();
  }

  /// Sets whether the selected trailing accessory is expanded.
  ///
  /// This does not change scroll collapse. Selecting expanded content hides
  /// the cluster. See [clusterPresentation].
  void setTrailingExpanded(bool expanded) {
    _ensureActive();
    final changed = !_trailingSelected || _trailingExpanded != expanded;
    _trailingSelected = true;
    _trailingExpanded = expanded;
    if (changed) {
      notifyListeners();
    }
  }

  /// Clears the trailing accessory and keeps [selectedIndex].
  void clearTrailing() {
    _ensureActive();
    if (!_trailingSelected && !_trailingExpanded) {
      return;
    }
    _trailingSelected = false;
    _trailingExpanded = false;
    _lockSelection();
    notifyListeners();
  }

  /// Suspends or resumes minimization without changing [minimize].
  ///
  /// While suspended, [collapse], [expand], and [handleScroll] do nothing.
  /// [scrollCollapsed] keeps its previous value.
  void setMinimizationSuspended(bool value) {
    _ensureActive();
    if (_minimizationSuspended == value) {
      return;
    }
    _minimizationSuspended = value;
    notifyListeners();
  }

  /// Clears scroll collapse and ignores a new scroll collapse for the expand lock.
  ///
  /// Does nothing while minimization is suspended.
  void expand() {
    _ensureActive();
    if (_minimizationSuspended) {
      return;
    }
    _scrollCollapsed = false;
    final until = _clock().add(scrollPolicy.expandLock);
    _ignoreScrollUntil = until;
    _expandedLockUntil = until;
    notifyListeners();
  }

  /// Collapses the dock on purpose.
  ///
  /// This works while [LiquidDockMinimize.disabled] is selected. Later scroll
  /// events do not clear that collapse while minimization is disabled.
  void collapse() {
    _ensureActive();
    if (_minimizationSuspended) {
      return;
    }
    _scrollCollapsed = true;
    notifyListeners();
  }

  /// Changes scroll minimization.
  ///
  /// [LiquidDockMinimize.disabled] clears an existing scroll collapse.
  void setMinimize(LiquidDockMinimize value) {
    _ensureActive();
    if (_minimize == value) {
      return;
    }
    _minimize = value;
    if (value == LiquidDockMinimize.disabled) {
      _scrollCollapsed = false;
    }
    notifyListeners();
  }

  /// Changes how a selected trailing accessory affects the cluster.
  void setTrailingLayout(LiquidDockTrailingLayout value) {
    _ensureActive();
    if (_trailingLayout == value) {
      return;
    }
    _trailingLayout = value;
    notifyListeners();
  }

  /// Applies one scroll sample.
  ///
  /// Does nothing when this controller is disposed, when minimization is
  /// disabled, during a selection or expand lock, or when [delta] is at least
  /// [LiquidDockScrollPolicy.flingIgnoreDelta].
  void handleScroll(double offset, double delta) {
    if (_disposed || _minimizationSuspended) {
      return;
    }
    if (_minimize == LiquidDockMinimize.disabled) {
      return;
    }
    final now = _clock();
    if (now.isBefore(_ignoreScrollUntil)) {
      return;
    }
    if (!_scrollCollapsed && now.isBefore(_expandedLockUntil)) {
      return;
    }
    if (delta.abs() >= scrollPolicy.flingIgnoreDelta) {
      return;
    }
    if (!_scrollCollapsed &&
        delta > scrollPolicy.collapseDelta &&
        offset > scrollPolicy.collapseStartOffset) {
      _scrollCollapsed = true;
      notifyListeners();
      return;
    }
    if (_scrollCollapsed &&
        (offset <= scrollPolicy.collapseStartOffset ||
            delta < -scrollPolicy.expandDelta)) {
      _scrollCollapsed = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _lockSelection() {
    final until = _clock().add(scrollPolicy.selectionLock);
    _ignoreScrollUntil = until;
    _expandedLockUntil = until;
  }

  void _ensureActive() {
    if (_disposed) {
      throw StateError('LiquidDockController is disposed');
    }
  }
}
