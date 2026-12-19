# Platform support

Checked on one development machine: Flutter 3.50.1, Dart 3.14.0, macOS 26.7.

| Check | Result |
| --- | --- |
| Package analysis and tests | Passed, excluding golden tests in CI |
| Example analysis and showcase test | Passed |
| Golden images | Generated on this Mac with Flutter 3.50.1. Ubuntu CI runs every other test. A separate `macos-latest` job runs `--tags golden` at the same Flutter version so the pixel check is not dropped. |
| Example web release build | Passed |
| Example macOS debug build | Passed |
| Example iOS simulator | Debug build launched on iPhone 17 Pro. Screenshot in `doc/evidence/review/17-iphone-status-bar.png` |
| Android emulator and a physical phone | Playground and later integration checks ran. This is not a device matrix. |
| Physical iPhone, iPad, screen readers, and performance budgets | Not claimed |
| Web runtime | The release build was opened in Chrome and exercised |

`lib/` does not import `dart:io`. Web compilation of the example succeeded, which includes the package. That is not a claim that every browser's backdrop filter matches the macOS appearance.

The declared SDK floor stays at Dart `^3.14.0` and Flutter `>=3.50.0`. Older SDKs were not installed or tested. `Color.withValues` and the current backdrop-filter widgets are the APIs most likely to block an older floor.

`material_ui` is still not a dependency. The example uses the legacy Material library for its controls.
