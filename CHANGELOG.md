# Changelog

## 0.0.1

Unpublished.

- Plain and glass renderers share destinations, slots, and metrics.
- Glass uses a clipped backdrop filter. Opaque themes and a zero blur sigma skip it.
- Selection, collapse, and accessory width animate. Reduced motion jumps.
- Scroll minimization can be disabled without blocking `collapse()`.
- Label visibility can keep compact labels, hide them, or show them only while expanded.

- Public models for items, style, minimization, trailing layout, theme, and metrics.
- `LiquidDockController` with per-instance ownership, scroll minimization, and trailing selection.
- Foundation `LiquidDock` surface, semantics, keyboard activation, and an example shell.
- The example insets readable content with `onMetrics` and still lets color scroll under the glass.
- Search and Now Playing widgets are not in this version.
