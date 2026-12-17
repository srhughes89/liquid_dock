# Source provenance

## This package

The Dart in this repository was written for Liquid Dock from the behavioral specification in `doc/api.md` and `doc/architecture.md`. The glass renderer uses Flutter's `BackdropFilter` and `ImageFilter`. It does not vendor another project's renderer, shader, or assets.

Version 0.0.1 contains no copied renderer, shader, screenshot, or example asset. `NOTICE` records that there is no third-party source in this version.

Rewriting behavior is not, by itself, a legal finding that the work is a clean-room implementation. Before public distribution, compare this tree with any reference material and record the result.

## External material

| Material | In 0.0.1 | Obligation |
| --- | --- | --- |
| Flutter SDK | Imported, not vendored | BSD license stays with the SDK |
| Another dock package | Not included | Do not copy its sources, shaders, or assets |
| Reference application | Not included | Private notes stay outside this repository |

If a later version vendors third-party code or assets, add the copyright and license text to `NOTICE` in the same change.

## Reference application

A separate private note proposes a license-header correction for the reference application. That note is not part of this package, and this milestone does not modify that application.
