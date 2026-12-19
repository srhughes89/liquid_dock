# Artwork-derived Plain accessory colors

Liquid Dock does not read pixels from artwork. The application extracts or chooses colors and passes a `LiquidArtworkStyle`.

Plain mode uses those colors. Liquid mode ignores them, so the same accessory can stay attached while the user switches styles.

```dart
const artwork = LiquidArtworkStyle(
  background: Color(0xFF3A2418),
  foreground: Color(0xFFF4E6D8),
  accent: Color(0xFFE8A15A),
);

LiquidDock(
  style: LiquidDockStyle.plain,
  items: items,
  topAccessory: const LiquidMediaPill(
    artwork: ColoredBox(color: Color(0xFFCC6A32)),
    title: 'Evening session',
    subtitle: 'North hall',
    artworkStyle: artwork,
  ),
)
```

Missing fields fall back to the dock theme. The application owns extraction, caching, and contrast checks.

Complete file: `example/lib/guides/artwork_colors.dart`.

Next: [Progress accessories](08-progress.md).
