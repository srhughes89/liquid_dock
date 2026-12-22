# Changelog

## 0.0.1

Unpublished.

- Plain and glass renderers share destinations, slots, and metrics.
- A generic Plain trailing action is hosted as a destination cell, with the same icon alignment, spacing, and optional label band as the destinations. Search still paints its own cell. Liquid trailing controls stay separate floating slots.
- Glass uses a clipped backdrop filter. Opaque themes and a zero blur sigma skip it.
- Selection, collapse, and accessory width animate. Reduced motion jumps.
- Scroll minimization can be disabled without blocking `collapse()`.
- Label visibility can keep compact labels, hide them, or show them only while expanded.

- Public models for items, style, minimization, trailing layout, theme, and metrics.
- `LiquidDockController` with per-instance ownership, scroll minimization, and trailing selection.
- Foundation `LiquidDock` surface, semantics, keyboard activation, and an example shell.
- The example insets readable content with `onMetrics` and still lets color scroll under the glass.
- `LiquidAccessoryPill`, `LiquidMediaPill`, and `LiquidSearchPill` are optional. Any widget can still occupy a slot.
- A minimized destination can hide its inner indicator with `compactIndicator: hidden`. `compactGap` separates that circle from the middle accessory.
- `referenceDark()` remains a public optional preset. It is not the default.
- The selection indicator is a neutral near-full-height pill. Selected color is separate and is not a product blue in the public defaults. `LiquidDockTheme.referenceDark` carries that blue for apps that want it.
- `compactWhenSelected` keeps a compact destination beside expanded trailing content. `unchanged` still hides the cluster.
- A liquid top accessory moves into the minimized row. Plain mode keeps it above the bar. Reported extent omits the top slot only while the accessory is inside the row.
- `maxWidth` and `dockAlignment` size and place the dock inside the parent slot.
- Slot widths are fitted to the row on every frame, including while a slot is inserted or the parent narrows.
- An expanded trailing slot keeps a wide field on the plain bar as well as on glass.
- Expanded search clear and dismiss controls use a 44 logical pixel target when the slot is at least that tall. Narrower slots keep the control inside the slot.
- `LiquidDockSurface` can override fill, blur, border, and shadow on the cluster, trailing slot, or top slot. A shared theme still styles an ordinary dock. `plated: false` leaves an accessory's own surface unwrapped.
- Plain mode is a full-width traditional bar. It does not minimize, float, or draw a selection circle. Switching to Plain suspends minimization without changing the minimization preference or the stored collapsed state.
- The selection indicator accepts a gradient in addition to a solid color. The default duration remains 300 ms with `easeOutCubic`. Navigation resize stays on `minimizeDuration`, which defaults to 100 ms.
- Search keeps inactive, selected, focused, and dismissed presentations distinct. Clearing text does not leave Search. The keyboard dismiss control does not clear the query. `autofocusOnSelect` requests focus when the field is mounted.
- Accessory actions stay separate accessibility nodes from the pill body.
- Plain navigation paints its background through the system gesture inset. Destinations stay above that inset.
- A Plain accessory uses an opaque top-rounded surface. `LiquidArtworkStyle` can replace that surface. Liquid mode ignores it.
- `LiquidAccessoryAction` carries an icon, callback, size, and separate visibility for Plain, expanded Liquid, and minimized Liquid.
- An expanded search field keeps the same outer bounds when text or the clear button appears. The keyboard dismiss control draws a keyboard glyph.
- The expanded search clear mark sits on the trailing edge of its hit target so the leading and trailing icon insets match. The target stays at least 44 logical pixels, including in RTL.
- Search restores the previous destination, dismiss control, and hidden top accessory with the software keyboard inset, including before that inset reaches zero.
- A tap anywhere in the expanded Search field requests focus and shows the software keyboard, including after Back hides the keyboard while the field stays focused.
- A minimized dock expands on an upward scroll past the policy threshold at any list position. Returning to the start still expands. Jitter at or below the threshold does not toggle presentation.
- Accessory actions can use a separate group gap. `LiquidAccessoryStyle.actionSpacing` applies between consecutive actions on media and generic pills. Null keeps the existing `spacing` gap. `LiquidAccessoryAction.spacing` overrides the gap before one action.
- `LiquidDockItem.id` keeps the selected destination when a new list reorders it. The minimized selection indicator is visible unless `compactIndicator` is `hidden`.
- `LiquidMediaPill.placePrimaryLast` puts caller actions before play and pause. The keyboard dismiss glyph draws key marks and a downward chevron.
- The keyboard dismiss glyph uses `labelColor` or `keyboardDismissColor`, not the navigation selection color.
- A circular progress indicator fills its slot, so the arc and the track are painted. Center text no longer appears without the ring.
- Plain navigation hides while the software keyboard is open. `hidePlainNavigationWhenKeyboardOpen` restores the previous lift-it-yourself behavior. A focused field inside the dock keeps the bar visible.
- A custom accessory that asks for the dock surface gets an opaque, top-rounded Plain container the width of the bar. `useDockSurface: false` still paints no second container.
- `LiquidAccessoryProgress` draws a tracked horizontal bar or a circular indicator with optional center text, including indeterminate progress. `progress` remains the horizontal shorthand.
- `LiquidDockSlot` exposes style, minimization, keyboard visibility, reduced motion, size, and theme. `LiquidDockAccessory` chooses whether the dock paints the slot surface.
- Nullable `copyWith` fields can be cleared by passing null. Omitting the argument keeps the current value.
- Liquid cluster and accessory shadows follow the rounded surface. The slot no longer clips those shadows to a rectangle.
- Playground 0.0.9+9 at `e6660d956dbda7b6cbf134c08fcd5697e8b63a49` is the accepted playground closeout. The package remains unpublished.
- LD-005A library corrections through `ed6a38f211fd4fc3a62f05157a714c14087be10b` are accepted after physical Android review. The package remains unpublished.
- Developer documentation adds a public README, progressive integration guides, a configuration reference, and troubleshooting. Documented examples live in `example/lib/guides/` and are pumped by the example tests. `handleScroll` is documented as positional `(offset, delta)`.
- LD-005A.2, an independent second application adoption, is accepted on physical Android. Documentation now records that `onChanged` can report presentation changes, and that a custom scaffold bar needs `includeSafeInset` unless an ancestor already reserved the home-indicator inset. The package remains unpublished.
- `LiquidAccessoryPill` and `LiquidMediaPill` can scroll overflowing titles and subtitles. The default remains the previous ellipsis. Policies are disabled, overflow, and active-only. Media follows `playing`. Generic pills use `textScrollActive`. Reduced motion keeps the ellipsis. Playground 0.0.10+10 at `ec6d1a9dd9cfead00e0f68cbb2a535e78a5130e9` is accepted on physical Android.
- `LiquidAccessoryScrollingText` is the standalone line widget the pills already use. A custom Now Playing bar can opt in without creating an animation controller.
- The playground demonstration default is overflow title scrolling. Subtitles stay still. Library defaults remain disabled.
- LD-007 overflow scrolling is accepted at `99eaf55a52e4ba8c7cd3438d9422790e595749e1`. The standalone scrolling-text export is merged. The package remains unpublished.
- Public documentation now describes GitHub installation without credentials. pub.dev publication remains pending. Application-specific acceptance notes stay outside this repository.
- Unresolved provenance questions are recorded as release qualification items. The review is not a legally certified clean-room finding.
- LD-005B, a second real application integration, is accepted for development-stage use on the reviewed web runtime. The library runtime stayed unchanged. Physical iOS, physical Android, tablet layout, screen readers, and performance remain deferred qualification. The package remains unpublished.
