# Scroll minimization

Liquid mode can minimize after a downward scroll and expand after an upward scroll. The application forwards scroll samples. Liquid Dock does not attach itself to a scroll view.

![Minimized Liquid dock](../images/glass-minimized.png)

![Scroll minimization](../images/scroll-minimize.gif)

## Forwarding

```dart
NotificationListener<ScrollNotification>(
  onNotification: (notification) {
    if (notification is ScrollUpdateNotification) {
      _controller.handleScroll(
        notification.metrics.pixels,
        notification.scrollDelta ?? 0,
      );
    }
    return false;
  },
  child: ListView.builder(
    itemCount: 40,
    itemBuilder: (context, index) => ListTile(title: Text('Row ${index + 1}')),
  ),
)
```

`handleScroll` takes offset first, then delta:

```dart
controller.handleScroll(offset, delta);
```

Positive delta is a downward scroll and can collapse. A negative delta past the expand threshold expands at any offset. Returning to the start offset also expands.

Defaults:

- Collapse when `delta > 4` and `offset > 0`.
- Expand when collapsed and (`offset <= 0` or `delta < -4`).
- Ignore `delta.abs() >= 120`.
- Ignore samples during the selection lock (1200 ms) and expand lock (800 ms).

Set `minimize: LiquidDockMinimize.disabled` to ignore scroll. `collapse()` can still minimize on purpose.

Plain mode suspends minimization. Returning to Liquid restores the stored collapsed state.

Complete file: `example/lib/guides/scroll_minimization.dart`.

The application owns the scrollable and the forwarding. Liquid Dock owns the thresholds and the animation.

Next: [Search](04-search.md).
