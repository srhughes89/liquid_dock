# Configuration reference

This page lists public configuration. Defaults match the current library. Liquid Dock paints and lays out the dock. The application owns data, routing, and host layout.

## Responsibilities

| Concern | Liquid Dock | Application |
| --- | --- | --- |
| Destination painting, selection indicator, labels | Yes | Supplies items and icons |
| Selected index and trailing selection | Stores them on the controller | Builds the page and search results |
| Scroll minimization | Applies thresholds and animation | Forwards `handleScroll(offset, delta)` |
| Search field presentation | Yes | Owns query text, filtering, and routing |
| Media and task accessories | Places and styles optional pills | Owns playback, progress, and task lists |
| Artwork colors | Uses `LiquidArtworkStyle` in Plain mode | Extracts or chooses the colors |
| Safe area and clearance | Reports metrics | Pads content and chooses `LiquidDockClearance` |
| Keyboard inset | Ignores it in dock height | Pads a scaffold bar, or lifts a stacked dock |
| Theme persistence | No | Yes |
| Controller lifetime | Creates and disposes an omitted controller | Disposes a supplied controller |

## `LiquidDock`

| Property | Default | Valid values | Notes |
| --- | --- | --- | --- |
| `items` | required | 2 to 5 `LiquidDockItem`s | Search is a destination only when it is in this list. |
| `controller` | null | one controller per dock | Null: dock creates and disposes. Non-null: caller disposes. |
| `style` | `LiquidDockStyle.glass` | `glass`, `plain` | Switching styles keeps selection and minimization preference. |
| `minimize` | null | `onScrollDown`, `disabled` | Null leaves the controller value unchanged after creation. A later change writes through. |
| `trailingLayout` | `compactWhenSelected` | `compactWhenSelected`, `unchanged` | `unchanged` hides the cluster when trailing content expands. |
| `theme` | null | a `LiquidDockTheme` | Null uses light or dark from ambient brightness. |
| `trailing` | null | any widget | Usually `LiquidSearchPill`. |
| `topAccessory` | null | any widget | Hidden when null. |
| `plainBuilder` | null | builder | Replaces only the Plain cluster. |
| `labelVisibility` | `whenExpanded` | `whenExpanded`, `always`, `iconsOnly` | Semantics always use the full label. |
| `clearance` | `reportSafeInset` | `reportSafeInset`, `includeSafeInset` | See safe areas below. |
| `scrollPolicy` | default policy | `LiquidDockScrollPolicy` | Used only when the dock creates the controller. |
| `hideClusterWhenKeyboardOpen` | true | bool | Hides the previous destination while the keyboard is open. |
| `hideTopAccessoryWhenKeyboardOpen` | false | bool | Keeps the accessory mounted. |
| `hidePlainNavigationWhenKeyboardOpen` | true | bool | A focused field inside the dock keeps the Plain bar visible. |
| `keyboardDismissLabel` | `Dismiss keyboard` | string | Spoken label. |
| `keyboardDismissIcon` | null | widget | Null draws the default glyph. |
| `keyboardDismissColor` | null | color | Null uses `theme.labelColor`. |
| `onChanged` | null | callback | Receives `LiquidDockSelection`. Fires for destination, trailing, and presentation changes. |
| `onMetrics` | null | callback | Receives `LiquidDockMetrics`. Pad content with `contentClearance`. |

## `LiquidDockItem`

| Property | Default | Notes |
| --- | --- | --- |
| `label` | required | Visible text and default semantics. |
| `icon` | required | Any widget. |
| `selectedIcon` | null | Falls back to `icon`. |
| `semanticLabel` | null | Falls back to `label`. |
| `id` | null | When set, a rebuilt list keeps selection by id. |

## `LiquidDockController`

