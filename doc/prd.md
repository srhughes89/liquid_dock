# Product requirements

## Product

Liquid Dock is a reusable Flutter dock for open-source distribution. The first stable release must be usable in more than one real application. The example application does not count as one of those applications.

## Initial release

- Glass and plain navigation on the same item list.
- Runtime switching between those styles.
- Scroll minimization, a disabled-minimization mode, and programmatic expand and collapse.
- Two to five destinations, each with a label and an optional selected icon.
- One trailing accessory slot and one top accessory slot.
- Trailing selection that is not a destination index.
- Optional Search and media accessories supplied later as package widgets, without hardcoding Search into the controller.
- Theme, light and dark appearance, RTL, semantics, keyboard activation, reduced motion, and an opaque fallback.
- Safe-area and content-clearance reporting.
- Public API documentation and an interactive example.

## Deferred

Native iOS 26 embedding, custom refraction shaders, drag-to-select, icon magnification, an accessory registry, overflow priority, automatic quality adaptation, advanced badges, and a scaffold replacement.

## Accessibility bar

- Labels scale with text and may use two lines before ellipsis.
- Compact mode may hide the visual label. The semantic label stays complete.
- Each destination target is at least 48 logical pixels, growing with text scale up to 64.
- The selected destination is exposed as selected.
- Enter and Space activate a focused destination.
- Reduced motion uses zero-duration motion tokens.
- RTL reverses the row.
- Opaque theme presets exist for high-contrast and blur-free rendering.

Clipped label text is not an accepted limitation.
