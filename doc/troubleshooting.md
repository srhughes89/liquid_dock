# Troubleshooting

These mistakes showed up while integrating Liquid Dock into a real application. The explanations below stay application-agnostic.

## Template counter test after replacing `main.dart`

**Symptom.** `flutter test` fails with `MyApp isn't a class` after the dock example is pasted into a new project.

**Cause.** `flutter create` leaves a counter test that still pumps `MyApp`.

**Fix.** Replace or delete `test/widget_test.dart`. The dock example is a complete `main()`.

## Duplicate navigation renderers

**Symptom.** Two bars, two selection indicators, or taps that change one bar and leave the other behind.

**Cause.** The old `NavigationBar`, `BottomNavigationBar`, or custom dock is still in the tree beside `LiquidDock`.

**Fix.** Keep one bottom renderer. Drive the page from `LiquidDockController.selectedIndex` or `onChanged`.

## Incorrect safe-area handling

**Symptom.** The dock sits too high, too low, or content hides behind the home indicator.

**Cause.** The clearance mode does not match the host layout.

**Fix.**

- Dock in `Scaffold.bottomNavigationBar`: keep `clearance: LiquidDockClearance.reportSafeInset` (the default). The scaffold places the dock. Pad the body with `contentClearance`.
- Dock stacked over the body, with no ancestor reserving the inset: use `includeSafeInset`.

Do not add the bottom padding yourself on top of the reported clearance.

## Double keyboard insets

**Symptom.** Search jumps too far above the keyboard, or a blank band appears.

**Cause.** The dock is in `Scaffold.bottomNavigationBar`, and the application also adds `MediaQuery.viewInsets.bottom`.

**Fix.** Let the scaffold lift the bar. Add the keyboard inset only when the dock is stacked outside that slot. Liquid Dock does not add the inset to its height.

## Missing Search autofocus

**Symptom.** The first tap expands Search, but the keyboard does not open.

**Cause.** `LiquidSearchPill.autofocusOnSelect` defaults to `false`. That is a two-stage interaction: select, then tap the field.

**Fix.** Set `autofocusOnSelect: true` when the first tap should open the keyboard. After the keyboard hides, a tap anywhere in the expanded field requests focus again.

## Incorrect scroll forwarding

**Symptom.** The dock never minimizes, or it minimizes on the wrong gesture.

**Cause.** Scroll notifications are not forwarded, offset and delta are swapped, or a named-argument call is used. The API is positional:

```dart
controller.handleScroll(offset, delta);
```

**Fix.** Forward `ScrollUpdateNotification` offset and `scrollDelta`. Positive delta is downward. Do not invent a named `delta:` / `offset:` signature.

Also check that the same controller instance is passed to `LiquidDock` and used for `handleScroll`.

## Duplicate accessory surfaces

**Symptom.** A media or custom accessory looks like a pill inside another pill.

**Cause.** The child paints its own fill, and the dock also plates the slot.

**Fix.** Wrap the child in `LiquidDockAccessory(useDockSurface: false)` when it paints its own surface. Leave built-in pills unwrapped; a null pill style is transparent so the dock plate shows.

## Custom accessories ignoring minimized state

**Symptom.** A custom accessory overflows or keeps a wide layout after the dock minimizes.

**Cause.** The widget never reads `LiquidDockSlot.minimized`.

**Fix.**

```dart
final minimized = LiquidDockSlot.maybeOf(context)?.minimized ?? false;
```

Drop secondary labels or actions when `minimized` is true. Built-in pills already do this.

## Conflicting gesture callbacks

**Symptom.** Tapping play also opens the accessory page, or tapping an action selects a destination.

**Cause.** A parent `onPressed` and a child action both handle the same tap, or a custom accessory uses a gesture that also hits the dock.

**Fix.** Put page-open on the pill body (`onPressed`) and keep actions on `accessoryActions` or `actions`. Those actions are separate buttons. Do not wrap the whole dock in another tap handler.

## Hardcoded content clearance

**Symptom.** The last list row is hidden, or a large empty band remains after the accessory disappears.

**Cause.** The body uses a fixed bottom padding such as 80 or 120.

**Fix.** Store `metrics.contentClearance` from `onMetrics` and pad with that value. Clearance changes when an accessory appears, labels wrap, or the safe inset changes.
