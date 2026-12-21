# Troubleshooting

These mistakes showed up while integrating Liquid Dock into a real application. The explanations below stay application-agnostic.

## Template counter test after replacing `main.dart`

**Symptom.** `flutter test` fails with `MyApp isn't a class` after the dock example is pasted into a new project.

**Cause.** `flutter create` leaves a counter test that still pumps `MyApp`.

**Fix.** Replace or delete `test/widget_test.dart`. The dock example is a complete `main()`.

## Duplicate navigation renderers

**Symptom.** Two bars, two selection indicators, or taps that change one bar and leave the other behind.

**Cause.** The old `NavigationBar`, `BottomNavigationBar`, or custom dock is still in the tree beside `LiquidDock`.

**Fix.** Keep one bottom renderer. Drive the page from `LiquidDockController.selectedIndex` or `onChanged`. Ignore `onChanged` callbacks that only change presentation. See [Presentation changes reported by onChanged](#presentation-changes-reported-by-onchanged).

## Presentation changes reported by onChanged

**Symptom.** Scrolling, minimizing, or expanding the dock pops a nested page, reloads the current destination, or resets an inner navigator.

**Cause.** `LiquidDock.onChanged` fires whenever the controller notifies listeners. That includes destination selection, trailing Search selection, Search expansion, and scroll collapse or expand. `LiquidDockSelection` carries `selectedIndex`, `trailingSelected`, `trailingExpanded`, and `scrollCollapsed`. A minimize or expand callback can keep the same `selectedIndex`.

**Fix.** Change the page or nested route only when the selected destination or trailing Search selection changes. If `selectedIndex` and `trailingSelected` are unchanged, leave the current route alone. Re-selecting the current destination can still pop nested pages when that is the application's existing tab behavior.

```dart
onChanged: (selection) {
  if (selection.selectedIndex == _pageIndex &&
      selection.trailingSelected == _searchSelected) {
    return;
  }
  // Switch the destination or open Search.
}
```

## Incorrect safe-area handling

**Symptom.** The dock sits too close to the home indicator or system gesture bar, sits too high, or content hides behind the dock.

**Cause.** `Scaffold` lays `bottomNavigationBar` at the bottom of the scaffold. It does not lift a custom bar above the home indicator. Material `NavigationBar` and `BottomNavigationBar` pad themselves. Liquid Dock adds that inset to its box only when `clearance` is `includeSafeInset`. The default `reportSafeInset` leaves the inset out of the box and adds it to `contentClearance`.

**Fix.**

- Custom dock in `Scaffold.bottomNavigationBar`, with no ancestor reserving the inset: use `clearance: LiquidDockClearance.includeSafeInset`. Pad the body with `contentClearance`.
- Dock stacked over the body, with no ancestor reserving the inset: use `includeSafeInset`.
- Ancestor already reserved the inset, for example a bottom `SafeArea`: `reportSafeInset` is enough. Inside that ancestor, `MediaQuery.padding.bottom` is usually zero.

Do not wrap the dock in a bottom `SafeArea` and also use `includeSafeInset`. Do not add the bottom padding yourself on top of the reported clearance.

## Double keyboard insets

**Symptom.** Search jumps too far above the keyboard, or a blank band appears.

**Cause.** The keyboard inset was applied twice, or it was not applied to the dock at all.

**Fix.** Scaffold resizes the body. It does not lift `bottomNavigationBar`. If the dock is in that slot, pad the bar with `viewInsets.bottom` and do not also pad the body with the keyboard inset. If the dock is stacked, set `resizeToAvoidBottomInset` false and add the inset once. Liquid Dock does not add the inset to its height. See [guides/05-keyboard.md](guides/05-keyboard.md).

## Search field hidden behind the keyboard

**Symptom.** Search opens, the keyboard appears, and the field is covered.

**Cause.** The dock is in `Scaffold.bottomNavigationBar` with no keyboard padding. Flutter 3.50 leaves that bar at the bottom of the scaffold.

**Fix.** Pad the bar with `MediaQuery.viewInsetsOf(context).bottom`. See `example/lib/guides/keyboard.dart`.

## Keyboard dismiss leaves Search open

**Symptom.** The software keyboard hides, but Search stays selected.

**Cause.** Keyboard dismiss and Search dismiss are different actions.

**Fix.** The dock keyboard-dismiss control hides the keyboard and keeps Search selected. Call `LiquidSearchPillState.dismiss`, select a destination, or call `clearTrailing` to leave Search. The field's trailing mark clears the query. It does not leave Search.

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
