# Plain and Liquid

`LiquidDockStyle.glass` is the floating Liquid dock. `LiquidDockStyle.plain` is a full-width traditional bar. Both use the same controller, destinations, and accessory slots.

Switching styles does not reset the selected destination or the stored minimization preference. Plain mode does not minimize.

![Plain light](../images/plain-light.png)

![Style switch](../images/style-switch.gif)

## Example

Complete file: `example/lib/guides/plain_and_liquid.dart`.

```dart
LiquidDock(
  controller: _controller,
  style: _style, // LiquidDockStyle.glass or LiquidDockStyle.plain
  items: const [
    LiquidDockItem(label: 'Home', icon: Icon(Icons.home_outlined)),
    LiquidDockItem(
      label: 'Library',
      icon: Icon(Icons.library_music_outlined),
    ),
    LiquidDockItem(label: 'Create', icon: Icon(Icons.add)),
  ],
)
```

Keep one `LiquidDock`. Do not also leave a `NavigationBar` or a second dock on screen.

The application chooses the style. Liquid Dock does not persist that choice.

Next: [Scroll minimization](03-scroll-minimization.md).
