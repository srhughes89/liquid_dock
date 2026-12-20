# Search

Search can be a trailing control or an ordinary destination. Those are different layouts.

![Search expanded](../images/search-expanded.png)

![Search expand](../images/search-expand.gif)

![Search and keyboard](../images/search-keyboard.gif)

## Trailing Search

Put `LiquidSearchPill` in `trailing`. It is not a destination index. `selectedIndex` stays on the previous item while Search is open.

```dart
LiquidDock(
  controller: _controller,
  items: items,
  trailing: LiquidSearchPill(
    textController: _query,
    hint: 'Find a recording',
    autofocusOnSelect: true,
    onChanged: (value) {},
  ),
)
```

`autofocusOnSelect` defaults to `false`. The first tap then selects Search and expands the field. A later tap in the field requests the keyboard. Set `autofocusOnSelect: true` when the first tap should open the keyboard.

If the dock sits in `Scaffold.bottomNavigationBar`, pad that slot with `MediaQuery.viewInsetsOf(context).bottom`. The scaffold resizes the body. It does not lift the bar. See [Keyboard and query handling](05-keyboard.md).

Plain mode paints trailing Search as another destination cell. It does not expand into a field.

## Search as a destination

Put Search in `items` and leave `trailing` null. The application shows its own search page for that index. Do not also keep a trailing Search pill unless both are intentional.

## Ownership

- Pass `textController` when the application needs the query. Dispose that controller.
- Omit it and the pill creates and disposes its own.
- Filtering and results stay in the application.

Complete file: `example/lib/guides/search.dart`.

Next: [Keyboard and query handling](05-keyboard.md).
