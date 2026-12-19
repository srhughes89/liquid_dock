/// Which renderer should paint the dock.
enum LiquidDockStyle {
  /// Frosted floating dock. It can minimize and keep a trailing search pill.
  glass,

  /// Full-width traditional bar.
  ///
  /// Destinations are even, icons sit above labels, and the bar does not
  /// minimize. A trailing widget is another destination cell, not a floating
  /// pill. Switching to this style does not change [LiquidDockMinimize].
  plain,
}

/// How scroll movement may change scroll collapse.
enum LiquidDockMinimize {
  /// Collapse after a downward scroll past the policy threshold.
  ///
  /// Expand again when the scroll offset returns to the start threshold, or
  /// when an upward scroll passes the expand threshold at any offset.
  onScrollDown,

  /// Ignore scroll. The dock stays at its current programmatic collapse state.
  ///
  /// Switching to this value clears a scroll collapse so the dock is expanded.
  /// A programmatic collapse can still collapse it on purpose.
  disabled,
}

/// How a selected trailing accessory changes the navigation cluster.
///
/// This is independent of [LiquidDockMinimize]. Disabling scroll minimization
/// does not disable an accessory layout.
enum LiquidDockTrailingLayout {
  /// Keep a compact destination beside the trailing accessory.
  ///
  /// Selecting the accessory compacts the cluster. Expanding the accessory
  /// keeps that compact control and gives the accessory the remaining width,
  /// which is the search-pill arrangement. The previous destination stays
  /// selected.
  compactWhenSelected,

  /// Leave the cluster expanded when the trailing accessory is selected.
  ///
  /// Expanding the accessory hides the cluster and gives the accessory the
  /// full row. Use this when the trailing content should cover the dock.
  unchanged,
}

/// When destination labels are painted.
///
/// Semantics always expose the full label. Compact mode can hide the visual
/// label without removing the destination from the accessibility tree.
enum LiquidDockLabelVisibility {
  /// Show labels while the cluster is expanded.
  whenExpanded,

  /// Show labels in the expanded and compact clusters.
  ///
  /// Compact height grows to fit the label, so the text is not clipped.
  always,

  /// Paint icons only. The semantic label is unchanged.
  iconsOnly,
}

/// Whether the selection indicator is painted inside a minimized circle.
///
/// Expanded navigation always uses the indicator. This setting changes only
/// the compact destination circle.
enum LiquidDockCompactIndicator {
  /// Paint the indicator inside the minimized circle.
  visible,

  /// Leave the minimized circle uniform, with no inner indicator.
  hidden,
}

/// Who accounts for the bottom safe inset.
enum LiquidDockClearance {
  /// The dock box excludes the bottom safe inset.
  ///
  /// Content clearance adds the inset back. Use this when the dock sits in a
  /// scaffold slot that has already placed it above the home indicator, and
  /// an extend-body scroll view still needs padding.
  reportSafeInset,

  /// The dock box includes the bottom safe inset as padding.
  ///
  /// Content clearance equals the box height. Use this when the dock is
  /// stacked over the body and no ancestor is reserving the inset.
  includeSafeInset,
}