| Property or method | Default | Notes |
| --- | --- | --- |
| `itemCount` | 3 | Must be 2 to 5. |
| `initialIndex` | 0 | Must be in range. |
| `initiallyCollapsed` | false | |
| `minimize` | `onScrollDown` | |
| `trailingLayout` | `compactWhenSelected` | |
| `scrollPolicy` | default policy | |
| `selectItem(index)` | | Selects a destination and clears trailing. |
| `selectTrailing({expanded})` | `expanded: false` | Does not change `selectedIndex`. |
| `clearTrailing()` | | Restores the previous destination. |
| `handleScroll(offset, delta)` | | Offset first, then delta. No-op after dispose. |
| `collapse()` / `expand()` | | Programmatic presentation. |
| `setMinimize` | | `disabled` clears a scroll collapse. |
| `dispose()` | | Required when the application created the controller. |

One controller attaches to one dock. A second attachment throws. Do not share a controller across docks. Do not use a global singleton.

`LiquidDockSelection` carries `selectedIndex`, `trailingSelected`, `trailingExpanded`, and `scrollCollapsed`.

## Scroll policy

| Field | Default |
| --- | --- |
| `collapseDelta` | 4 |
| `expandDelta` | 4 |
| `flingIgnoreDelta` | 120 |
| `collapseStartOffset` | 0 |
| `selectionLock` | 1200 ms |
| `expandLock` | 800 ms |

## Appearance and theme

Presets: `LiquidDockTheme.dark()`, `light()`, `opaqueDark()`, `opaqueLight()`, and `referenceDark()`. `forBrightness` returns the matching translucent preset. A null dock theme follows ambient brightness.

`referenceDark()` is optional. It is not the default.

Common tokens:

| Token | Dark default | Role |
| --- | --- | --- |
| `fillColor` / `fillOpacity` | `0xFF1C1C1E` / 0.62 | Surface fill |
| `selectedColor` / `unselectedColor` | `0xFF8EC8FF` / `0xC7FFFFFF` | Destination foreground |
| `labelColor` | `0xFFFFFFFF` | Labels and default search foreground |
| `indicatorColor` | translucent white | Selection indicator, independent of `selectedColor` |
| `barHeight` | 62 | Expanded cluster height |
| `iconSize` / `selectedIconSize` | 24 / 28 | Destination icons |
| `labelFontSize` | 11 | Destination labels |
| `maxWidth` | null | Null uses the parent width |
| `dockAlignment` | `bottomCenter` | Places a narrower dock |
| `compactIndicator` | `visible` | Minimized circle indicator |
| `compactGap` | 8 | Gap around a minimized middle accessory |
| `minimizeDuration` | 100 ms | Cluster resize |
| `indicatorDuration` | 300 ms | Selection movement |
| `opaque` or blur sigma 0 | false / 28 | Skips the backdrop filter |

`copyWith` keeps a nullable field when the argument is omitted. Pass null to clear `maxWidth`, indicator colors, or a surface override.

## Surface customization

`LiquidDockSurface` can override fill, opacity, blur, border, and shadow on `clusterSurface`, `trailingSurface`, or `topSurface`. `plated: false` shows the slot child without a dock plate.

A null `LiquidAccessoryStyle` leaves a built-in pill transparent so the dock plate shows. Set a fill when the pill should paint its own surface.

`LiquidDockAccessory(useDockSurface: false)` is for a custom child that already paints its background.

## Selection indicators and labels

Expanded navigation always paints the indicator. `compactIndicator: hidden` leaves the minimized circle uniform.

`labelVisibility.whenExpanded` hides visual labels in the compact cluster. `always` grows compact height so labels fit. `iconsOnly` paints icons and keeps the semantic label.

## Action spacing, icon sizing, and callbacks

| API | Default | Notes |
| --- | --- | --- |
| `LiquidAccessoryStyle.spacing` | 8 | Gap between leading, body, and the action group |
| `LiquidAccessoryStyle.actionSpacing` | null | Null uses `spacing` between consecutive actions |
| `LiquidAccessoryAction.spacing` | null | Overrides the gap before that action |
| `LiquidAccessoryAction.iconSize` | 24 | Primary constructor uses 34 |
| `LiquidMediaPill.playIconSize` | 34 | Play and pause glyph |
| `LiquidMediaPill.artworkExtent` | 36 | Artwork square |
| `LiquidMediaPill.placePrimaryLast` | false | True puts caller actions before play |
| `onPlayPause`, `onPressed`, action `onPressed` | null | Application callbacks. The package does not name the action. |
| `LiquidMediaPill.textScroll` | disabled | Opt-in title and subtitle scrolling. `whenActive` follows `playing`. |
| `LiquidAccessoryPill.textScroll` | disabled | Same configuration for a generic pill. |
| `LiquidAccessoryPill.textScrollActive` | false | Active flag for `whenActive`. Media pills pass `playing`. |

