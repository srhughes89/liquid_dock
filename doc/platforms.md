# Platform support

Checked on one development machine: Flutter 3.50.1, Dart 3.14.0, macOS 26.7.

| Check | Result |
| --- | --- |
| Package analysis and tests | Passed, excluding golden tests in CI |
| Example analysis and showcase test | Passed |
| Golden images | Generated on this Mac. CI excludes the `golden` tag because the test font and pixel output differ by operating system |
| Example web release build | Passed |
| Example macOS debug build | Passed |
| Example iOS simulator build | See the LD-003 report |
| Android and a physical device | Not run |
| Web runtime | The release build was opened in Chrome and exercised |

`lib/` does not import `dart:io`. Web compilation of the example succeeded, which includes the package. That is not a claim that every browser's backdrop filter matches the macOS appearance.

The declared SDK floor stays at Dart `^3.14.0` and Flutter `>=3.50.0`. Older SDKs were not installed or tested. `Color.withValues` and the current backdrop-filter widgets are the APIs most likely to block an older floor.

`material_ui` is still not a dependency. The example uses the legacy Material library for its controls.
