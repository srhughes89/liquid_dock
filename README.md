# Liquid Dock

Liquid Dock is a Flutter bottom dock with a frosted-glass presentation, a plain presentation, scroll minimization, and two accessory slots.

Version 0.0.1 is the unpublished package foundation. It owns navigation state, layout metrics, and a solid surface. The glass renderer, Search pill, and media pill are later milestones.

## Install

```yaml
dependencies:
  liquid_dock:
    path: ../liquid_dock
```

The package is not on pub.dev. Publishing requires a separate approval.

## Use

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_dock/liquid_dock.dart';

final controller = LiquidDockController(itemCount: 3);

Widget buildDock() {
  return LiquidDock(
    controller: controller,
    items: const [
      LiquidDockItem(label: 'Home', icon: Text('H')),
      LiquidDockItem(label: 'Library', icon: Text('L')),
      LiquidDockItem(label: 'Create', icon: Text('C')),
    ],
    trailing: Text('Action'),
    onTrailingPressed: () {
      if (controller.trailingSelected) {
        controller.clearTrailing();
      } else {
        controller.selectTrailing(expanded: true);
      }
    },
  );
}
```

The application owns routing, persistence, search, and playback. Pass a scroll notification's delta and offset to `controller.handleScroll`.

## What this version includes

- Navigation items, selection, and an independent trailing selection.
- Scroll minimization that can be disabled without blocking a manual collapse.
- One trailing slot and one top slot.
- Glass and plain styles. The glass style is a solid theme fill until the renderer lands.
- Light, dark, and opaque theme presets.
- Metrics for safe area, large text, and content clearance.
- Keyboard activation, semantics, RTL ordering, and reduced-motion durations.

## What it does not include

Native iOS plugins, refraction shaders, drag-to-select, icon magnification, a general accessory registry, notification badges, and a scaffold replacement.

## Requirements

Dart `^3.14.0` and Flutter `>=3.50.0`. Those are the versions exercised by the tests on the development machine. Broader support is not claimed.

## License

MIT. See `LICENSE`, `NOTICE`, and `doc/provenance.md`.
