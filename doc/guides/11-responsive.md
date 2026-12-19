# Phone, tablet, and desktop

The same dock works at different widths. `LiquidDockTheme.maxWidth` limits a wide window. `dockAlignment` places that narrower dock. The default alignment is `Alignment.bottomCenter`.

![Tablet](../images/tablet.png)

![Desktop](../images/desktop.png)

```dart
final width = MediaQuery.sizeOf(context).width;
final theme = width >= 900
    ? const LiquidDockTheme.dark().copyWith(maxWidth: 420)
    : width >= 600
    ? const LiquidDockTheme.dark().copyWith(maxWidth: 520)
    : const LiquidDockTheme.dark();

LiquidDock(
  controller: _controller,
  theme: theme,
  items: items,
)
```

A null `theme` follows the ambient brightness. The application chooses breakpoints. Liquid Dock does not switch to a side rail.

Complete file: `example/lib/guides/responsive.dart`.

Physical tablet layout is not a claimed support matrix. The playground screenshots show the dock on wider windows.

Next: [Migrating existing navigation](12-migration.md).
