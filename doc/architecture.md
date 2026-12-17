# Architecture

## Ownership

`LiquidDock` paints the dock, lays out the cluster and the two slots, and forwards input to `LiquidDockController`.

The application owns the current route, persistence, search text, and playback. It builds the trailing and top widgets and calls `handleScroll` from its scrollable.

There is one controller per dock. Nothing registers a dock in a static map.

## Selection

`selectedIndex` always names a destination. `trailingSelected` is separate. `clearTrailing` returns focus to that destination. Expanded trailing content hides the cluster because it uses the row width. Compact trailing content can shrink the cluster or leave it expanded, depending on `LiquidDockTrailingLayout`.

Scroll collapse is a separate flag. Disabling minimization clears a scroll collapse. A later `collapse()` still collapses, and scrolling does not expand that manual collapse.

Collapse and expand animate the cluster height and the cluster width. The settled height is still `LiquidDockMetrics.extent`. Changing `style` does not reset the selected destination or the scroll-collapsed flag. Reduced motion uses a zero duration, so the dock jumps to the settled size.

## Layout

`LiquidDockMetrics.resolve` is the only height calculation. The widget sizes itself from that result and reports it through `onMetrics`.

`keyboardInset` is checked and then ignored. The scaffold avoids the keyboard, or the application adds `viewInsets` when it stacks the dock itself.

`reportSafeInset` leaves the bottom safe padding out of the box and adds it to `contentClearance`. `includeSafeInset` puts that padding inside the box, and clearance equals the box height.

## Rendering

The 0.0.1 surface is a solid rounded rectangle using `theme.resolvedFill`. Blur sigmas are stored for the later renderer and are not sampled here. `plainBuilder` replaces only the destination cluster, and only while the style is plain. Both styles keep the top and trailing slots.

## Dependencies

`lib/` imports Flutter widgets, foundation, and services. It does not import Material, Cupertino, or `material_ui`. See `doc/adr/0005-dependencies.md`.