## Accessory text scrolling

| Field | Default | Notes |
| --- | --- | --- |
| `title` / `subtitle` | `disabled` | `disabled`, `whenOverflowing`, or `whenActive` |
| `speed` | 32 | Logical pixels per second |
| `initialDelay` | 1200 ms | Wait before the first scroll |
| `repeatDelay` | 1200 ms | Wait after a cycle returns to the start |
| `repeatGap` | 32 | Gap between the end of one copy and the next |

`LiquidAccessoryTextScroll.recommended` sets both lines to `whenActive`. Text that fits, a disabled policy, paused or inactive state, and reduced motion do not animate. Artwork, progress, and actions stay still.

`LiquidAccessoryScrollingText` uses the same defaults. Its `policy` defaults to `disabled`. `active` defaults to false. Null `reduceMotion` follows the ambient `MediaQuery`.

Secondary actions hide while minimized unless `showWhenMinimized` is true. `LiquidAccessoryAction.primary` stays visible.

## Search

| Property | Default | Notes |
| --- | --- | --- |
| `hint` | `Search` | |
| `autofocusOnSelect` | false | False is two-stage. True requests the keyboard when the field mounts. |
| `expandFullyOnFocus` | false | True uses `trailingLayout.unchanged` while focused. |
| `textController` / `focusNode` | null | Null: pill owns and disposes. Non-null: caller disposes. |

## Safe areas and content clearance

`Scaffold` places `bottomNavigationBar` at the bottom of the scaffold. It does not lift a custom bar above the home indicator. Material navigation bars pad themselves. Liquid Dock does that only with `includeSafeInset`.

`LiquidDockClearance.includeSafeInset` puts the inset inside the box. Clearance equals the box height. Use this when the dock is the scaffold bar or a stacked overlay and no ancestor reserves the inset.

`LiquidDockClearance.reportSafeInset` (default) leaves the bottom safe inset out of the dock box and adds it to `contentClearance`. Use this when an ancestor already placed the dock above the home indicator, and an `extendBody` scroll view still needs padding.

Do not combine a bottom `SafeArea` with `includeSafeInset`. Always pad important content with the latest `onMetrics` value. Do not hardcode a dock height.

`metrics.extent` is the settled box height. During animation the painted height moves toward that extent.

## Reduced motion and RTL

If `MediaQuery.disableAnimations` is true, minimize and indicator durations become zero. The dock jumps to the settled size.

Destination order, Search, and accessory actions follow the ambient text direction. The application does not reverse the item list for RTL.

## Keyboard

The dock ignores `viewInsets` in every layout. One owner lifts the dock.

- Standard `Scaffold.bottomNavigationBar`: leave `resizeToAvoidBottomInset` true so the body resizes. Pad the bar with `viewInsets.bottom`. The scaffold does not lift the bar. Do not also add `viewInsets` to the body padding.
- Stacked overlay: set `resizeToAvoidBottomInset` false and position the dock at `bottom: viewInsets.bottom`.

Keyboard dismiss hides the software keyboard and keeps Search selected. `LiquidSearchPillState.dismiss` restores the previous destination. See [guides/05-keyboard.md](guides/05-keyboard.md).

## Controller ownership and disposal

```dart
// Dock owns the controller.
LiquidDock(items: items)

// Application owns the controller.
final controller = LiquidDockController(itemCount: 3);
// ...
controller.dispose();
```

Dispose after removing the dock. `handleScroll` after dispose does nothing. Other controller methods throw `StateError`.
