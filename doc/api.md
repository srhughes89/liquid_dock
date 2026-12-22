# Public API contract

This contract is the foundation freeze for 0.0.1. Renderer details can change in a later minor version. The selection and ownership rules below are stable unless a major version says otherwise.

## Items

```dart
const LiquidDockItem(
  label: 'Home',
  icon: Text('H'),
  selectedIcon: Text('H'),
  semanticLabel: 'Home',
);
```

`semanticsLabel` is `semanticLabel` when set, otherwise `label`.

## Controller

```dart
final controller = LiquidDockController(
  itemCount: 3,
  minimize: LiquidDockMinimize.onScrollDown,
  trailingLayout: LiquidDockTrailingLayout.compactWhenSelected,
);

controller.selectItem(1);
controller.selectTrailing(expanded: true);
controller.setTrailingExpanded(false);
controller.clearTrailing();
controller.handleScroll(40, 12);
controller.collapse();
controller.expand();
controller.setMinimize(LiquidDockMinimize.disabled);
```

`LiquidDockSelection` carries `selectedIndex`, `trailingSelected`, `trailingExpanded`, and `scrollCollapsed`. `onChanged` reports that value after destination selection and after presentation changes such as minimize, expand, and Search expansion.

`clusterPresentation` is `expanded`, `compact`, or `hidden`. Scroll collapse produces `compact`. `LiquidDockTrailingLayout.compactWhenSelected` also produces `compact` while the trailing slot is selected, including when that slot is expanded: the previous destination stays as a circle and the trailing content takes the remaining width. `LiquidDockTrailingLayout.unchanged` is the case that hides the cluster and gives the expanded trailing content the whole row. Search is a trailing accessory when the app puts it there. It is not a destination index unless the app also puts it in `items`.

## Scroll

Defaults: collapse when `delta > 4` and `offset > 0`; ignore `delta.abs() >= 120`; expand when collapsed and either `offset <= 0` or `delta < -4`. Upward movement past that threshold expands at any scroll position. A delta of 4 or less does not collapse or expand.

A selection locks scroll minimization for 1200 ms. `expand()` locks it for 800 ms. Tests inject the clock.

`handleScroll` after `dispose` does nothing. Other methods throw `StateError` after disposal.

## Widget

```dart
LiquidDock(
  controller: controller,
  style: LiquidDockStyle.glass,
  minimize: LiquidDockMinimize.onScrollDown,
  items: items,
  topAccessory: const SizedBox(height: 28),
  trailing: const Text('Action'),
  plainBuilder: (context, scope) => Text(scope.items[scope.selectedIndex].label),
  onMetrics: (metrics) {},
)
```

A null `controller` is created and disposed by the widget. A supplied controller is not disposed by the widget. Replacing it detaches the old controller. Attaching one controller to two docks throws.

A null `minimize` does not overwrite the controller after the first build. A later non-null change writes through.

## Theme

`LiquidDockTheme.dark()`, `.light()`, `.opaqueDark()`, `.opaqueLight()`, and `.referenceDark()` are constructors. `LiquidDockTheme.forBrightness` returns the matching translucent preset. This is not a Material `ThemeExtension`.

`dark` and `light` are the general-purpose defaults. Their selected color is not a product blue. The dark indicator is a neutral translucent fill with a hairline border, inset from the cluster so it nearly fills the slot. `referenceDark` is an optional preset with selected color `0xFF187DBF`, a darker glass fill, and the same indicator treatment. `maxWidth` limits the dock inside its parent. Null uses the parent width. `dockAlignment` places a narrower dock. The default is `Alignment.bottomCenter`.

`opaque`, or a blur sigma of zero, paints a solid fill and skips the backdrop filter. Glass samples one clipped backdrop filter per surface. The glass and the content clip to the rounded surface. The shadow stays outside that clip and follows the same outline. Plain rendering skips the filter, paints `fillColor` at full opacity, and keeps a full-width bar. A plain top accessory stays above that bar when the cluster is compact. A liquid top accessory moves into the gap between the compact destination and the trailing control, and the top slot is then left out of `metrics.extent` so the reported height matches the painted box.

## Metrics

```dart
final metrics = LiquidDockMetrics.resolve(
  theme: const LiquidDockTheme.light(),
  presentation: controller.clusterPresentation,
  topAccessoryVisible: true,
  bottomSafeInset: MediaQuery.paddingOf(context).bottom,
  textScaler: MediaQuery.textScalerOf(context),
  labelVisibility: LiquidDockLabelVisibility.whenExpanded,
);
```

`metrics.extent` is the settled box height. `metrics.contentClearance` is the space the body should keep free. During an animation the painted height moves toward that extent.

`onMetrics` reports that clearance after layout. Pad important content by it. Decorative content can keep drawing under the dock so the glass has a background to sample. The playground catalog can keep scrolling under the dock and insets only the list that must stay readable.

## Rendering

`LiquidDockLabelVisibility.whenExpanded` paints labels only while the cluster is expanded. `always` reserves label space in the compact cluster so the text is not clipped. `iconsOnly` hides the visual label and keeps the semantic label.

Plain mode places a trailing widget in the continuous bar as another destination cell. A generic trailing action keeps its own callback and does not change `selectedIndex`. Search paints its own Plain cell and does not expand into a field. Liquid mode keeps the trailing control as a separate floating slot.

Changing `style` does not reset `selectedIndex` or `scrollCollapsed`. Collapse, expand, and trailing width animate unless reduced motion is on, in which case the duration is zero.

`LiquidDockMinimize.disabled` ignores scroll. `collapse()` can still collapse the dock, and later scroll events do not expand that collapse.

