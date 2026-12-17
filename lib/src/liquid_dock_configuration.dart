/// Which renderer should paint the dock.
///
/// Both styles share the layout contract in this version. The glass and plain
/// renderers are scheduled for a later milestone. The foundation surface
/// paints a solid fill so geometry and interaction can be tested first.
enum LiquidDockStyle {
  /// Frosted dock. The foundation surface reserves this value.
  glass,

  /// Traditional dock that uses the same items and accessory slots.
  plain,
}

/// How scroll movement may change scroll collapse.
enum LiquidDockMinimize {
  /// Collapse after a downward scroll past the policy threshold.
  ///
  /// Expand again when the scroll offset returns to the start threshold.
  /// An upward scroll in the middle of a list does not expand the dock.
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
  /// Show the cluster as a compact control while the trailing accessory is
  /// selected, and hide the cluster while that accessory is expanded.
  compactWhenSelected,

  /// Leave the cluster expanded when the trailing accessory is selected.
  ///
  /// An expanded trailing accessory still hides the cluster, because the
  /// accessory then occupies the cluster's width.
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
