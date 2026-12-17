# 0005 — SDK and dependencies

## Status

Accepted for LD-002.

## Decision

Public library code uses `package:flutter/widgets.dart`, `package:flutter/foundation.dart`, and `package:flutter/services.dart`. Keyboard event types are exported by services in Flutter 3.50, not by widgets.

The declared floor is Dart `^3.14.0` and Flutter `>=3.50.0` because that is the SDK that ran the tests. The floor will not be lowered without running those older SDKs.

`material_ui` is not a dependency. On Flutter 3.50, `package:flutter/material.dart` and `package:flutter/cupertino.dart` are deprecated in favor of `material_ui` and `cupertino_ui`. The example and the compatibility test still import the legacy libraries, with a local ignore, to prove those hosts compile. A temporary probe imported `package:material_ui/material_ui.dart` at version 1.14.0 and analyzed a `MaterialApp` that built `LiquidDock`.

## Consequences

pub.dev may award fewer points because the example uses a deprecated framework library. That score is not a reason to drop legacy hosts or to depend on `material_ui`.
