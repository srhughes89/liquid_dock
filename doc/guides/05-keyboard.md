# Keyboard focus, dismissal, reopening, and query handling

The dock does not add the keyboard inset to its height. A `Scaffold` already lifts `bottomNavigationBar`. Do not add `MediaQuery.viewInsets` on top of that.

## Focus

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

- Submit can unfocus without clearing the query.
- Clear empties the field and keeps Search selected.
- Dismiss restores the previous destination.
- After the keyboard hides, a tap anywhere in the expanded field requests focus again.

`hideClusterWhenKeyboardOpen` defaults to true and hides the previous destination while the keyboard is open. `hideTopAccessoryWhenKeyboardOpen` defaults to false. Set it true when a media or task accessory should leave with the keyboard. The accessory stays mounted.

Plain navigation hides while the keyboard is open unless a field inside the dock is focused, or `hidePlainNavigationWhenKeyboardOpen` is false.

## Query handling

`onChanged` and `onSubmitted` report text. They do not search. Keep the query in application state and rebuild the results.

Complete file: `example/lib/guides/keyboard.dart`.

The application owns the query, the results, and any extra keyboard padding for a stacked dock. Liquid Dock owns Search presentation and the keyboard-dismiss control.

Next: [Media accessories](06-media.md).
