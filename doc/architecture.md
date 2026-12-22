# Architecture

## Ownership

`LiquidDock` paints the dock, lays out the cluster and the two slots, and forwards input to `LiquidDockController`.

The application owns the current route, persistence, search text, and playback. It builds the trailing and top widgets and calls `handleScroll` from its scrollable.

There is one controller per dock. Nothing registers a dock in a static map.

## Selection

`selectedIndex` always names a destination. `trailingSelected` is separate. `clearTrailing` returns focus to that destination. `LiquidDockTrailingLayout.unchanged` hides the cluster when the trailing content is expanded. `compactWhenSelected` keeps the previous destination as a compact circle and gives the expanded trailing content the remaining width.

Scroll collapse is a separate flag. Disabling minimization clears a scroll collapse. A later `collapse()` still collapses, and scrolling does not expand that manual collapse. While minimization is enabled, a downward scroll past the collapse threshold minimizes the dock, and an upward scroll past the expand threshold restores it at any offset. Returning to the start offset also expands.

Collapse and expand animate the cluster height and the cluster width. The cluster, the gap, and the trailing slot animate together, and their widths always sum to at most the row width, including while a slot appears, disappears, or the animation is interrupted. The settled height is still `LiquidDockMetrics.extent`. Changing `style` does not reset the selected destination or the scroll-collapsed flag. Reduced motion uses a zero duration, so the dock jumps to the settled size.

## Layout

`LiquidDockMetrics.resolve` is the only height calculation. The widget sizes itself from that result and reports it through `onMetrics`.

`keyboardInset` is checked and then ignored. A scaffold resizes its body and leaves `bottomNavigationBar` at the scaffold bottom. The application lifts that bar, or a stacked dock, with `viewInsets`. Only one owner should apply the inset.

`reportSafeInset` leaves the bottom safe padding out of the box and adds it to `contentClearance`. `includeSafeInset` puts that padding inside the box, and clearance equals the box height. A custom `Scaffold.bottomNavigationBar` is laid out at the scaffold bottom. The scaffold does not lift that bar above the home indicator, so a custom bar with no ancestor inset uses `includeSafeInset`.

## Rendering

Glass paints `theme.resolvedFill` over one clipped backdrop filter per surface. A zero blur sigma, or `opaque`, skips the filter. Plain painting skips it as well and uses `fillColor` at full opacity. `plainBuilder` replaces only the destination cluster, and only while the style is plain. Both styles keep the top and trailing slots. A generic Plain trailing widget is hosted as another destination cell, with the same icon alignment, spacing, and optional label band as the destinations. `LiquidSearchPill` paints its own Plain cell. Liquid trailing stays a separate floating slot.

The selection indicator is a neutral rounded rect, inset from the cluster, not a tint of `selectedColor`. `selectedColor` colors the selected icon and label. `LiquidDockTheme.referenceDark` supplies the reference blue as that foreground. The dark and light constructors do not.

A liquid compact top accessory is positioned between the destination circle and the trailing circle. Its rect animates from the band above the row on the same clock as the slot widths. Plain compact layout leaves the accessory in that band. The trailing slot stays mounted at width zero while `trailing` is null.

## Dependencies

`lib/` imports Flutter widgets, foundation, and services. It does not import Material, Cupertino, or `material_ui`. See `doc/adr/0005-dependencies.md`.
