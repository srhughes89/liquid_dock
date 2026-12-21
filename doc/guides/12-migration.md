# Migrating existing navigation

Replace the old bar. Keep the application's page switch.

1. Add the Git dependency from the [README](../../README.md#install).
2. Create one `LiquidDockController` with the same destination count, from 2 to 5.
3. Put `LiquidDock` in `Scaffold.bottomNavigationBar`.
4. Remove `NavigationBar`, `BottomNavigationBar`, or a custom bar.
5. Drive the page from `controller.selectedIndex`, or from `onChanged`. Ignore callbacks that only change `scrollCollapsed` or `trailingExpanded`.
6. Forward scroll if Liquid minimization is wanted.
7. Pad content with `onMetrics` clearance.
8. If Search can open the keyboard, pad `bottomNavigationBar` with `viewInsets.bottom`. The scaffold resizes the body. It does not lift the bar.
9. Use `includeSafeInset` unless an ancestor already reserved the home-indicator inset. The scaffold does not lift a custom bar above that inset.

```dart
bottomNavigationBar: LiquidDock(
  controller: _controller,
  clearance: LiquidDockClearance.includeSafeInset,
  onChanged: (selection) {
    // Route only when the destination or trailing Search selection changes.
    // Minimize and expand keep the same selectedIndex.
  },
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

Do not render the old bar and Liquid Dock together. Do not keep a second search field that fights `LiquidSearchPill` for focus.

Complete file: `example/lib/guides/migration.dart`.

If something looks doubled, inset twice, or ignores scroll, see [Troubleshooting](../troubleshooting.md).
