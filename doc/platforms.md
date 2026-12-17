# Platform support

Checked on one development machine: Flutter 3.50.1, Dart 3.14.0, macOS.

| Check | Result |
| --- | --- |
| Package analysis | Passed |
| Package tests | Passed |
| Example analysis | See the LD-002 report |
| Legacy `MaterialApp` widget test | Passed |
| Legacy `CupertinoApp` widget test | Passed |
| `material_ui` 1.14.0 library analysis | Passed in a temporary probe, not a device run |
| iOS, Android, web, Windows, Linux | Not run |

The package does not import `dart:io`. Web compilation of the package was not executed, so web support is not claimed.

`material_ui` 1.14.0 requires Flutter `>=3.47.0`. Liquid Dock does not depend on it. A host imports `package:material_ui/material_ui.dart`.
