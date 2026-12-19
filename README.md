# Liquid Dock

Liquid Dock is a general-purpose Flutter bottom dock. It paints a frosted or plain bar, minimizes on scroll, and places two accessory slots. The application owns the data, the search, and any playback.

Version 0.0.1 is unpublished. Search, media, and the generic accessory pill are in the library. Playground 0.0.9+9 is the accepted example closeout. Product integration is LD-005 and is not a public release.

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
    topAccessory: const LiquidAccessoryPill(
      title: 'Active task',
      subtitle: 'Step 2 of 4',
    ),
    trailing: const LiquidSearchPill(hint: 'Search'),
  );
}
```

The application owns routing, persistence, search, and playback. Pass a scroll notification's delta and offset to `controller.handleScroll`.

## What this version includes

- Navigation items, selection, and an independent trailing selection.
- Scroll minimization that can be disabled without blocking a manual collapse.
- One trailing slot and one top slot. A liquid top accessory moves between the minimized controls.
- Glass and plain styles, including an opaque fallback.
- Light, dark, and opaque theme presets. `referenceDark()` is an optional saturated-blue preset, not the default.
- `LiquidAccessoryPill`, `LiquidMediaPill`, and `LiquidSearchPill`. Custom widgets need none of them.
- Metrics for safe area, large text, and content clearance.
- Keyboard activation, semantics, RTL ordering, and reduced-motion durations.

The example app includes the technical lab plus fictional media, tabletop, and mission demonstrations. See `doc/accessories.md` and `doc/api.md`.

## What it does not include

Native iOS plugins, refraction shaders, drag-to-select, icon magnification, a general accessory registry, notification badges, and a scaffold replacement.

## Requirements

Dart `^3.14.0` and Flutter `>=3.50.0`. Those are the versions exercised by the tests on the development machine. Broader support is not claimed.

## License

MIT. See `LICENSE`, `NOTICE`, and `doc/provenance.md`.
