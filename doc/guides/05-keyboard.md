# Keyboard focus, dismissal, reopening, and query handling

![Search with the keyboard open](../images/search-keyboard.png)

![Keyboard dismissed while Search stays selected](../images/keyboard-dismissed.png)

Liquid Dock never adds the keyboard inset to its height. Flutter 3.50 also does not lift `Scaffold.bottomNavigationBar` when the keyboard is reported as `viewInsets`. The body can resize. The bar stays at the bottom of the scaffold and can sit behind the keyboard. The application lifts the dock once.

These results come from `example/lib/guides/keyboard.dart`, `example/lib/guides/stacked_keyboard.dart`, and `example/test/keyboard_layout_test.dart`.

## Standard Scaffold integration

Put `LiquidDock` in `Scaffold.bottomNavigationBar`. Leave `resizeToAvoidBottomInset` at its default `true` so the body stays above the keyboard. Pad the bar with the keyboard inset:

```dart
final keyboard = MediaQuery.viewInsetsOf(context).bottom;

Scaffold(
  body: results,
  bottomNavigationBar: Padding(
    padding: EdgeInsets.only(bottom: keyboard),
    child: LiquidDock(
      controller: _controller,
      clearance: LiquidDockClearance.includeSafeInset,
      items: items,
      trailing: LiquidSearchPill(
        textController: _query,
        focusNode: _focus,
        autofocusOnSelect: true,
        onSubmitted: (_) => _focus.unfocus(),
        onDismiss: () => setState(() {}),
      ),
    ),
  ),
)
```

Use `clearance: LiquidDockClearance.includeSafeInset` unless an ancestor already reserved the home-indicator inset. Pad the body with `metrics.contentClearance` from `onMetrics`. Do not also add `viewInsets` to that body padding. The scaffold already resized the body, and the bar padding already lifted the dock.

Complete file: `example/lib/guides/keyboard.dart`.

## Custom overlay or stacked integration

If the dock is stacked over the body, the scaffold will not lift it. Set `resizeToAvoidBottomInset: false` and add the keyboard inset once:

```dart
final keyboard = MediaQuery.viewInsetsOf(context).bottom;

Scaffold(
  resizeToAvoidBottomInset: false,
  body: Stack(
    children: [
      ListView(padding: EdgeInsets.only(bottom: _clearance + keyboard)),
      Positioned(
        left: 0,
        right: 0,
        bottom: keyboard,
        child: LiquidDock(
          clearance: LiquidDockClearance.includeSafeInset,
          ...
        ),
      ),
    ],
  ),
)
```

Complete file: `example/lib/guides/stacked_keyboard.dart`.

The playground uses this stacked layout. A normal application can keep `bottomNavigationBar` if it pads that slot.

## Safe-area handling

| Layout | Clearance | Who places the dock above the home indicator |
| --- | --- | --- |
| `Scaffold.bottomNavigationBar`, no ancestor inset | `includeSafeInset` | The dock box |
| Stacked overlay | `includeSafeInset` | The dock box |
| Ancestor already reserved the inset | `reportSafeInset` | The ancestor |

`Scaffold` does not lift a custom `bottomNavigationBar` above the home indicator. Do not add the bottom safe inset again on top of `contentClearance`.

## Single keyboard inset ownership

| Layout | Who lifts the dock | Do not also |
| --- | --- | --- |
| Standard Scaffold | Application, by padding `bottomNavigationBar` with `viewInsets.bottom` | Add `viewInsets` to the body padding |
| Stacked overlay | Application, with `bottom: viewInsets.bottom` | Leave `resizeToAvoidBottomInset` true |

Liquid Dock ignores `viewInsets` in both layouts. Scaffold resizes the body. It does not move the bar.

## Content clearance

Pad important content with the latest `onMetrics` value. In a stacked layout, add the keyboard inset to that padding as well, because the body is not resized by the scaffold.

In the standard Scaffold layout, `contentClearance` is enough. The scaffold has already shortened the body.

## Keyboard dismissal versus exiting Search

These are different actions.

- The dock keyboard-dismiss control hides the software keyboard. Search stays selected and the query stays in the field.
- Submit can unfocus without leaving Search.
- Clear empties the field and keeps Search selected.
- Search dismiss (`LiquidSearchPillState.dismiss`, selecting a destination, or `clearTrailing`) restores the previous destination and leaves Search. The expanded field's trailing mark clears the query. It does not leave Search.
- After the keyboard hides, a tap anywhere in the expanded field requests focus again.

`hideClusterWhenKeyboardOpen` defaults to true. `hideTopAccessoryWhenKeyboardOpen` defaults to false. Plain navigation hides while the keyboard is open unless a field inside the dock is focused, or `hidePlainNavigationWhenKeyboardOpen` is false.

## Focus and query handling

```dart
LiquidSearchPill(
  textController: _query,
  focusNode: _focus,
  autofocusOnSelect: true,
  onChanged: (_) => setState(() {}),
  onSubmitted: (_) => _focus.unfocus(),
  onClear: () => setState(() {}),
  onDismiss: () => setState(() {}),
)
```

`autofocusOnSelect` defaults to false. `onChanged` and `onSubmitted` report text. They do not search.

The application owns the query, the results, and keyboard positioning. Liquid Dock owns Search presentation and the keyboard-dismiss control.

Next: [Media accessories](06-media.md).