Pass `selectedColor` to match a product palette. The indicator color stays independent of that foreground. Slot widths animate in pixels and each frame is scaled into the current row, so a parent resize or a slot appearing mid-transition cannot leave a child wider than the row.

`compactIndicator` defaults to `visible`, so a minimized destination draws the same indicator used while expanded. `hidden` leaves that circle uniform. The expanded indicator is unchanged. `compactGap` insets the minimized middle accessory from the neighboring circles. The default is 8.

`LiquidDockItem.id` is optional. When it is set, replacing the destination list keeps the selected item by that value instead of by index. Items without an id keep the previous index behavior. The dock does not assign a meaning to any id.

`referenceDark()` stays public. It is an optional saturated-blue preset (`selectedColor` `0xFF187DBF`, fill opacity 0.58). It is not a brand default and not required. `dark()` and `light()` remain the general-purpose presets.

`keyboardDismissColor` paints the default keyboard glyph. Null uses `labelColor`, the same foreground an unset search control uses. It does not use `selectedColor`. A replacement `keyboardDismissIcon` keeps its own color.

Nullable styling fields on `copyWith` — including `LiquidDockTheme.maxWidth`, indicator colors, surface overrides, `LiquidAccessoryStyle`, `LiquidDockSurface`, and `LiquidArtworkStyle` — keep the current value when the argument is omitted. Pass null to clear that field. The default argument is `liquidDockUnset`, so a clear is explicit.

## Accessories

`LiquidAccessoryPill`, `LiquidMediaPill`, and `LiquidSearchPill` are optional. Any widget can occupy either slot. See `doc/accessories.md` for the layout matrix, controller ownership, and focus rules.

`LiquidAccessoryStyle.spacing` separates the leading widget, the body, and the action group. `LiquidAccessoryStyle.actionSpacing` separates consecutive actions. When `actionSpacing` is null, actions use `spacing`. `LiquidAccessoryAction.spacing` overrides the gap before that action. These values apply to any number of actions on media and generic pills in Plain and Liquid.

```dart
LiquidDock(
  controller: controller,
  items: items,
  topAccessory: LiquidMediaPill(
    title: 'Evening session',
    subtitle: 'North hall',
    playing: playing,
    onPlayPause: togglePlayback,
  ),
  trailing: LiquidSearchPill(
    textController: searchText,
    focusNode: searchFocus,
    hint: 'Find a recording',
    onChanged: (value) {},
    onSubmitted: (value) {},
  ),
)
```

A game, mission, or cart accessory is an `LiquidAccessoryPill` or another widget the application builds. The package does not define those types.

`LiquidAccessoryPill.textScroll` and `LiquidMediaPill.textScroll` default to disabled ellipsis. `LiquidAccessoryTextScrollPolicy` is `disabled`, `whenOverflowing`, or `whenActive`. Title and subtitle policies are independent. Media `whenActive` follows `playing`. A generic pill uses `textScrollActive`. The pills own the ticker. Reduced motion keeps the ellipsis. Semantics keep the complete title.

`LiquidAccessoryScrollingText` is the same line widget the pills use. A custom Now Playing bar can place it without creating an animation controller. The default policy is disabled. `whenActive` uses the caller `active` flag. Speed, delays, and gap default to the accepted values. Omit `reduceMotion` to follow `MediaQuery.disableAnimations`.

```dart
LiquidMediaPill(
  title: 'Evening session from the north hall archive',
  playing: playing,
  onPlayPause: togglePlayback,
  textScroll: LiquidAccessoryTextScroll.recommended,
)

LiquidAccessoryPill(
  title: 'North pier survey of the outer breakwater',
  textScroll: LiquidAccessoryTextScroll.recommended,
  textScrollActive: missionRunning,
)

LiquidAccessoryScrollingText(
  text: 'Evening session from the north hall archive',
  policy: LiquidAccessoryTextScrollPolicy.whenOverflowing,
  style: titleStyle,
)
```

`progress` is a determinate horizontal bar. `progressIndicator` adds a ring, center text, indeterminate motion, colors, stroke, extent, and separate visibility for Plain, expanded Liquid, and minimized Liquid. The value and any center text belong to the application.

`LiquidDockSlot` reports `style`, `minimized`, `keyboardVisible`, `reduceMotion`, `maxWidth`, `maxHeight`, and `theme`. `LiquidDockAccessory` asks the dock to paint the Plain or glass surface, or to leave the surface to the child. Omit it and Liquid slots stay plated while Plain slots stay unplated, which is how the built-in pills avoid a second background.

Search does not change `selectedIndex`. `LiquidSearchPillState.dismiss` restores the previous destination. Omit `textController` or `focusNode` and the pill owns that object. Supply one and the application owns it. A tap anywhere in the expanded field requests focus and shows the software keyboard.

The dock ignores the keyboard inset. A scaffold resizes its body and does not lift `bottomNavigationBar`. The application pads that bar, or lifts a stacked dock, with `viewInsets`. Keyboard dismiss hides the keyboard and keeps Search selected. Search dismiss restores the previous destination. `hideClusterWhenKeyboardOpen` hides the previous destination while the keyboard is open and restores it with the collapsing inset. `hideTopAccessoryWhenKeyboardOpen` hides the top accessory for that same interval and keeps it mounted. Plain navigation hides, along with its accessory, while the software keyboard is open unless a focused field is inside the dock or `hidePlainNavigationWhenKeyboardOpen` is false. Hiding keeps the selection and accessory state, and the reported clearance drops so the page does not keep a blank band.

`LiquidDockStyle.plain` is the traditional full-width bar. `LiquidDockStyle.glass` is the floating dock. Switching styles does not reset selection or the minimization preference.
