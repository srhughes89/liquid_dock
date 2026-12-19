# Media accessories

`LiquidMediaPill` shows artwork, a title, a subtitle, and play/pause. The application owns the player.

![Media expanded](../images/media-expanded.png)

![Media minimized](../images/media-minimized.png)

![Media minimize](../images/media-minimize.gif)

```dart
LiquidMediaPill(
  artwork: const ColoredBox(color: Color(0xFFCC6A32)),
  title: 'Evening session',
  subtitle: 'North hall',
  playing: _playing,
  placePrimaryLast: true,
  onPlayPause: () => setState(() => _playing = !_playing),
  onPressed: openNowPlaying,
  accessoryActions: [
    LiquidAccessoryAction(
      icon: const Icon(Icons.add),
      label: 'Add',
      onPressed: addToLibrary,
    ),
  ],
)
```

- `playing` and `onPlayPause` come from the application.
- Secondary actions hide when the dock is minimized unless `showWhenMinimized` is true.
- `LiquidAccessoryAction.primary` stays visible while minimized.
- `placePrimaryLast: true` puts caller actions before play and pause.
- `LiquidAccessoryStyle.spacing` defaults to 8. `actionSpacing` null uses that same gap. `LiquidAccessoryAction.spacing` overrides one gap.

Complete file: `example/lib/guides/media.dart`.

Next: [Artwork-derived Plain colors](07-artwork-colors.md).
