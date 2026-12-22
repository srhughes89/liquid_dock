# Platform support

Checked on one development machine: Flutter 3.50.1, Dart 3.14.0, macOS 26.7.

This page describes current support. Earlier milestone notes remain in `doc/acceptance.md` and `doc/evidence/`. Those records are historical.

| Check | Result |
| --- | --- |
| Package analysis and tests | Passed on Ubuntu CI and the development Mac |
| Example analysis and guide tests | Passed |
| Golden images | Generated on this Mac with Flutter 3.50.1. Ubuntu CI runs every other test. A separate `macos-latest` job runs `--tags golden` at the same Flutter version. |
| Example web release build | Passed in earlier milestone checks |
| Example macOS debug build | Passed |
| Example iOS simulator | Debug build launched on iPhone 17 Pro |
| Android emulator and a physical phone | Playground, LD-005A, LD-005A.2, and LD-007 checks ran. This is not a device matrix. Physical iOS, tablet layout, LIVE stream, and sleep-timer qualification remain open. |
| Second application web review | LD-005B development-stage review ran in Chrome. Physical iOS, physical Android, tablet layout, screen readers, and performance remain deferred qualification. |
| Fresh-project Git install | A temporary Flutter 3.50.1 app installed the public Git dependency without credentials and compiled the documented examples on macOS |
| Physical iPhone, iPad, screen readers, and performance budgets | Not claimed |
| Windows and Linux | Not tested |
| Web runtime | An earlier example release build was opened in Chrome. Backdrop blur can differ by browser. |

`lib/` does not import `dart:io`. That is not a claim that every browser's backdrop filter matches the macOS appearance.

The declared SDK floor stays at Dart `^3.14.0` and Flutter `>=3.50.0`. Older SDKs were not installed or tested. `Color.withValues` and the current backdrop-filter widgets are the APIs most likely to block an older floor.

`material_ui` is not a package dependency. The example uses the legacy Material library for its controls. A new Flutter 3.50 application template may import `package:material_ui/material_ui.dart`. The documented examples import `package:flutter/material.dart`, which still provides the same widgets.
