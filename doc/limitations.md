# Known limitations

These limits apply to the current unpublished `0.0.1` library.

- The package is not on pub.dev. Installation uses the private Git repository or a local path.
- Destinations are limited to 2 through 5.
- Liquid Dock does not own routing, search results, playback, artwork color extraction, or settings persistence.
- The dock does not attach itself to a scroll view. The application forwards `handleScroll(offset, delta)`.
- The dock does not add the keyboard inset. A scaffold resizes its body and does not lift `bottomNavigationBar`. The application pads that bar, or lifts a stacked dock.
- Search `autofocusOnSelect` defaults to false.
- Plain mode does not minimize.
- `LiquidArtworkStyle` is used in Plain mode and ignored in Liquid mode. The library does not sample artwork pixels.
- Physical iPhone, iPad, tablet layout, LIVE stream, sleep-timer, a tablet support matrix, screen readers, Windows, Linux, and performance budgets are not claimed.
- Backdrop blur can differ by platform and browser.
- The playground Settings menu is example chrome. It is not a package API.
